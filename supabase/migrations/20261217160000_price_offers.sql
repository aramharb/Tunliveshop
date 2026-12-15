-- P3-07 (part 2): buyer price offers (scope 2.10, 3.5).
--
-- During a live, a buyer may offer a lower price on a fixed-price product in
-- stock. The seller accepts, refuses or counters; the buyer accepts or
-- refuses a counter, or withdraws. An accepted offer holds one piece for the
-- buyer at the agreed price, like Buy now, so it joins their order in that
-- live. Rules, also in lib/features/offers/domain/price_offer.dart:
--   * an offer is at least half the price and below it (invalidOffer);
--   * a counter is above the offer and below the price (invalidOffer);
--   * one open offer per buyer and product in a live (offerAlreadyOpen), at
--     most 10 open offers per buyer in lives on air (limitReached);
--   * an offer is open while pending or countered, for 24 hours, and only
--     while the live is on air (offerClosed otherwise);
--   * a buyer who already holds the product in that live cannot offer on it
--     (notForSale); nobody offers to someone who blocked them (blocked).

alter type public.notification_kind add value 'offer_received';
alter type public.notification_kind add value 'offer_answered';

create type public.offer_status as enum (
  'pending',   -- waiting for the seller
  'countered', -- the seller proposed another price, waiting for the buyer
  'accepted',  -- a piece is held at the agreed price (purchase_id)
  'rejected',
  'withdrawn'
);

create table public.price_offers (
  id uuid primary key,
  live_id uuid not null references public.lives (id) on delete cascade,
  item_id uuid not null references public.items (id) on delete cascade,
  buyer_id uuid not null references public.profiles (id) on delete cascade,
  seller_id uuid not null references public.profiles (id) on delete cascade,
  regular_price_millimes integer not null check (regular_price_millimes > 0),
  amount_millimes integer not null check (amount_millimes > 0),
  counter_millimes integer check (counter_millimes > 0),
  status public.offer_status not null default 'pending',
  purchase_id uuid references public.purchases (id) on delete set null,
  created_at timestamptz not null default now(),
  answered_at timestamptz,
  expires_at timestamptz not null default now() + interval '24 hours',
  check (buyer_id <> seller_id)
);
create index price_offers_live on public.price_offers (live_id, created_at);
create index price_offers_buyer on public.price_offers (buyer_id, created_at desc);
create unique index price_offers_one_open on public.price_offers (live_id, item_id, buyer_id)
  where status in ('pending', 'countered');

alter table public.purchases add column offer_id uuid references public.price_offers (id);

alter table public.price_offers enable row level security;
create policy price_offers_read on public.price_offers for select to authenticated
  using (auth.uid() in (buyer_id, seller_id));
revoke all on public.price_offers from anon, authenticated;
grant select on public.price_offers to authenticated;

create or replace function public.notification_group(p_kind public.notification_kind)
returns text language sql immutable as $$
  select case p_kind::text
    when 'followed_live' then 'lives'
    when 'outbid' then 'auctions'
    when 'auction_won' then 'auctions'
    when 'low_stock' then 'selling'
    when 'application_reviewed' then 'selling'
    when 'review_received' then 'selling'
    when 'offer_received' then 'selling'
    when 'message_received' then 'messages'
    else 'orders'
  end
$$;

-- An offer is open while pending or countered, unexpired, in a live on air.
create function public.offer_is_open(p public.price_offers)
returns boolean language sql stable set search_path = public as $$
  select p.status in ('pending', 'countered')
    and p.expires_at > now()
    and exists (select 1 from lives l where l.id = p.live_id and l.status = 'live')
$$;
revoke execute on function public.offer_is_open(public.price_offers) from public, anon;

create function public.notify_offer(p public.price_offers, p_to_seller boolean)
returns void language plpgsql security definer set search_path = public as $$
declare v_title text;
begin
  select title into v_title from items where id = p.item_id;
  perform notify_user(
    case when p_to_seller then p.seller_id else p.buyer_id end,
    case when p_to_seller and p.status = 'pending' then 'offer_received'
         else 'offer_answered' end::notification_kind,
    jsonb_build_object(
      'offer_id', p.id, 'live_id', p.live_id, 'item_id', p.item_id,
      'title', v_title, 'status', p.status, 'to_seller', p_to_seller,
      'amount_millimes', coalesce(case when p.status = 'countered' then p.counter_millimes end,
                                  p.amount_millimes)));
end;
$$;
revoke execute on function public.notify_offer(public.price_offers, boolean)
  from public, anon, authenticated;

-- The buyer offers p_amount on a product of the live. Called by the
-- `offers` Edge Function with the caller's id. Retrying with the same id
-- returns the same offer.
create function public.make_offer(
  p_id uuid,
  p_buyer_id uuid,
  p_live_id uuid,
  p_item_id uuid,
  p_amount integer
)
returns public.price_offers
language plpgsql
security definer
set search_path = public
as $$
declare
  v_live public.lives;
  v_item public.items;
  v_offer public.price_offers;
begin
  select * into v_offer from price_offers where id = p_id;
  if found then
    if v_offer.buyer_id <> p_buyer_id then perform rule_error('notOwner'); end if;
    return v_offer;
  end if;

  select * into v_live from lives where id = p_live_id;
  if not found then perform rule_error('notFound'); end if;
  if v_live.status <> 'live' then perform rule_error('liveNotOn'); end if;
  select * into v_item from items where id = p_item_id;
  if not found or v_item.seller_id <> v_live.seller_id then perform rule_error('notFound'); end if;
  if v_item.selling_method <> 'fixed_price' or v_item.status <> 'active'
     or p_buyer_id = v_live.seller_id then
    perform rule_error('notForSale');
  end if;
  if v_item.stock <= 0 then perform rule_error('soldOut'); end if;
  if is_blocked_between(p_buyer_id, v_live.seller_id) then perform rule_error('blocked'); end if;
  if exists (select 1 from purchases
             where live_id = p_live_id and item_id = p_item_id
               and buyer_id = p_buyer_id and status <> 'released') then
    perform rule_error('notForSale');
  end if;
  if p_amount is null or p_amount * 2 < v_item.price_millimes
     or p_amount >= v_item.price_millimes then
    perform rule_error('invalidOffer');
  end if;
  if exists (select 1 from price_offers o
             where o.live_id = p_live_id and o.item_id = p_item_id
               and o.buyer_id = p_buyer_id and offer_is_open(o)) then
    perform rule_error('offerAlreadyOpen');
  end if;
  if (select count(*) from price_offers o
      where o.buyer_id = p_buyer_id and offer_is_open(o)) >= 10 then
    perform rule_error('limitReached');
  end if;
  -- An old open offer on the same product that is no longer open (its live
  -- went off air and on again, or it expired) gives way to the new one.
  update price_offers set status = 'withdrawn', answered_at = now()
  where live_id = p_live_id and item_id = p_item_id and buyer_id = p_buyer_id
    and status in ('pending', 'countered');

  insert into price_offers
    (id, live_id, item_id, buyer_id, seller_id, regular_price_millimes, amount_millimes)
  values
    (p_id, p_live_id, p_item_id, p_buyer_id, v_live.seller_id, v_item.price_millimes, p_amount)
  returning * into v_offer;
  perform notify_offer(v_offer, true);
  return v_offer;
end;
$$;

-- Holds one piece for the buyer at p_price, like Buy now with stock.
create function public.accept_offer_purchase(p_offer public.price_offers, p_price integer)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_item public.items;
  v_position integer;
  v_purchase_id uuid := gen_random_uuid();
begin
  select * into v_item from items where id = p_offer.item_id for update;
  if not found or v_item.status <> 'active' then perform rule_error('notForSale'); end if;
  if v_item.stock <= 0 then perform rule_error('soldOut'); end if;
  if exists (select 1 from purchases
             where live_id = p_offer.live_id and item_id = p_offer.item_id
               and buyer_id = p_offer.buyer_id and status <> 'released') then
    perform rule_error('offerClosed');
  end if;
  select coalesce(max(position), 0) + 1 into v_position
  from purchases where live_id = p_offer.live_id and item_id = p_offer.item_id;
  update items set stock = stock - 1 where id = v_item.id;
  insert into purchases
    (id, live_id, item_id, buyer_id, seller_id, price_millimes, position, status, offer_id)
  values
    (v_purchase_id, p_offer.live_id, p_offer.item_id, p_offer.buyer_id, p_offer.seller_id,
     p_price, v_position, 'reserved', p_offer.id);
  return v_purchase_id;
end;
$$;
revoke execute on function public.accept_offer_purchase(public.price_offers, integer)
  from public, anon, authenticated;

-- The seller answers a pending offer (accept, reject, counter), or the
-- buyer answers a counter (accept, reject) or withdraws an open offer.
-- Called by the `offers` Edge Function with the caller's id.
create function public.answer_offer(
  p_offer_id uuid,
  p_user_id uuid,
  p_action text,
  p_counter integer default null
)
returns public.price_offers
language plpgsql
security definer
set search_path = public
as $$
declare
  v_offer public.price_offers;
  v_seller boolean;
  v_purchase uuid;
begin
  select * into v_offer from price_offers where id = p_offer_id for update;
  if not found or p_user_id not in (v_offer.buyer_id, v_offer.seller_id) then
    perform rule_error('notFound');
  end if;
  v_seller := p_user_id = v_offer.seller_id;
  if not offer_is_open(v_offer) then perform rule_error('offerClosed'); end if;

  if v_seller then
    if v_offer.status <> 'pending' then perform rule_error('offerClosed'); end if;
    case p_action
      when 'accept' then
        v_purchase := accept_offer_purchase(v_offer, v_offer.amount_millimes);
        update price_offers set status = 'accepted', purchase_id = v_purchase,
          answered_at = now() where id = p_offer_id returning * into v_offer;
      when 'reject' then
        update price_offers set status = 'rejected', answered_at = now()
        where id = p_offer_id returning * into v_offer;
      when 'counter' then
        if p_counter is null or p_counter <= v_offer.amount_millimes
           or p_counter >= v_offer.regular_price_millimes then
          perform rule_error('invalidOffer');
        end if;
        update price_offers set status = 'countered', counter_millimes = p_counter,
          answered_at = now() where id = p_offer_id returning * into v_offer;
      else perform rule_error('invalidOffer');
    end case;
    perform notify_offer(v_offer, false);
  else
    case p_action
      when 'accept' then
        if v_offer.status <> 'countered' then perform rule_error('offerClosed'); end if;
        v_purchase := accept_offer_purchase(v_offer, v_offer.counter_millimes);
        update price_offers set status = 'accepted', purchase_id = v_purchase,
          answered_at = now() where id = p_offer_id returning * into v_offer;
        perform notify_offer(v_offer, true);
      when 'reject' then
        if v_offer.status <> 'countered' then perform rule_error('offerClosed'); end if;
        update price_offers set status = 'rejected', answered_at = now()
        where id = p_offer_id returning * into v_offer;
        perform notify_offer(v_offer, true);
      when 'withdraw' then
        update price_offers set status = 'withdrawn', answered_at = now()
        where id = p_offer_id returning * into v_offer;
      else perform rule_error('invalidOffer');
    end case;
  end if;
  return v_offer;
end;
$$;

revoke execute on function public.make_offer(uuid, uuid, uuid, uuid, integer)
  from public, anon, authenticated;
revoke execute on function public.answer_offer(uuid, uuid, text, integer)
  from public, anon, authenticated;
grant execute on function public.make_offer(uuid, uuid, uuid, uuid, integer) to service_role;
grant execute on function public.answer_offer(uuid, uuid, text, integer) to service_role;
