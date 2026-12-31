-- ADR 0022 (scope 18.8): the mini boutique for buyers. A "buyer item" is a row
-- of items whose owner is not a seller; "on sale" is active with stock.
--   * items_buyer_rules: what a buyer may list, and at most 5 on sale;
--   * product_feed, search_products, for_you_products: sellers first, then
--     buyer items by their owner's buyer score (18.7), which is never returned;
--   * buying, offers and messages work with someone who has no shop;
--   * lives stay for sellers only.
-- The same rules are in lib/features/seller_items and lib/features/discovery.

-- ---------------------------------------------------------------------------
-- Items
-- ---------------------------------------------------------------------------
alter table public.items add column governorate public.governorate;
comment on column public.items.governorate is
  'Where a buyer''s item is. Ignored for sellers: their shop says where.';

-- Rows that non-sellers already had: they put them back themselves, with the
-- rules below.
update public.items i set status = 'inactive'
where i.status = 'active'
  and exists (select 1 from public.profiles p where p.id = i.seller_id and not p.is_seller);

-- Volatile on purpose: the count takes a fresh snapshot, after the wait on
-- the profile row and with the earlier rows of the same statement.
create function public.items_buyer_rules()
returns trigger
language plpgsql
volatile
security definer
set search_path = public
as $$
declare
  v_becomes_on_sale boolean := new.status = 'active' and new.stock > 0;
  v_is_seller boolean;
  v_problem text;
begin
  if tg_op = 'UPDATE' then
    v_becomes_on_sale := v_becomes_on_sale and not (old.status = 'active' and old.stock > 0);
  end if;

  -- Two rows of one person going on sale at once wait for each other here, and
  -- so does the approval of their seller application.
  if v_becomes_on_sale then
    select is_seller into v_is_seller from profiles where id = new.seller_id for no key update;
  else
    select is_seller into v_is_seller from profiles where id = new.seller_id;
  end if;
  if v_is_seller is distinct from false then return new; end if;

  if new.selling_method <> 'fixed_price'
     or new.live_only
     or coalesce(new.category !~ '^[a-z]+(\.[a-z]+)?$', true)
     or (new.status = 'active' and new.governorate is null) then
    v_problem := 'invalidItem';
  elsif v_becomes_on_sale and (
    select count(*) from items
    where seller_id = new.seller_id and id <> new.id and status = 'active' and stock > 0
  ) >= 5 then
    v_problem := 'buyerItemLimit';
  end if;
  if v_problem is null then return new; end if;

  -- The server giving a piece back (cancelled, expired or returned order) must
  -- never fail: the stock comes back and the item goes off sale.
  if tg_op = 'UPDATE' and auth.uid() is null then
    if new.status = 'active' then new.status := 'inactive'; end if;
    return new;
  end if;
  perform rule_error(v_problem);
  return null;
end;
$$;
revoke execute on function public.items_buyer_rules() from public, anon, authenticated;
create trigger items_buyer_rules before insert or update on public.items
  for each row execute function public.items_buyer_rules();

-- A seller switched off by the owner does not come back as a buyer with any
-- number of items: everything goes off sale, and up to 5 can be put back.
-- Running auctions end unsold first, as in report_hacked_account, or the
-- product's auction guard would refuse the change.
create function public.profiles_seller_off()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  update auctions set status = 'unsold' where seller_id = new.id and status = 'running';
  update items set status = 'inactive' where seller_id = new.id and status = 'active';
  return null;
end;
$$;
revoke execute on function public.profiles_seller_off() from public, anon, authenticated;
create trigger profiles_seller_off after update of is_seller on public.profiles
  for each row when (old.is_seller and not new.is_seller)
  execute function public.profiles_seller_off();

-- ---------------------------------------------------------------------------
-- Lives are for sellers (before: any signed-in account)
-- ---------------------------------------------------------------------------
drop policy "own lives insert" on public.lives;
create policy "own lives insert" on public.lives
  for insert to authenticated
  with check (seller_id = auth.uid() and status = 'scheduled' and public.is_seller(auth.uid()));
drop policy "own lives update" on public.lives;
create policy "own lives update" on public.lives
  for update to authenticated
  using (seller_id = auth.uid() and status = 'scheduled' and public.is_seller(auth.uid()))
  with check (seller_id = auth.uid() and status = 'scheduled' and public.is_seller(auth.uid()));

-- ---------------------------------------------------------------------------
-- Buying, offers and messages without a shop
-- ---------------------------------------------------------------------------
-- As in 20261228230000, without the seller check: anyone may sell directly.
create or replace function public.check_direct_sale(p_item public.items, p_buyer_id uuid)
returns void
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  if p_item.seller_id = p_buyer_id
     or p_item.selling_method <> 'fixed_price'
     or p_item.status <> 'active'
     or p_item.live_only
     or is_frozen(p_item.seller_id) then
    perform rule_error('notForSale');
  end if;
  if is_blocked_between(p_buyer_id, p_item.seller_id) then
    perform rule_error('blocked');
  end if;
  if exists (
    select 1 from lives l
    where l.seller_id = p_item.seller_id and l.status = 'live'
      and (running_flash_sale(l.id, p_item.id)).id is not null
  ) then
    perform rule_error('flashSaleRunning');
  end if;
  -- One at a time: again only once the seller confirmed the last one.
  if exists (
    select 1 from purchases p
    left join orders o on o.id = p.order_id
    where p.item_id = p_item.id and p.buyer_id = p_buyer_id and p.status <> 'released'
      and (o.id is null or o.status in ('open', 'awaiting_seller'))
  ) then
    perform rule_error('alreadyOrdered');
  end if;
  if p_item.stock <= 0 then perform rule_error('soldOut'); end if;
end;
$$;

-- As in 20261222090000, with another way to know who sells.
create or replace function public.send_message(
  p_id uuid,
  p_sender uuid,
  p_to uuid,
  p_body text,
  p_item_id uuid default null,
  p_order_id uuid default null
)
returns public.messages
language plpgsql
security definer
set search_path = public
as $$
declare
  v_buyer uuid;
  v_seller uuid;
  v_shop_to boolean;
  v_shop_from boolean;
  v_conv public.conversations;
  v_msg public.messages;
begin
  select * into v_msg from messages where id = p_id;
  if found then
    if v_msg.sender_id <> p_sender then perform rule_error('notOwner'); end if;
    return v_msg;
  end if;

  if p_sender = p_to or not exists (select 1 from profiles where id = p_to) then
    perform rule_error('notFound');
  end if;
  if char_length(btrim(coalesce(p_body, ''))) not between 1 and 1000 then
    perform rule_error('invalidMessage');
  end if;
  if is_blocked_between(p_sender, p_to) then perform rule_error('blocked'); end if;
  if (select count(*) from messages
      where sender_id = p_sender and created_at > now() - interval '1 minute') >= 20 then
    perform rule_error('limitReached');
  end if;

  -- Who sells. When both have a shop, the receiver (a seller writing to
  -- another seller writes as a buyer). Otherwise, in this order: the order's
  -- seller, the product's owner, the seller of their latest conversation, and
  -- the one with a shop.
  v_shop_to := exists (select 1 from shops where seller_id = p_to);
  v_shop_from := exists (select 1 from shops where seller_id = p_sender);
  if v_shop_to and v_shop_from then
    v_seller := p_to;
  else
    v_seller := coalesce(
      (select o.seller_id from orders o
       where o.id = p_order_id
         and ((o.buyer_id = p_sender and o.seller_id = p_to)
           or (o.buyer_id = p_to and o.seller_id = p_sender))),
      (select i.seller_id from items i
       where i.id = p_item_id and i.seller_id in (p_sender, p_to)),
      (select c.seller_id from conversations c
       where (c.buyer_id = p_sender and c.seller_id = p_to)
          or (c.buyer_id = p_to and c.seller_id = p_sender)
       order by c.last_message_at desc, c.id limit 1),
      case when v_shop_to then p_to when v_shop_from then p_sender end);
  end if;
  if v_seller is null then perform rule_error('notFound'); end if;
  v_buyer := case when v_seller = p_to then p_sender else p_to end;

  -- A seller writes first only to someone who wrote to them, pressed Buy or
  -- has an order.
  if v_seller = p_sender
     and not exists (select 1 from conversations c
                     where c.buyer_id = v_buyer and c.seller_id = v_seller
                       and exists (select 1 from messages m
                                   where m.conversation_id = c.id and m.sender_id = v_buyer))
     and not exists (select 1 from orders o
                     where o.buyer_id = v_buyer and o.seller_id = v_seller)
     and not exists (select 1 from purchases p
                     where p.buyer_id = v_buyer and p.seller_id = v_seller) then
    perform rule_error('notOwner');
  end if;

  if p_item_id is not null and not exists (
      select 1 from items where id = p_item_id and seller_id = v_seller) then
    perform rule_error('notFound');
  end if;
  if p_order_id is not null and not exists (
      select 1 from orders where id = p_order_id and buyer_id = v_buyer and seller_id = v_seller) then
    perform rule_error('notFound');
  end if;

  insert into conversations (buyer_id, seller_id)
  values (v_buyer, v_seller)
  on conflict (buyer_id, seller_id) do update set last_message_at = now()
  returning * into v_conv;

  insert into messages (id, conversation_id, sender_id, body, item_id, order_id)
  values (p_id, v_conv.id, p_sender, btrim(p_body), p_item_id, p_order_id)
  returning * into v_msg;

  update conversations set last_message_at = v_msg.created_at,
    buyer_read_at = case when p_sender = v_buyer then v_msg.created_at else buyer_read_at end,
    seller_read_at = case when p_sender = v_seller then v_msg.created_at else seller_read_at end
  where id = v_conv.id;

  perform notify_user(p_to, 'message_received', jsonb_build_object(
    'conversation_id', v_conv.id, 'from_id', p_sender,
    'from_name', (select display_name from profiles where id = p_sender),
    'preview', left(btrim(p_body), 80)));
  return v_msg;
end;
$$;

-- ---------------------------------------------------------------------------
-- Lists: sellers first, then buyers by score
-- ---------------------------------------------------------------------------
-- A person's buyer score (scope 18.7), only for the order of the lists: +10 per
-- delivered order, -10 per order they did not finish. An order that expired
-- after checkout waited for the seller, and one returned after its delivery is
-- not the buyer's fault, so neither counts. It can be negative. Same rules as buyerPointsFor in lib/features/score/domain/score.dart.
-- The admin's adjustments are missing: they have no table yet, the backend of
-- 18.7 waits for a decision. Add them here when it exists.
-- Read from the orders, so a status that changes back needs no correction
-- (index: orders_buyer_idx). Internal: never callable from the app.
create function public.buyer_points(p_user uuid)
returns integer
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(sum(case
    when status in ('delivered', 'completed') then 10
    when status = 'expired' and checked_out_at is null then -10
    when status in ('refused', 'delivery_failed') then -10
    when status in ('returning', 'returned') and delivered_at is null then -10
    else 0
  end), 0)::integer
  from orders where buyer_id = p_user;
$$;
revoke all on function public.buyer_points(uuid) from public, anon, authenticated;

-- As in 20261228210000, plus buyer items: after the sellers' whatever the
-- filters, located by the item. Runs as definer to read points and freezes.
create or replace function public.search_products(
  p_query text default '',
  p_category text default null,
  p_seller_id uuid default null,
  p_min_price integer default null,
  p_max_price integer default null,
  p_page integer default 1,
  p_governorate public.governorate default null,
  p_min_rating numeric default null,
  p_format public.selling_method default null,
  p_tags jsonb default '[]',
  p_labels jsonb default '{}'
)
returns setof public.items
language sql
stable
security definer
set search_path = public
as $$
  select i.*
  from items i
  join profiles p on p.id = i.seller_id
  left join shops s on s.seller_id = i.seller_id
  where i.status = 'active'
    and i.stock > 0
    and not i.live_only
    and (p.is_seller or not is_frozen(i.seller_id))
    and (p_category is null or matches_category(i.category, p_category))
    and (p_seller_id is null or i.seller_id = p_seller_id)
    and (p_min_price is null or i.price_millimes >= p_min_price)
    and (p_max_price is null or i.price_millimes <= p_max_price)
    and (p_governorate is null
      or case when p.is_seller then s.governorate else i.governorate end = p_governorate)
    and (p_min_rating is null or coalesce(s.rating_avg, 0) >= p_min_rating)
    and (p_format is null or i.selling_method = p_format)
    and matches_tag_groups(i.tags, p_tags)
    and matches_words(search_words(p_query), i.search_text, i.category, i.tags, p_labels)
  order by p.is_seller desc,
    case when p.is_seller then 0 else buyer_points(i.seller_id) end desc,
    i.created_at desc, i.id desc
  limit 21 offset (greatest(p_page, 1) - 1) * 20;
$$;
revoke execute on function public.search_products(
  text, text, uuid, integer, integer, integer, public.governorate, numeric,
  public.selling_method, jsonb, jsonb) from public, anon;
grant execute on function public.search_products(
  text, text, uuid, integer, integer, integer, public.governorate, numeric,
  public.selling_method, jsonb, jsonb) to authenticated;

-- A new argument or result is a new function: drop the old one first.
drop function public.product_feed(text, public.governorate, timestamptz, uuid, uuid);

-- As in 20261229140000, then the buyer items. On the Accueil (no p_seller)
-- they show only when a category is picked, or when the caller searched for
-- theirs, or its group, in the last 90 days.
-- The next page starts after the last card shown: p_before, p_before_id, and
-- for a buyer item p_before_buyer with its owner in p_before_seller. The
-- owner's points are worked out again here, so the app never holds them.
create function public.product_feed(
  p_category text default null,
  p_governorate public.governorate default null,
  p_before timestamptz default null,
  p_before_id uuid default null,
  p_seller uuid default null,
  p_before_buyer boolean default false,
  p_before_seller uuid default null
)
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
  from_buyer boolean
)
language sql
stable
security definer
set search_path = public
as $$
  with sellers as (
    select i.*, s.governorate as shown_governorate
    from items i
    join profiles p on p.id = i.seller_id and p.is_seller
    left join shops s on s.seller_id = i.seller_id
    where p_before_buyer is not true
      and i.status = 'active'
      and i.stock > 0
      and not i.live_only
      and (p_seller is null or i.seller_id = p_seller)
      and (p_category is null or matches_category(i.category, p_category))
      and (p_governorate is null or s.governorate = p_governorate)
      and (p_before is null or (i.created_at, i.id) < (p_before, p_before_id))
    order by i.created_at desc, i.id desc
    limit 21
  ),
  candidates as (
    select i.*, i.governorate as shown_governorate, buyer_points(i.seller_id) as points
    from items i
    join profiles p on p.id = i.seller_id and not p.is_seller
    where i.status = 'active'
      and i.stock > 0
      and not i.live_only
      and (p_seller is null or i.seller_id = p_seller)
      and (p_category is null or matches_category(i.category, p_category))
      and (p_governorate is null or i.governorate = p_governorate)
      and (p_seller is not null or p_category is not null or exists (
        select 1 from browsing_events e
        where e.user_id = auth.uid() and e.kind = 'search'
          and e.at > now() - interval '90 days'
          and matches_category(i.category, e.category)))
      and not is_frozen(i.seller_id)
  ),
  buyers as (
    select c.*
    from candidates c
    where p_before is null or p_before_buyer is not true
      or (c.points, c.created_at, c.id)
        < ((select buyer_points(p_before_seller)), p_before, p_before_id)
    order by c.points desc, c.created_at desc, c.id desc
    limit 21 - (select count(*) from sellers)
  )
  select x.id, x.seller_id, x.title, x.price_millimes, x.selling_method, x.photo_paths[1:5],
    x.created_at, x.shown_governorate, x.code, x.category, x.size, x.color, x.condition,
    x.description, x.from_buyer
  from (
    select s.id, s.seller_id, s.title, s.price_millimes, s.selling_method, s.photo_paths,
      s.created_at, s.shown_governorate, s.code, s.category, s.size, s.color, s.condition,
      s.description, false as from_buyer, 0 as points
    from sellers s
    union all
    select b.id, b.seller_id, b.title, b.price_millimes, b.selling_method, b.photo_paths,
      b.created_at, b.shown_governorate, b.code, b.category, b.size, b.color, b.condition,
      b.description, true, b.points
    from buyers b
  ) x
  order by x.from_buyer, x.points desc, x.created_at desc, x.id desc;
$$;
revoke execute on function public.product_feed(
  text, public.governorate, timestamptz, uuid, uuid, boolean, uuid) from public, anon;
grant execute on function public.product_feed(
  text, public.governorate, timestamptz, uuid, uuid, boolean, uuid) to authenticated;

drop function public.for_you_products(integer);

-- As in 20261229200000: the sellers' row is unchanged, up to p_limit. Then up
-- to 5 buyer items of the caller's interest groups, by points then newest, at
-- most 3 per person. Their score is 0: it is for sellers only.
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
  score numeric,
  from_buyer boolean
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
    select i.*, sh.governorate as shop_governorate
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
  ),
  sellers_row as (
    select c.*, row_number() over (order by c.score desc, c.created_at desc, c.id desc) place
    from capped c
    where c.n <= 3
    order by place
    limit least(greatest(p_limit, 1), 50)
  ),
  buyer_cand as (
    select i.*, buyer_points(i.seller_id) points
    from items i
    join profiles p on p.id = i.seller_id and not p.is_seller, me
    where me.id is not null
      and i.status = 'active' and i.stock > 0 and not i.live_only
      and i.seller_id <> me.id
      and split_part(i.category, '.', 1) in (select k from grps)
      and not is_frozen(i.seller_id)
      and not exists (select 1 from purchases pu where pu.item_id = i.id and pu.buyer_id = me.id)
      and i.id not in (select item_id from just_seen)
  ),
  buyers_row as (
    select b.*, row_number() over (order by b.points desc, b.created_at desc, b.id desc) place
    from (
      select bc.*, row_number() over (
        partition by bc.seller_id order by bc.created_at desc, bc.id desc) n
      from buyer_cand bc
    ) b
    where b.n <= 3
    order by place
    limit 5
  )
  select x.id, x.seller_id, x.title, x.price_millimes, x.selling_method, x.photo_paths[1:5],
    x.created_at, x.governorate, x.code, x.category, x.size, x.color, x.condition,
    x.description, x.score, x.from_buyer
  from (
    select s.id, s.seller_id, s.title, s.price_millimes, s.selling_method, s.photo_paths,
      s.created_at, s.shop_governorate as governorate, s.code, s.category, s.size, s.color,
      s.condition, s.description, s.score, false as from_buyer, s.place
    from sellers_row s
    union all
    select b.id, b.seller_id, b.title, b.price_millimes, b.selling_method, b.photo_paths,
      b.created_at, b.governorate, b.code, b.category, b.size, b.color,
      b.condition, b.description, 0::numeric, true, b.place
    from buyers_row b
  ) x
  order by x.from_buyer, x.place;
$$;
revoke all on function public.for_you_products(integer) from public, anon;
grant execute on function public.for_you_products(integer) to authenticated;
