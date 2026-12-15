-- P1-12 Order lifecycle, part 1 (scope 11 steps 1 to 3, 2.15, 3.10, 12).
-- open (buyer to confirm) -> awaiting_seller -> confirmed; or expired when the
-- buyer does not confirm in time, or cancelled by the seller with a reason.
-- Closing an order passes each product to the next buyer in line, or back to
-- stock. The rest of the lifecycle (preparing … completed) is P2-01.

-- How long buyers have to confirm, per shop (scope 12, "configurable
-- confirmation window"). Counted from the end of the live, or from when the
-- order was made if later (a backup who got the product after the live).
alter table public.shops
  add column confirm_window_hours integer not null default 24
    check (confirm_window_hours between 1 and 72);

alter table public.orders
  add column seller_confirmed_at timestamptz,
  add column closed_at timestamptz,
  add column cancel_reason text
    check (char_length(btrim(cancel_reason)) between 3 and 300);

-- An order closed before checkout has no delivery details: the checkout
-- rule now covers the statuses that need them.
alter table public.orders drop constraint orders_checkout_complete;
alter table public.orders add constraint orders_checkout_complete check (
  status not in ('awaiting_seller', 'confirmed') or (
    recipient_name is not null and phone is not null and governorate is not null
    and delegation is not null and street is not null
    and delivery_fee_millimes is not null and checked_out_at is not null
  )
);

alter table public.orders add constraint orders_closed_complete check (
  (status not in ('expired', 'cancelled') or closed_at is not null)
  and (status <> 'cancelled' or cancel_reason is not null)
  and (status <> 'confirmed' or seller_confirmed_at is not null)
);

-- One active order per buyer and live; a closed one is kept as history and
-- a later purchase starts a new order.
alter table public.orders drop constraint orders_live_id_buyer_id_key;
create unique index orders_one_active on public.orders (live_id, buyer_id)
  where status in ('open', 'awaiting_seller', 'confirmed');

-- A released purchase leaves an active order (the seller passed it on), but
-- stays a line of a closed one, so the buyer's history shows what it held.
create or replace function public.attach_purchase_to_order()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.status = 'reserved' then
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

-- When an open order expires unless the buyer confirms; null otherwise.
create or replace function public.order_confirm_by(p_order public.orders)
returns timestamptz language sql stable as $$
  select case when p_order.status = 'open' and l.ended_at is not null then
    greatest(l.ended_at, p_order.created_at)
      + make_interval(hours => coalesce(s.confirm_window_hours, 24))
  end
  from public.lives l
  left join public.shops s on s.seller_id = p_order.seller_id
  where l.id = p_order.live_id
$$;

-- Closes an order and passes each of its products on. Internal.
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
  for v_purchase in
    select id from public.purchases
    where order_id = p_order_id and status = 'reserved'
    order by created_at
  loop
    perform public.pass_to_next(v_purchase, v_order.seller_id);
  end loop;
end;
$$;
revoke execute on function public.close_order(uuid, public.order_status, text) from public;

-- Run every few minutes (pg_cron, see supabase/README.md). Returns how many
-- orders expired.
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
    perform public.close_order(v_id, 'expired');
    v_count := v_count + 1;
  end loop;
  return v_count;
end;
$$;
revoke execute on function public.expire_orders() from public;

-- The seller confirms an order the buyer sent (scope 11, step 3).
create or replace function public.confirm_order(p_order_id uuid, p_seller_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_order public.orders;
begin
  select * into v_order from public.orders where id = p_order_id for update;
  if not found then perform public.rule_error('notFound'); end if;
  if v_order.seller_id <> p_seller_id then perform public.rule_error('notOwner'); end if;
  if v_order.status <> 'awaiting_seller' then perform public.rule_error('wrongOrderStatus'); end if;
  update public.orders
    set status = 'confirmed', seller_confirmed_at = now(), updated_at = now()
    where id = p_order_id;
end;
$$;

-- The seller cancels an order that is not closed, with a reason (2.15).
create or replace function public.cancel_order(
  p_order_id uuid,
  p_seller_id uuid,
  p_reason text
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_order public.orders;
  v_reason text := btrim(coalesce(p_reason, ''));
begin
  select * into v_order from public.orders where id = p_order_id for update;
  if not found then perform public.rule_error('notFound'); end if;
  if v_order.seller_id <> p_seller_id then perform public.rule_error('notOwner'); end if;
  if v_order.status not in ('open', 'awaiting_seller', 'confirmed') then
    perform public.rule_error('wrongOrderStatus');
  end if;
  if char_length(v_reason) not between 3 and 300 then
    perform public.rule_error('invalidReason');
  end if;
  perform public.close_order(p_order_id, 'cancelled', v_reason);
end;
$$;

-- The view gains the deadline.
drop function public.checkout_order(uuid, uuid, uuid);
drop view public.order_summaries;
create view public.order_summaries
with (security_invoker = true) as
select
  o.*,
  coalesce(sum(p.price_millimes), 0)::integer as subtotal_millimes,
  count(p.id)::integer as item_count,
  (coalesce(sum(p.price_millimes), 0) + coalesce(o.delivery_fee_millimes, 0))::integer
    as total_millimes,
  public.order_confirm_by(o) as confirm_by
from public.orders o
left join public.purchases p on p.order_id = o.id
group by o.id;
grant select on public.order_summaries to authenticated;

-- The checkout. The address is read from the buyer's own address book on
-- the server, and the fee from the seller's shop; the app sends only ids.
create or replace function public.checkout_order(
  p_order_id uuid,
  p_buyer_id uuid,
  p_address_id uuid
)
returns public.order_summaries
language plpgsql
security definer
set search_path = public
as $$
declare
  v_order public.orders;
  v_address public.addresses;
  v_subtotal integer;
  v_result public.order_summaries;
begin
  select * into v_order from public.orders where id = p_order_id for update;
  if not found or v_order.buyer_id <> p_buyer_id then
    perform public.rule_error('notFound');
  end if;
  if v_order.status <> 'open' then perform public.rule_error('orderNotOpen'); end if;
  v_subtotal := public.order_subtotal(p_order_id);
  if not exists (select 1 from public.purchases where order_id = p_order_id) then
    perform public.rule_error('emptyOrder');
  end if;
  select * into v_address from public.addresses
    where id = p_address_id and user_id = p_buyer_id;
  if not found then perform public.rule_error('notFound'); end if;

  update public.orders set
    status = 'awaiting_seller',
    recipient_name = v_address.recipient_name,
    phone = v_address.phone,
    second_phone = v_address.second_phone,
    governorate = v_address.governorate,
    delegation = v_address.delegation,
    street = v_address.street,
    instructions = v_address.instructions,
    -- Same default as a shop with no fee set (7 DT).
    delivery_fee_millimes = coalesce(
      public.delivery_fee_for(v_order.seller_id, v_address.governorate), 7000),
    checked_out_at = now(),
    confirmed_subtotal_millimes = v_subtotal,
    updated_at = now()
  where id = p_order_id;

  select * into v_result from public.order_summaries where id = p_order_id;
  return v_result;
end;
$$;
