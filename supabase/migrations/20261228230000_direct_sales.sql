-- ADR 0021: buying and price offers outside a live (scope 2.10, 3.5, 3.6,
-- 3.8). "Direct" means live_id is null. A direct sale uses the same tables,
-- the same product lock and the same order lifecycle as a live sale:
--   * buy_direct: "Echri taw" from the shop, held and sent in one call;
--   * make_direct_offer / answer_offer: "Proposi soum", each step is a line
--     in the private thread between the buyer and the seller;
--   * an accepted offer holds one piece in an open order that the buyer
--     confirms within the shop's window, or it goes back to stock.
-- Live selling is unchanged, apart from two fixes in the expiry job (see
-- close_order and expire_orders) and direct offers counting in the buyer's
-- limit of 10 open offers.

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------
alter table public.purchases
  alter column live_id drop not null,
  -- No line of buyers, auction or flash sale outside a live.
  add constraint purchases_outside_live check (
    live_id is not null
    or (status <> 'backup' and auction_id is null and flash_sale_id is null)
  );
alter table public.orders alter column live_id drop not null;
alter table public.price_offers alter column live_id drop not null;

create unique index price_offers_one_open_direct
  on public.price_offers (item_id, buyer_id)
  where live_id is null and status in ('pending', 'countered');

-- Each step of a direct offer is a message that points at the offer. The
-- check is one way only: deleting a product clears offer_id.
alter table public.messages
  add column offer_id uuid references public.price_offers (id) on delete set null,
  add column offer_event text check (
    offer_event in ('made', 'countered', 'accepted', 'rejected', 'withdrawn')),
  add constraint messages_offer_has_event check (offer_id is null or offer_event is not null);
create index messages_offer on public.messages (offer_id) where offer_id is not null;

-- ---------------------------------------------------------------------------
-- Existing functions that assumed a live
-- ---------------------------------------------------------------------------
-- Outside a live the window starts when the order is made.
create or replace function public.order_confirm_by(p_order public.orders)
returns timestamptz language sql stable as $$
  select case
    when p_order.status <> 'open' then null
    when p_order.live_id is null then
      p_order.created_at + make_interval(hours => coalesce(s.confirm_window_hours, 24))
    when l.ended_at is not null then
      greatest(l.ended_at, p_order.created_at)
        + make_interval(hours => coalesce(s.confirm_window_hours, 24))
  end
  from (select 1) x
  left join public.lives l on l.id = p_order.live_id
  left join public.shops s on s.seller_id = p_order.seller_id
$$;

-- Each direct sale is its own order; in a live they join the buyer's order.
create or replace function public.attach_purchase_to_order()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.status = 'reserved' then
    if new.live_id is null then
      if new.order_id is null then
        insert into public.orders (live_id, seller_id, buyer_id)
          values (null, new.seller_id, new.buyer_id)
          returning id into new.order_id;
      end if;
      return new;
    end if;
    insert into public.orders (live_id, seller_id, buyer_id)
      values (new.live_id, new.seller_id, new.buyer_id)
      on conflict (live_id, buyer_id)
        where status in ('open', 'awaiting_seller', 'confirmed')
        do update set updated_at = now()
      returning id into new.order_id;
  elsif new.order_id is not null and exists (
    select 1 from public.orders
    where id = new.order_id and status in ('open', 'awaiting_seller', 'confirmed')
  ) then
    new.order_id := null;
  end if;
  return new;
end;
$$;

-- A direct sale has no live chat to appear in.
create or replace function public.chat_purchase_event()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.live_id is null then return new; end if;
  insert into public.live_messages (live_id, author_id, kind, item_id, amount_millimes, created_at)
  values (
    new.live_id, new.buyer_id,
    case when new.auction_id is null then 'purchase' else 'auction_won' end::public.chat_kind,
    new.item_id,
    case when new.auction_id is null then null else new.price_millimes end,
    new.created_at
  );
  return new;
end;
$$;

create or replace function public.purchases_buyer_allowed()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.live_id is null then
    if public.is_blocked_between(new.buyer_id, new.seller_id) then
      perform public.rule_error('blocked');
    end if;
    return new;
  end if;
  perform public.check_buyer_allowed(new.live_id, new.buyer_id);
  return new;
end;
$$;

-- An offer is open while pending or countered and unexpired; one made in a
-- live also needs that live on air.
create or replace function public.offer_is_open(p public.price_offers)
returns boolean language sql stable set search_path = public as $$
  select p.status in ('pending', 'countered')
    and p.expires_at > now()
    and (p.live_id is null
         or exists (select 1 from lives l where l.id = p.live_id and l.status = 'live'))
$$;

-- A direct offer's notification opens the thread with from_id, and carries
-- the order once a piece is held. Its amount is the last one proposed.
create or replace function public.notify_offer(p public.price_offers, p_to_seller boolean)
returns void language plpgsql security definer set search_path = public as $$
declare
  v_title text;
  v_data jsonb;
begin
  select title into v_title from items where id = p.item_id;
  v_data := jsonb_build_object(
    'offer_id', p.id, 'live_id', p.live_id, 'item_id', p.item_id,
    'title', v_title, 'status', p.status, 'to_seller', p_to_seller,
    'amount_millimes', coalesce(case when p.status = 'countered' then p.counter_millimes end,
                                p.amount_millimes));
  if p.live_id is null then
    v_data := (v_data - 'live_id') || jsonb_build_object(
      'amount_millimes', coalesce(p.counter_millimes, p.amount_millimes),
      'conversation_id', (select id from conversations
                          where buyer_id = p.buyer_id and seller_id = p.seller_id),
      'order_id', (select order_id from purchases where id = p.purchase_id),
      'from_id', case when p_to_seller then p.buyer_id else p.seller_id end);
  end if;
  perform notify_user(
    case when p_to_seller then p.seller_id else p.buyer_id end,
    case when p_to_seller and p.status = 'pending' then 'offer_received'
         else 'offer_answered' end::notification_kind,
    v_data);
end;
$$;

-- Outside a live the seller hears about the order (order_update) and an
-- accepted offer tells both sides (offer_answered), so only the buyer of a
-- direct "Echri taw" gets a line here.
create or replace function public.notify_purchase() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_item public.items;
begin
  if new.live_id is null then
    if tg_op = 'INSERT' and new.status = 'reserved' and new.offer_id is null then
      perform notify_user(new.buyer_id, 'purchase_confirmed', jsonb_build_object(
        'order_id', new.order_id, 'item_id', new.item_id,
        'amount_millimes', new.price_millimes));
    end if;
    return null;
  end if;
  if new.status = 'reserved' and new.auction_id is null
    and (tg_op = 'INSERT' or old.status is distinct from 'reserved') then
    perform notify_user(new.buyer_id, 'purchase_confirmed', jsonb_build_object(
      'live_id', new.live_id, 'item_id', new.item_id,
      'amount_millimes', new.price_millimes));
  end if;
  -- Every Buy Now press, held or in line, goes to the seller. Auction wins
  -- and accepted offers have their own notifications.
  if tg_op = 'INSERT' and new.auction_id is null and new.offer_id is null then
    select * into v_item from items where id = new.item_id;
    perform notify_user(new.seller_id, 'buy_request', jsonb_build_object(
      'live_id', new.live_id, 'item_id', new.item_id, 'purchase_id', new.id,
      'buyer_id', new.buyer_id,
      'buyer_name', (select display_name from profiles where id = new.buyer_id),
      'buyer_phone', buyer_contact_phone(new.buyer_id),
      'title', v_item.title, 'code', v_item.code,
      'amount_millimes', new.price_millimes, 'position', new.position));
  end if;
  return null;
end;
$$;

-- A direct purchase is the only product of its order: passing it on would
-- leave an empty order that expires against the buyer, so the seller cancels
-- the order instead.
create or replace function public.pass_to_next(p_purchase_id uuid, p_seller_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_purchase public.purchases;
  v_next uuid;
begin
  select * into v_purchase from public.purchases where id = p_purchase_id;
  if not found then perform public.rule_error('notFound'); end if;
  if v_purchase.seller_id <> p_seller_id then perform public.rule_error('notOwner'); end if;
  if v_purchase.status = 'released' then return; end if;
  if exists (
    select 1 from public.orders
    where id = v_purchase.order_id
      and status not in ('open', 'awaiting_seller', 'confirmed', 'cancelled', 'expired')
  ) then
    perform public.rule_error('wrongOrderStatus');
  end if;
  if v_purchase.live_id is null and exists (
    select 1 from public.orders
    where id = v_purchase.order_id
      and status in ('open', 'awaiting_seller', 'confirmed')
  ) then
    perform public.rule_error('lastLine');
  end if;

  -- Same lock as buy_now, so a pass and a press never cross.
  perform 1 from public.items where id = v_purchase.item_id for update;

  update public.purchases set status = 'released', released_at = now()
  where id = p_purchase_id;

  if v_purchase.status = 'reserved' then
    select id into v_next from public.purchases
    where live_id = v_purchase.live_id and item_id = v_purchase.item_id
      and status = 'backup'
    order by position
    limit 1;
    if v_next is not null then
      update public.purchases set status = 'reserved' where id = v_next;
    else
      update public.items set stock = stock + 1 where id = v_purchase.item_id;
    end if;
  end if;
end;
$$;

-- Fix, also for live orders: when either side is frozen, orders_frozen skips
-- the update, and the products must then stay held.
create or replace function public.close_order(
  p_order_id uuid,
  p_status public.order_status,
  p_reason text default null
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_order public.orders;
  v_purchase uuid;
begin
  update public.orders
    set status = p_status, closed_at = now(), cancel_reason = p_reason,
        updated_at = now()
    where id = p_order_id
    returning * into v_order;
  if not found then return; end if;
  for v_purchase in
    select id from public.purchases
    where order_id = p_order_id and status = 'reserved'
    order by created_at
  loop
    perform public.pass_to_next(v_purchase, v_order.seller_id);
  end loop;
end;
$$;

-- One order that cannot be closed never stops the others.
create or replace function public.expire_orders()
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_id uuid;
  v_count integer := 0;
begin
  for v_id in
    select o.id from public.orders o
    where o.status = 'open' and public.order_confirm_by(o) <= now()
    for update skip locked
  loop
    begin
      perform public.close_order(v_id, 'expired');
      -- A frozen side keeps the order open: it did not expire.
      if exists (select 1 from public.orders where id = v_id and status = 'expired') then
        v_count := v_count + 1;
      end if;
    exception when others then
      raise warning 'expire_orders: order % kept: %', v_id, sqlerrm;
    end;
  end loop;
  return v_count;
end;
$$;

-- ---------------------------------------------------------------------------
-- Coupons: the rules no longer need an order
-- ---------------------------------------------------------------------------
create function public.check_coupon_for(
  p_buyer_id uuid,
  p_seller_id uuid,
  p_subtotal integer,
  p_code text,
  p_except_order uuid default null
)
returns public.coupons
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_coupon public.coupons;
begin
  select * into v_coupon from public.coupons
  where seller_id = p_seller_id and code = upper(btrim(coalesce(p_code, '')));
  -- Someone else's personal code answers like an unknown one.
  if not found or not v_coupon.active or v_coupon.expires_at <= now()
     or (v_coupon.buyer_id is not null and v_coupon.buyer_id <> p_buyer_id) then
    perform public.rule_error('couponNotValid');
  end if;
  if p_subtotal < v_coupon.min_subtotal_millimes then
    perform public.rule_error('couponMinimum');
  end if;
  if v_coupon.followers_only and not exists (
    select 1 from public.follows where follower_id = p_buyer_id and seller_id = p_seller_id
  ) then
    perform public.rule_error('couponFollowersOnly');
  end if;
  if v_coupon.returning_only and not exists (
    select 1 from public.orders
    where buyer_id = p_buyer_id and seller_id = p_seller_id and status = 'completed'
  ) then
    perform public.rule_error('couponReturningOnly');
  end if;
  if (v_coupon.max_uses is not null
      and public.coupon_uses(v_coupon.id, null, p_except_order) >= v_coupon.max_uses)
     or (v_coupon.once_per_buyer
      and public.coupon_uses(v_coupon.id, p_buyer_id, p_except_order) > 0) then
    perform public.rule_error('couponUsedUp');
  end if;
  return v_coupon;
end;
$$;

create or replace function public.check_coupon(p_buyer_id uuid, p_order_id uuid, p_code text)
returns public.coupons
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_order public.orders;
begin
  select * into v_order from public.orders where id = p_order_id;
  if not found or v_order.buyer_id <> p_buyer_id then perform public.rule_error('notFound'); end if;
  return public.check_coupon_for(
    p_buyer_id, v_order.seller_id, public.order_subtotal(p_order_id), p_code, p_order_id);
end;
$$;

-- The discount the code would give on one product at its current price.
create function public.preview_coupon_direct(p_buyer_id uuid, p_item_id uuid, p_code text)
returns integer
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_item public.items;
  v_coupon public.coupons;
begin
  select * into v_item from public.items where id = p_item_id;
  if not found then perform public.rule_error('notFound'); end if;
  v_coupon := public.check_coupon_for(
    p_buyer_id, v_item.seller_id, v_item.price_millimes, p_code);
  return public.coupon_discount(v_coupon.kind, v_coupon.value, v_item.price_millimes);
end;
$$;

-- ---------------------------------------------------------------------------
-- Buying outside a live
-- ---------------------------------------------------------------------------
-- Who may buy this product outside a live. The caller holds the product
-- lock. The frozen seller is checked here because orders_frozen skips
-- without an error when there is no signed-in user.
create function public.check_direct_sale(p_item public.items, p_buyer_id uuid)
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
     or is_frozen(p_item.seller_id)
     or not exists (select 1 from profiles where id = p_item.seller_id and is_seller) then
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

-- Takes one piece at p_price. The caller holds the product lock and has run
-- check_direct_sale. Triggers on purchases create the order and apply the
-- account limits.
create function public.hold_direct(
  p_purchase_id uuid,
  p_item public.items,
  p_buyer_id uuid,
  p_price integer,
  p_offer_id uuid
)
returns public.purchases
language plpgsql
security definer
set search_path = public
as $$
declare
  v_result public.purchases;
begin
  update items set stock = stock - 1 where id = p_item.id;
  insert into purchases
    (id, live_id, item_id, buyer_id, seller_id, price_millimes, position, status, offer_id)
  values
    (p_purchase_id, null, p_item.id, p_buyer_id, p_item.seller_id, p_price, 1, 'reserved',
     p_offer_id)
  returning * into v_result;
  return v_result;
end;
$$;

-- "Echri taw" outside a live: holds the piece and sends the order in one
-- transaction, so any refusal leaves nothing behind. Retrying with the same
-- id returns the same order.
create function public.buy_direct(
  p_id uuid,
  p_buyer_id uuid,
  p_item_id uuid,
  p_address_id uuid,
  p_expected_price integer,
  p_expected_total integer,
  p_coupon_code text default null
)
returns public.orders
language plpgsql
security definer
set search_path = public
as $$
declare
  v_existing public.purchases;
  v_item public.items;
  v_purchase public.purchases;
  v_summary public.order_summaries;
  v_order public.orders;
begin
  select * into v_existing from purchases where id = p_id;
  if not found then
    select * into v_item from items where id = p_item_id for update;
    if not found then perform rule_error('notFound'); end if;
    -- A double tap waited on this lock while the first one finished.
    select * into v_existing from purchases where id = p_id;
  end if;
  if v_existing.id is not null then
    if v_existing.buyer_id <> p_buyer_id then perform rule_error('notOwner'); end if;
    select * into v_order from orders where id = v_existing.order_id;
    if not found then perform rule_error('notFound'); end if;
    return v_order;
  end if;

  perform check_direct_sale(v_item, p_buyer_id);
  if v_item.price_millimes is distinct from p_expected_price then
    perform rule_error('priceChanged');
  end if;
  v_purchase := hold_direct(p_id, v_item, p_buyer_id, v_item.price_millimes, null);
  v_summary := checkout_order(v_purchase.order_id, p_buyer_id, p_address_id, p_coupon_code);
  if p_expected_total is null or v_summary.total_millimes > p_expected_total then
    perform rule_error('priceChanged');
  end if;
  select * into v_order from orders where id = v_purchase.order_id;
  -- orders_frozen skipped the checkout: one side was frozen meanwhile.
  if v_order.status <> 'awaiting_seller' then perform rule_error('accountFrozen'); end if;
  return v_order;
end;
$$;

-- ---------------------------------------------------------------------------
-- Offers outside a live
-- ---------------------------------------------------------------------------
-- One step of a direct offer as a line in the thread of the offer's buyer
-- and seller. No notification: notify_offer sends the only one. The body
-- holds only the amount; the app draws the card in the user's language.
create function public.post_offer_message(
  p_offer public.price_offers,
  p_sender uuid,
  p_event text,
  p_message_id uuid
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_amount integer := coalesce(p_offer.counter_millimes, p_offer.amount_millimes);
  v_conv uuid;
  v_at timestamptz;
begin
  insert into conversations (buyer_id, seller_id)
  values (p_offer.buyer_id, p_offer.seller_id)
  on conflict (buyer_id, seller_id) do update set last_message_at = now()
  returning id into v_conv;

  insert into messages (id, conversation_id, sender_id, body, offer_id, offer_event)
  values (p_message_id, v_conv, p_sender,
    (v_amount / 1000) || '.' || lpad((v_amount % 1000)::text, 3, '0') || ' DT',
    p_offer.id, p_event)
  returning created_at into v_at;

  update conversations set last_message_at = v_at,
    buyer_read_at = case when p_sender = buyer_id then v_at else buyer_read_at end,
    seller_read_at = case when p_sender = seller_id then v_at else seller_read_at end
  where id = v_conv;
end;
$$;

-- "Proposi soum" outside a live. Same range as in a live (at least half the
-- price and below it), 24 hours, one open per product, 10 open per buyer.
-- Retrying with the same id returns the same offer.
create function public.make_direct_offer(
  p_id uuid,
  p_buyer_id uuid,
  p_item_id uuid,
  p_amount integer,
  p_expected_price integer
)
returns public.price_offers
language plpgsql
security definer
set search_path = public
as $$
declare
  v_offer public.price_offers;
  v_item public.items;
begin
  select * into v_offer from price_offers where id = p_id;
  if not found then
    select * into v_item from items where id = p_item_id for update;
    if not found then perform rule_error('notFound'); end if;
    select * into v_offer from price_offers where id = p_id;
  end if;
  if v_offer.id is not null then
    if v_offer.buyer_id <> p_buyer_id then perform rule_error('notOwner'); end if;
    return v_offer;
  end if;

  perform check_direct_sale(v_item, p_buyer_id);
  if v_item.price_millimes is distinct from p_expected_price then
    perform rule_error('priceChanged');
  end if;
  if p_amount is null or p_amount::bigint * 2 < v_item.price_millimes
     or p_amount >= v_item.price_millimes then
    perform rule_error('invalidOffer');
  end if;
  if exists (select 1 from price_offers o
             where o.item_id = p_item_id and o.buyer_id = p_buyer_id and offer_is_open(o)) then
    perform rule_error('offerAlreadyOpen');
  end if;
  if (select count(*) from price_offers o
      where o.buyer_id = p_buyer_id and offer_is_open(o)) >= 10 then
    perform rule_error('limitReached');
  end if;
  -- An expired offer on the same product gives way to the new one.
  update price_offers set status = 'withdrawn', answered_at = now()
  where live_id is null and item_id = p_item_id and buyer_id = p_buyer_id
    and status in ('pending', 'countered');

  insert into price_offers
    (id, live_id, item_id, buyer_id, seller_id, regular_price_millimes, amount_millimes)
  values
    (p_id, null, p_item_id, p_buyer_id, v_item.seller_id, v_item.price_millimes, p_amount)
  returning * into v_offer;
  perform post_offer_message(v_offer, p_buyer_id, 'made', p_id);
  perform notify_offer(v_offer, true);
  return v_offer;
end;
$$;

-- The seller answers a pending offer (accept, reject, counter), or the
-- buyer answers a counter (accept, reject) or withdraws an open offer.
-- Called by the `offers` Edge Function with the caller's id. The second half
-- is for offers made in a live, unchanged.
create or replace function public.answer_offer(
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
  v_item public.items;
  v_price integer;
  v_blocked boolean;
begin
  select * into v_offer from price_offers where id = p_offer_id for update;
  if not found or p_user_id not in (v_offer.buyer_id, v_offer.seller_id) then
    perform rule_error('notFound');
  end if;
  v_seller := p_user_id = v_offer.seller_id;

  if v_offer.live_id is null then
    -- A retried answer finds the offer already in the state it asked for.
    if (p_action = 'accept' and v_offer.status = 'accepted')
       or (p_action = 'reject' and v_offer.status = 'rejected')
       or (p_action = 'withdraw' and v_offer.status = 'withdrawn' and not v_seller)
       or (p_action = 'counter' and v_offer.status = 'countered' and v_seller
           and v_offer.counter_millimes = p_counter) then
      return v_offer;
    end if;
    if not offer_is_open(v_offer) then perform rule_error('offerClosed'); end if;
    if p_action is null
       or p_action not in ('accept', 'reject', 'counter', 'withdraw')
       or (p_action = 'withdraw' and v_seller)
       or (p_action = 'counter' and not v_seller) then
      perform rule_error('invalidOffer');
    end if;
    -- The seller answers a pending offer, the buyer a countered one.
    if p_action <> 'withdraw'
       and v_offer.status <> (case when v_seller then 'pending' else 'countered' end)::offer_status then
      perform rule_error('offerClosed');
    end if;
    v_blocked := is_blocked_between(v_offer.buyer_id, v_offer.seller_id);

    if p_action = 'accept' then
      v_price := coalesce(v_offer.counter_millimes, v_offer.amount_millimes);
      select * into v_item from items where id = v_offer.item_id for update;
      perform check_direct_sale(v_item, v_offer.buyer_id);
      -- The product now costs the agreed price or less: just buy it.
      if v_item.price_millimes <= v_price then perform rule_error('priceChanged'); end if;
      v_purchase := (hold_direct(
        gen_random_uuid(), v_item, v_offer.buyer_id, v_price, v_offer.id)).id;
      update price_offers set status = 'accepted', purchase_id = v_purchase,
        answered_at = now() where id = p_offer_id returning * into v_offer;
    elsif p_action = 'counter' then
      if v_blocked then perform rule_error('blocked'); end if;
      if p_counter is null or p_counter <= v_offer.amount_millimes
         or p_counter >= v_offer.regular_price_millimes then
        perform rule_error('invalidOffer');
      end if;
      update price_offers set status = 'countered', counter_millimes = p_counter,
        answered_at = now() where id = p_offer_id returning * into v_offer;
    else
      update price_offers
      set status = (case p_action when 'reject' then 'rejected' else 'withdrawn' end)::offer_status,
        answered_at = now()
      where id = p_offer_id returning * into v_offer;
      -- Closing an offer still works after a block, without a word to the
      -- other side.
      if v_blocked then return v_offer; end if;
    end if;

    perform post_offer_message(v_offer, p_user_id, v_offer.status::text, gen_random_uuid());
    if p_action <> 'withdraw' then perform notify_offer(v_offer, not v_seller); end if;
    return v_offer;
  end if;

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

-- ---------------------------------------------------------------------------
-- Only Edge Functions (service role) call the three entry points
-- ---------------------------------------------------------------------------
revoke execute on function public.buy_direct(uuid, uuid, uuid, uuid, integer, integer, text)
  from public, anon, authenticated;
revoke execute on function public.make_direct_offer(uuid, uuid, uuid, integer, integer)
  from public, anon, authenticated;
revoke execute on function public.preview_coupon_direct(uuid, uuid, text)
  from public, anon, authenticated;
revoke execute on function public.check_direct_sale(public.items, uuid)
  from public, anon, authenticated;
revoke execute on function public.hold_direct(uuid, public.items, uuid, integer, uuid)
  from public, anon, authenticated;
revoke execute on function public.post_offer_message(public.price_offers, uuid, text, uuid)
  from public, anon, authenticated;
revoke execute on function public.check_coupon_for(uuid, uuid, integer, text, uuid)
  from public, anon, authenticated;
grant execute on function public.buy_direct(uuid, uuid, uuid, uuid, integer, integer, text)
  to service_role;
grant execute on function public.make_direct_offer(uuid, uuid, uuid, integer, integer)
  to service_role;
grant execute on function public.preview_coupon_direct(uuid, uuid, text) to service_role;
