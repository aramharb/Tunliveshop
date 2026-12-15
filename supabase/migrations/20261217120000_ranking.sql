-- P3-03: seller ranking and live recommendations (scope 4.4, 2.19).
--
-- Seller score, 0 to 100, over orders made in the last 90 days:
--   rating      40  average stars / 5 once the shop has 3 shown reviews,
--                   otherwise 24 (a fair start for new sellers)
--   delivery    25  delivered or completed / every order that reached the
--                   buyer's door (delivered, completed, refused, delivery
--                   failed, returning, returned); 20 with none yet
--   cancels     15  1 - orders the seller cancelled / orders past checkout
--                   (not open, not expired); 15 with none yet
--   complaints  10  1 - min(1, 5 x accepted or resolved reports / delivered
--                   orders); 10 with no order
--   popularity  10  log scale of followers, counting only accounts older
--                   than 7 days, so a burst of new accounts moves nothing;
--                   full marks at 1000
-- The same formula is in lib/features/discovery/domain/ranking.dart.

create function public.seller_stats(p_seller_id uuid)
returns table (
  score numeric,
  rating_avg numeric,
  rating_count integer,
  delivered integer,
  failed integer,
  past_checkout integer,
  seller_cancels integer,
  complaints integer,
  followers integer
)
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  since timestamptz := now() - interval '90 days';
  r_avg numeric; r_count integer;
  v_delivered integer; v_failed integer; v_past integer; v_cancels integer;
  v_complaints integer; v_followers integer;
  p_rating numeric; p_delivery numeric; p_cancel numeric; p_complaint numeric;
  p_popular numeric;
begin
  select s.rating_avg, s.rating_count into r_avg, r_count
  from shops s where s.seller_id = p_seller_id;
  r_count := coalesce(r_count, 0);

  select
    count(*) filter (where o.status in ('delivered', 'completed')),
    count(*) filter (where o.status in ('refused', 'delivery_failed', 'returning', 'returned')),
    count(*) filter (where o.status not in ('open', 'expired')),
    count(*) filter (where o.status = 'cancelled' and exists (
      select 1 from order_events e
      where e.order_id = o.id and e.status = 'cancelled' and e.actor_id = p_seller_id))
  into v_delivered, v_failed, v_past, v_cancels
  from orders o
  where o.seller_id = p_seller_id and o.created_at > since;

  select count(*) into v_complaints
  from order_requests q
  where q.seller_id = p_seller_id and q.kind = 'report'
    and q.status in ('accepted', 'resolved') and q.created_at > since;

  select count(*) into v_followers
  from follows f join profiles p on p.id = f.follower_id
  where f.seller_id = p_seller_id and p.created_at <= now() - interval '7 days';

  p_rating := case when r_count >= 3 then coalesce(r_avg, 0) / 5 * 40 else 24 end;
  p_delivery := case when v_delivered + v_failed = 0 then 20
    else v_delivered::numeric / (v_delivered + v_failed) * 25 end;
  p_cancel := case when v_past = 0 then 15
    else (1 - v_cancels::numeric / v_past) * 15 end;
  p_complaint := case when v_delivered = 0 and v_complaints = 0 then 10
    else 10 * (1 - least(1, v_complaints * 5.0 / greatest(v_delivered, 1))) end;
  p_popular := 10 * least(1, ln(1 + v_followers) / ln(1001));

  return query select
    round(p_rating + p_delivery + p_cancel + p_complaint + p_popular, 1),
    r_avg, r_count, v_delivered, v_failed, v_past, v_cancels, v_complaints,
    v_followers;
end;
$$;
revoke all on function public.seller_stats(uuid) from public, anon, authenticated;
grant execute on function public.seller_stats(uuid) to service_role;

-- The seller's own indicators (Seller Hub). Others get notOwner.
create function public.seller_performance()
returns table (
  score numeric,
  rating_avg numeric,
  rating_count integer,
  delivered integer,
  failed integer,
  past_checkout integer,
  seller_cancels integer,
  complaints integer,
  followers integer
)
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  if auth.uid() is null or not public.is_seller(auth.uid()) then
    perform rule_error('notOwner');
  end if;
  return query select * from seller_stats(auth.uid());
end;
$$;
revoke all on function public.seller_performance() from public, anon;
grant execute on function public.seller_performance() to authenticated;

-- Lives for the caller's "Lik inti" row: on air, or coming in the next 7 days,
-- not the caller's own. Reason is the strongest match, for the label.
create function public.recommended_lives(p_limit integer default 20)
returns table (live_id uuid, score numeric, reason text)
language sql
stable
security definer
set search_path = public
as $$
  with me as (select auth.uid() as id),
  followed as (
    select f.seller_id from follows f, me where f.follower_id = me.id
  ),
  interests as (
    select i.category from purchases pu join items i on i.id = pu.item_id, me
      where pu.buyer_id = me.id
    union select l.category from bookmarks b join lives l on l.id = b.live_id, me
      where b.user_id = me.id
    union select i.category from bookmarks b join items i on i.id = b.item_id, me
      where b.user_id = me.id
    union select l.category from lives l join followed f on f.seller_id = l.seller_id
  ),
  alike as (
    select distinct s.seller_id
    from shops s, shops fs
    where fs.seller_id in (select seller_id from followed)
      and s.seller_id not in (select seller_id from followed)
      and s.categories && fs.categories
  ),
  scored as (
    select l.id,
      (l.seller_id in (select seller_id from followed)) as is_followed,
      (l.category in (select category from interests)) as is_interest,
      (l.seller_id in (select seller_id from alike)) as is_similar,
      coalesce(s.created_at > now() - interval '30 days', false) as is_new,
      (select st.score from seller_stats(l.seller_id) st) as seller_score,
      l.viewer_count, l.status
    from lives l
    left join shops s on s.seller_id = l.seller_id, me
    where me.id is not null
      and l.seller_id <> me.id
      and (l.status = 'live'
        or (l.status = 'scheduled' and l.scheduled_at <= now() + interval '7 days'))
  )
  select id,
    round(
      case when is_followed then 30 else 0 end
      + case when is_interest then 20 else 0 end
      + case when is_similar then 10 else 0 end
      + case when is_new then 8 else 0 end
      + case when status = 'live' then 10 else 0 end
      + least(10, ln(1 + viewer_count::numeric) * 2)
      + coalesce(seller_score, 0) * 0.3, 1),
    case
      when is_followed then 'followed'
      when is_interest then 'interest'
      when is_similar then 'similar'
      when is_new then 'new_seller'
      else 'popular'
    end
  from scored
  order by 2 desc, id
  limit least(greatest(p_limit, 1), 50);
$$;
revoke all on function public.recommended_lives(integer) from public, anon;
grant execute on function public.recommended_lives(integer) to authenticated;
