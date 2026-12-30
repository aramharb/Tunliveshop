-- P4-21: "Lik inti" from each buyer's searches and opened products, lives
-- and shops (owner, 29 Dec 2026; scope 3.2 and 4.4).
--
-- Each buyer's history is theirs alone: they read only their own rows, add
-- to them only through record_browse, and can delete them all with
-- clear_browsing_history. Only the last 90 days and 300 steps are kept.
--
-- for_you_products weighs each step by kind (search 1.2, product 1,
-- live 0.8, shop 0.6, bookmark 1.2, purchase 1.5) and halves it every
-- 14 days. A product on sale scores, each part as a share of the buyer's
-- strongest one: its category 25, its category group 15, its best tag 15,
-- its size 10, its seller 15, a searched word in its text 10; then a price
-- between half and 1.6 x the buyer's average 5, a followed seller 5, new this
-- week 5, and the seller's score x 0.1. Products the buyer opened in the last
-- day are left out, so the row brings new things. At most 3 per seller. A buyer with no history gets the
-- newest products of the best-rated sellers. The same rules are in
-- lib/features/discovery/domain/browsing.dart.
--
-- recommended_lives also counts the 5 strongest categories of the history.

create type public.browse_kind as enum ('search', 'product', 'live', 'shop');

create table public.browsing_events (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles (id) on delete cascade,
  kind public.browse_kind not null,
  at timestamptz not null default now(),
  query text check (char_length(query) <= 100),
  item_id uuid references public.items (id) on delete set null,
  live_id uuid references public.lives (id) on delete set null,
  seller_id uuid references public.profiles (id) on delete set null,
  category text,
  tags text[] not null default '{}' check (cardinality(tags) <= 10),
  size text,
  price_millimes integer
);
create index browsing_events_user_at on public.browsing_events (user_id, at desc);
alter table public.browsing_events enable row level security;
create policy "own history" on public.browsing_events
  for select to authenticated using (user_id = auth.uid());
revoke all on public.browsing_events from anon, authenticated;
grant select on public.browsing_events to authenticated;
comment on table public.browsing_events is
  'Each buyer''s own searches and opened products, lives and shops, for "Lik inti".';

-- One step of the caller's history. For a product, live or shop only the id
-- counts: the details come from the row itself. Steps on the caller's own
-- things, unknown targets and empty searches are not kept, nor the same step
-- again within 30 seconds.
create function public.record_browse(
  p_kind public.browse_kind,
  p_item uuid default null,
  p_live uuid default null,
  p_seller uuid default null,
  p_query text default null,
  p_category text default null,
  p_tags text[] default '{}'
)
returns void
language plpgsql
volatile
security definer
set search_path = public
as $$
declare
  me uuid := auth.uid();
  v public.browsing_events%rowtype;
begin
  if me is null then perform rule_error('notOwner'); end if;
  v.user_id := me;
  v.kind := p_kind;
  if p_kind = 'product' then
    select i.id, i.seller_id, i.category, i.tags, i.size, i.price_millimes
      into v.item_id, v.seller_id, v.category, v.tags, v.size, v.price_millimes
    from items i where i.id = p_item;
    if v.item_id is null or v.seller_id = me then return; end if;
  elsif p_kind = 'live' then
    select l.id, l.seller_id, l.category, l.tags
      into v.live_id, v.seller_id, v.category, v.tags
    from lives l where l.id = p_live;
    if v.live_id is null or v.seller_id = me then return; end if;
  elsif p_kind = 'shop' then
    select p.id into v.seller_id from profiles p where p.id = p_seller and p.is_seller;
    if v.seller_id is null or v.seller_id = me then return; end if;
  else
    v.query := nullif(left(normalize_arabizi(coalesce(p_query, '')), 100), '');
    v.category := case when p_category ~ '^[a-z]+(\.[a-z]+)?$' then p_category end;
    v.tags := coalesce(p_tags[1:10], '{}');
    if v.query is null and v.category is null and cardinality(v.tags) = 0 then return; end if;
  end if;
  v.tags := coalesce(v.tags, '{}');

  if exists (
    select 1 from browsing_events e
    where e.user_id = me and e.kind = v.kind and e.at > now() - interval '30 seconds'
      and e.item_id is not distinct from v.item_id
      and e.live_id is not distinct from v.live_id
      and e.seller_id is not distinct from v.seller_id
      and e.query is not distinct from v.query
      and e.category is not distinct from v.category
  ) then
    return;
  end if;

  insert into browsing_events (user_id, kind, query, item_id, live_id, seller_id, category, tags,
    size, price_millimes)
  values (me, v.kind, v.query, v.item_id, v.live_id, v.seller_id, v.category, v.tags, v.size,
    v.price_millimes);

  delete from browsing_events e
  where e.user_id = me
    and (e.at <= now() - interval '90 days'
      or e.id not in (
        select k.id from browsing_events k where k.user_id = me
        order by k.at desc, k.id desc limit 300));
end;
$$;
revoke all on function public.record_browse(public.browse_kind, uuid, uuid, uuid, text, text, text[])
  from public, anon;
grant execute on function public.record_browse(public.browse_kind, uuid, uuid, uuid, text, text, text[])
  to authenticated;

create function public.clear_browsing_history()
returns void
language sql
volatile
security definer
set search_path = public
as $$
  delete from browsing_events where user_id = auth.uid();
$$;
revoke all on function public.clear_browsing_history() from public, anon;
grant execute on function public.clear_browsing_history() to authenticated;

-- What [p_user] likes: history, bookmarks and purchases of the last 90 days,
-- each with its aged weight. Not callable from the app.
create function public.interest_signals(p_user uuid)
returns table (
  category text, tags text[], size text, seller_id uuid, price_millimes integer,
  query text, w double precision, is_history boolean
)
language sql
stable
security definer
set search_path = public
as $$
  with raw as (
    select e.category, e.tags, e.size, e.seller_id, e.price_millimes, e.query, e.at,
      case e.kind when 'search' then 1.2 when 'product' then 1.0 when 'live' then 0.8
        else 0.6 end as base, true as is_history
    from browsing_events e where e.user_id = p_user
    union all
    select i.category, i.tags, i.size, i.seller_id, i.price_millimes, null, b.created_at, 1.2, false
    from bookmarks b join items i on i.id = b.item_id where b.user_id = p_user
    union all
    select l.category, l.tags, null, l.seller_id, null, null, b.created_at, 1.2, false
    from bookmarks b join lives l on l.id = b.live_id where b.user_id = p_user
    union all
    select i.category, i.tags, i.size, i.seller_id, i.price_millimes, null, pu.created_at, 1.5, false
    from purchases pu join items i on i.id = pu.item_id where pu.buyer_id = p_user
  )
  select category, tags, size, seller_id, price_millimes, query,
    base * power(0.5, greatest(0, extract(epoch from now() - at)) / 86400.0 / 14),
    is_history
  from raw
  where at > now() - interval '90 days';
$$;
revoke all on function public.interest_signals(uuid) from public, anon, authenticated;

create function public.for_you_products(p_limit integer default 20)
returns table (
  id uuid,
  seller_id uuid,
  title text,
  price_millimes integer,
  selling_method public.selling_method,
  photo_paths text[],
  created_at timestamptz,
  governorate public.governorate,
  code integer,
  category text,
  size text,
  color text,
  condition public.item_condition,
  description text,
  score numeric
)
language sql
stable
security definer
set search_path = public
as $$
  with me as (select auth.uid() as id),
  sig as (select s.* from me, interest_signals(me.id) s),
  cats as (select category k, sum(w) w from sig where category is not null group by 1),
  grps as (select split_part(category, '.', 1) k, sum(w) w from sig where category is not null group by 1),
  tgs as (select t k, sum(w) w from sig, lateral (select distinct unnest(sig.tags)) u(t) group by 1),
  sizes as (select size k, sum(w) w from sig where size is not null group by 1),
  sellers as (select seller_id k, sum(w) w from sig where seller_id is not null group by 1),
  words as (
    select wd k, sum(w) w
    from sig, lateral (
      select distinct x from unnest(string_to_array(normalize_arabizi(sig.query), ' ')) x
      where x <> '') u(wd)
    where query is not null
    group by 1
  ),
  price as (
    select sum(price_millimes * w) / nullif(sum(w) filter (where price_millimes is not null), 0) avg
    from sig
  ),
  mx as (
    select (select max(w) from cats) c, (select max(w) from grps) g, (select max(w) from tgs) t,
      (select max(w) from sizes) s, (select max(w) from sellers) sl, (select max(w) from words) wd
  ),
  just_seen as (
    select e.item_id from browsing_events e, me
    where e.user_id = me.id and e.kind = 'product' and e.at > now() - interval '1 day'
      and e.item_id is not null
  ),
  cand as (
    select i.*, sh.governorate
    from items i
    join profiles p on p.id = i.seller_id and p.is_seller
    left join shops sh on sh.seller_id = i.seller_id, me
    where me.id is not null
      and i.status = 'active' and i.stock > 0 and not i.live_only
      and i.seller_id <> me.id
      and not exists (select 1 from purchases pu where pu.item_id = i.id and pu.buyer_id = me.id)
      and i.id not in (select item_id from just_seen)
  ),
  ss as (
    select d.seller_id, (select st.score from seller_stats(d.seller_id) st) sc
    from (select distinct c.seller_id from cand c) d
  ),
  scored as (
    select c.*, round((
      25 * coalesce((select w from cats where k = c.category) / mx.c, 0)
      + 15 * coalesce((select w from grps where k = split_part(c.category, '.', 1)) / mx.g, 0)
      + 15 * coalesce((select max(w) from tgs where k = any(c.tags)) / mx.t, 0)
      + 10 * coalesce((select w from sizes where k = c.size) / mx.s, 0)
      + 15 * coalesce((select w from sellers where k = c.seller_id) / mx.sl, 0)
      + 10 * coalesce((select max(w) from words where c.search_text like '%' || k || '%') / mx.wd, 0)
      + case when price.avg is not null
          and c.price_millimes between price.avg * 0.5 and price.avg * 1.6 then 5 else 0 end
      + case when exists (select 1 from follows f, me
          where f.follower_id = me.id and f.seller_id = c.seller_id) then 5 else 0 end
      + case when c.created_at > now() - interval '7 days' then 5 else 0 end
      + coalesce((select sc from ss where ss.seller_id = c.seller_id), 0) * 0.1
    )::numeric, 1) as score
    from cand c, mx, price
  ),
  capped as (
    select s.*, row_number() over (
      partition by s.seller_id order by s.score desc, s.created_at desc, s.id desc) n
    from scored s
  )
  select c.id, c.seller_id, c.title, c.price_millimes, c.selling_method, c.photo_paths[1:5],
    c.created_at, c.governorate, c.code, c.category, c.size, c.color, c.condition,
    c.description, c.score
  from capped c
  where c.n <= 3
  order by c.score desc, c.created_at desc, c.id desc
  limit least(greatest(p_limit, 1), 50);
$$;
revoke all on function public.for_you_products(integer) from public, anon;
grant execute on function public.for_you_products(integer) to authenticated;

-- As in 20261228210000, plus the 5 strongest categories of the history.
create or replace function public.recommended_lives(p_limit integer default 20)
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
  history as (
    select split_part(top.category, '.', 1) as grp
    from (
      select s.category, sum(s.w) w
      from me, interest_signals(me.id) s
      where s.is_history and s.category is not null
      group by 1
      order by 2 desc, 1
      limit 5
    ) top
  ),
  interests as (
    select split_part(i.category, '.', 1) as grp from purchases pu join items i on i.id = pu.item_id, me
      where pu.buyer_id = me.id
    union select split_part(l.category, '.', 1) from bookmarks b join lives l on l.id = b.live_id, me
      where b.user_id = me.id
    union select split_part(i.category, '.', 1) as grp from bookmarks b join items i on i.id = b.item_id, me
      where b.user_id = me.id
    union select split_part(l.category, '.', 1) from lives l join followed f on f.seller_id = l.seller_id
    union select grp from history
  ),
  alike as (
    select distinct s.seller_id
    from shops s, shops fs
    where fs.seller_id in (select seller_id from followed)
      and s.seller_id not in (select seller_id from followed)
      and exists (
        select 1 from unnest(s.categories) a join unnest(fs.categories) b
          on split_part(a, '.', 1) = split_part(b, '.', 1)
      )
  ),
  scored as (
    select l.id,
      (l.seller_id in (select seller_id from followed)) as is_followed,
      (split_part(l.category, '.', 1) in (select grp from interests)) as is_interest,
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
