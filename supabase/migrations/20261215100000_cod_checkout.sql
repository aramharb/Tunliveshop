-- P1-11 Cash-on-delivery checkout (scope 3.9, section 10). No card, no wallet:
-- the buyer pays the courier in cash.

alter table public.orders
  add column recipient_name text check (char_length(btrim(recipient_name)) between 1 and 80),
  add column phone text check (phone ~ '^\+216[234579][0-9]{7}$'),
  add column second_phone text check (second_phone ~ '^\+216[234579][0-9]{7}$'),
  add column governorate public.governorate,
  add column delegation text check (char_length(btrim(delegation)) between 1 and 80),
  add column street text check (char_length(btrim(street)) between 1 and 200),
  add column instructions text check (char_length(instructions) <= 300),
  add column delivery_fee_millimes integer check (delivery_fee_millimes >= 0),
  add column checked_out_at timestamptz,
  -- What the buyer agreed to. If products are added or passed on later, the
  -- order goes back to 'open' so the buyer confirms the new amount.
  add column confirmed_subtotal_millimes integer;

-- A sent order has its delivery details and fee.
alter table public.orders add constraint orders_checkout_complete check (
  status = 'open' or (
    recipient_name is not null and phone is not null and governorate is not null
    and delegation is not null and street is not null
    and delivery_fee_millimes is not null and checked_out_at is not null
  )
);

-- The view gains the new columns and the cash total.
drop view public.order_summaries;
create view public.order_summaries
with (security_invoker = true) as
select
  o.*,
  coalesce(sum(p.price_millimes), 0)::integer as subtotal_millimes,
  count(p.id)::integer as item_count,
  (coalesce(sum(p.price_millimes), 0) + coalesce(o.delivery_fee_millimes, 0))::integer
    as total_millimes
from public.orders o
left join public.purchases p on p.order_id = o.id
group by o.id;

grant select on public.order_summaries to authenticated;

create or replace function public.order_subtotal(p_order_id uuid)
returns integer language sql stable as $$
  select coalesce(sum(price_millimes), 0)::integer
  from public.purchases where order_id = p_order_id
$$;

-- Reopen a sent order whose products changed (runs after the attach trigger).
create or replace function public.reopen_changed_orders()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.orders o set status = 'open', updated_at = now()
  where o.status = 'awaiting_seller'
    and o.id in (new.order_id, case when tg_op = 'UPDATE' then old.order_id end)
    and o.confirmed_subtotal_millimes is distinct from public.order_subtotal(o.id);
  return null;
end;
$$;

create trigger purchases_reopen_order
  after insert or update of status on public.purchases
  for each row execute function public.reopen_changed_orders();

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
