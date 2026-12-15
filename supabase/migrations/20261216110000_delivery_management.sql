-- P2-03 Delivery management, done by hand (scope 2.16): a free-delivery rule,
-- the shipment (carrier, tracking number, number of packages), and recording
-- the cash the delivery company hands over, many orders at once, so the
-- seller can reconcile cash collected against cash received.
-- Integrations with delivery companies wait for the owner's choice (P2-04).

alter table public.shops
  add column free_delivery_from_millimes integer
    check (free_delivery_from_millimes between 1 and 10000000);

alter table public.orders
  add column carrier text check (char_length(btrim(carrier)) between 1 and 60),
  add column tracking_number text check (char_length(btrim(tracking_number)) between 1 and 60),
  add column package_count integer not null default 1 check (package_count between 1 and 10);

-- Cash the delivery company handed over, for one or more orders.
create table public.settlements (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null references public.profiles (id),
  amount_millimes integer not null check (amount_millimes >= 0),
  order_count integer not null check (order_count > 0),
  reference text check (char_length(btrim(reference)) between 1 and 80),
  created_at timestamptz not null default now()
);
create index settlements_seller on public.settlements (seller_id, created_at desc);
alter table public.settlements enable row level security;
create policy settlements_read on public.settlements for select to authenticated
  using (seller_id = auth.uid());
revoke all on public.settlements from anon, authenticated;
grant select on public.settlements to authenticated;

alter table public.orders
  add column settlement_id uuid references public.settlements (id);

-- The fee at checkout: free from the shop's threshold, else by governorate.
create or replace function public.checkout_fee(
  p_seller uuid,
  p_to public.governorate,
  p_subtotal integer
)
returns integer language sql stable as $$
  select case
    when s.free_delivery_from_millimes is not null
         and p_subtotal >= s.free_delivery_from_millimes then 0
    -- Same default as a shop with no fee set (7 DT).
    else coalesce(public.delivery_fee_for(p_seller, p_to), 7000)
  end
  from (select 1) x
  left join public.shops s on s.seller_id = p_seller
$$;

-- The seller records how the order travels. Possible from confirmation until
-- the package is delivered.
create or replace function public.set_shipment(
  p_order_id uuid,
  p_seller_id uuid,
  p_carrier text,
  p_tracking text,
  p_packages integer
)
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
  if v_order.status not in ('confirmed', 'preparing', 'ready', 'shipped',
                            'out_for_delivery', 'delivery_failed') then
    perform public.rule_error('wrongOrderStatus');
  end if;
  if coalesce(p_packages, 0) not between 1 and 10
     or char_length(coalesce(btrim(p_carrier), '')) > 60
     or char_length(coalesce(btrim(p_tracking), '')) > 60 then
    perform public.rule_error('invalidShipment');
  end if;
  update public.orders set
    carrier = nullif(btrim(coalesce(p_carrier, '')), ''),
    tracking_number = nullif(btrim(coalesce(p_tracking, '')), ''),
    package_count = p_packages,
    updated_at = now()
  where id = p_order_id;
end;
$$;

-- The delivery company handed over the cash of these orders.
create or replace function public.record_settlement(
  p_seller_id uuid,
  p_order_ids uuid[],
  p_reference text
)
returns public.settlements
language plpgsql
security definer
set search_path = public
as $$
declare
  v_ids uuid[] := array(select distinct unnest(coalesce(p_order_ids, '{}')));
  v_ref text := nullif(btrim(coalesce(p_reference, '')), '');
  v_found integer;
  v_result public.settlements;
begin
  if cardinality(v_ids) = 0 then perform public.rule_error('notFound'); end if;
  if v_ref is not null and char_length(v_ref) > 80 then
    perform public.rule_error('invalidReason');
  end if;
  perform 1 from public.orders where id = any (v_ids) order by id for update;
  select count(*) into v_found from public.orders where id = any (v_ids);
  if v_found <> cardinality(v_ids) then perform public.rule_error('notFound'); end if;
  if exists (select 1 from public.orders where id = any (v_ids) and seller_id <> p_seller_id) then
    perform public.rule_error('notOwner');
  end if;
  if exists (select 1 from public.orders where id = any (v_ids) and settlement_status <> 'awaiting') then
    perform public.rule_error('wrongOrderStatus');
  end if;

  insert into public.settlements (seller_id, amount_millimes, order_count, reference)
  select p_seller_id, sum(cash_collected_millimes), count(*), v_ref
  from public.orders where id = any (v_ids)
  returning * into v_result;

  update public.orders
    set settlement_status = 'settled', settled_at = now(),
        settlement_id = v_result.id, updated_at = now()
    where id = any (v_ids);
  return v_result;
end;
$$;

revoke execute on function public.set_shipment(uuid, uuid, text, text, integer) from public, anon, authenticated;
revoke execute on function public.record_settlement(uuid, uuid[], text) from public, anon, authenticated;
grant execute on function public.set_shipment(uuid, uuid, text, text, integer) to service_role;
grant execute on function public.record_settlement(uuid, uuid[], text) to service_role;

-- The view gains the shipment columns; checkout applies the free-delivery rule.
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

  perform set_config('fripi.actor', p_buyer_id::text, true);
  update public.orders set
    status = 'awaiting_seller',
    recipient_name = v_address.recipient_name,
    phone = v_address.phone,
    second_phone = v_address.second_phone,
    governorate = v_address.governorate,
    delegation = v_address.delegation,
    street = v_address.street,
    instructions = v_address.instructions,
    delivery_fee_millimes = public.checkout_fee(
      v_order.seller_id, v_address.governorate, v_subtotal),
    checked_out_at = now(),
    confirmed_subtotal_millimes = v_subtotal,
    updated_at = now()
  where id = p_order_id;

  select * into v_result from public.order_summaries where id = p_order_id;
  return v_result;
end;
$$;

revoke execute on function public.checkout_order(uuid, uuid, uuid) from public, anon, authenticated;
grant execute on function public.checkout_order(uuid, uuid, uuid) to service_role;
