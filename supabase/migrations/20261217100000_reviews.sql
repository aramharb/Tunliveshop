-- P3-05: a buyer rates the seller once per delivered order; the seller answers;
-- anyone can report a review; the owner hides reported reviews by hand.

alter type public.notification_kind add value if not exists 'review_received';

create table public.reviews (
  id uuid primary key,
  order_id uuid not null unique references public.orders (id) on delete cascade,
  seller_id uuid not null references public.profiles (id) on delete cascade,
  buyer_id uuid not null references public.profiles (id) on delete cascade,
  stars smallint not null check (stars between 1 and 5),
  quality smallint check (quality between 1 and 5),
  communication smallint check (communication between 1 and 5),
  packaging smallint check (packaging between 1 and 5),
  accuracy smallint check (accuracy between 1 and 5),
  body text check (char_length(body) <= 1000),
  photo_urls text[] not null default '{}' check (cardinality(photo_urls) <= 3),
  seller_reply text check (char_length(seller_reply) between 1 and 1000),
  replied_at timestamptz,
  hidden boolean not null default false,
  created_at timestamptz not null default now()
);
create index reviews_seller on public.reviews (seller_id, created_at desc);
alter table public.reviews enable row level security;
-- Everyone sees shown reviews; a buyer also sees their own hidden one.
create policy "reviews readable" on public.reviews
  for select to authenticated using (not hidden or buyer_id = auth.uid());
revoke all on public.reviews from anon, authenticated;
grant select on public.reviews to authenticated;

alter table public.shops
  add column rating_avg numeric(3, 2),
  add column rating_count integer not null default 0;

-- Average and count of shown reviews, on the shop.
create function public.refresh_shop_rating(p_seller uuid) returns void
language sql security definer set search_path = public as $$
  update shops s set
    rating_count = r.n,
    rating_avg = r.avg
  from (
    select count(*)::int as n, round(avg(stars), 2) as avg
    from reviews where seller_id = p_seller and not hidden
  ) r
  where s.seller_id = p_seller;
$$;
revoke execute on function public.refresh_shop_rating(uuid) from public, anon, authenticated;

create function public.reviews_changed() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  perform refresh_shop_rating(coalesce(new.seller_id, old.seller_id));
  return null;
end;
$$;
create trigger reviews_rating after insert or delete or update of stars, hidden on public.reviews
  for each row execute function public.reviews_changed();

-- The rating columns move only with the reviews.
create or replace function public.keep_follower_count() returns trigger
language plpgsql as $$
begin
  if pg_trigger_depth() <= 1 then
    new.follower_count := old.follower_count;
    new.rating_avg := old.rating_avg;
    new.rating_count := old.rating_count;
  end if;
  return new;
end;
$$;
drop trigger shops_keep_follower_count on public.shops;
create trigger shops_keep_counters before update on public.shops
  for each row execute function public.keep_follower_count();

create function public.submit_review(
  p_id uuid,
  p_buyer_id uuid,
  p_order_id uuid,
  p_stars smallint,
  p_quality smallint,
  p_communication smallint,
  p_packaging smallint,
  p_accuracy smallint,
  p_body text,
  p_photo_urls text[]
) returns public.reviews
language plpgsql security definer set search_path = public as $$
declare
  v_order public.orders;
  v_review public.reviews;
begin
  select * into v_review from reviews where id = p_id;
  if found then return v_review; end if;
  select * into v_order from orders where id = p_order_id;
  if not found then perform rule_error('notFound'); end if;
  if v_order.buyer_id <> p_buyer_id then perform rule_error('notOwner'); end if;
  if v_order.status not in ('delivered', 'completed') then
    perform rule_error('wrongOrderStatus');
  end if;
  if exists (select 1 from reviews where order_id = p_order_id) then
    perform rule_error('alreadyReviewed');
  end if;
  if p_stars is null or p_stars not between 1 and 5
     or char_length(coalesce(p_body, '')) > 1000
     or cardinality(coalesce(p_photo_urls, '{}')) > 3
     or exists (select 1 from unnest(array[p_quality, p_communication, p_packaging, p_accuracy]) v
                where v is not null and v not between 1 and 5) then
    perform rule_error('invalidReview');
  end if;
  insert into reviews (id, order_id, seller_id, buyer_id, stars, quality, communication,
    packaging, accuracy, body, photo_urls)
  values (p_id, p_order_id, v_order.seller_id, p_buyer_id, p_stars, p_quality,
    p_communication, p_packaging, p_accuracy, nullif(btrim(p_body), ''),
    coalesce(p_photo_urls, '{}'))
  returning * into v_review;
  perform notify_user(v_order.seller_id, 'review_received',
    jsonb_build_object('review_id', p_id, 'order_id', p_order_id, 'seller_id', v_order.seller_id,
      'number', v_order.number, 'stars', p_stars));
  return v_review;
end;
$$;

-- The seller answers a review of their shop; a new answer replaces the old.
create function public.reply_review(p_review_id uuid, p_seller_id uuid, p_reply text)
returns public.reviews
language plpgsql security definer set search_path = public as $$
declare v_review public.reviews;
begin
  select * into v_review from reviews where id = p_review_id for update;
  if not found then perform rule_error('notFound'); end if;
  if v_review.seller_id <> p_seller_id then perform rule_error('notOwner'); end if;
  if char_length(btrim(coalesce(p_reply, ''))) not between 1 and 1000 then
    perform rule_error('invalidReview');
  end if;
  update reviews set seller_reply = btrim(p_reply), replied_at = now()
    where id = p_review_id returning * into v_review;
  return v_review;
end;
$$;

revoke execute on function public.submit_review(uuid, uuid, uuid, smallint, smallint,
  smallint, smallint, smallint, text, text[]) from public, anon, authenticated;
grant execute on function public.submit_review(uuid, uuid, uuid, smallint, smallint,
  smallint, smallint, smallint, text, text[]) to service_role;
revoke execute on function public.reply_review(uuid, uuid, text) from public, anon, authenticated;
grant execute on function public.reply_review(uuid, uuid, text) to service_role;

-- Reviews can be reported like users, lives and products (the owner reads
-- `reports` by hand).
alter table public.reports drop constraint reports_target_type_check;
alter table public.reports add constraint reports_target_type_check
  check (target_type in ('user', 'live', 'item', 'review'));

create or replace function public.notification_group(p_kind public.notification_kind)
returns text language sql immutable as $$
  select case p_kind::text
    when 'followed_live' then 'lives'
    when 'outbid' then 'auctions'
    when 'auction_won' then 'auctions'
    when 'low_stock' then 'selling'
    when 'application_reviewed' then 'selling'
    when 'review_received' then 'selling'
    else 'orders'
  end
$$;
