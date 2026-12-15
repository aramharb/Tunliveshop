-- P2-01 Order lifecycle, part 2 (scope 11, 2.16, 12).
-- confirmed -> preparing -> ready -> shipped -> out_for_delivery -> delivered
-- -> completed (the buyer confirms receipt, or 7 days after delivery).
-- Side roads: delivery_failed (a new attempt or back to the seller), refused,
-- returning, returned. The order status, the cash collection and the seller's
-- settlement are kept apart (scope 11): a delivered package does not mean the
-- delivery company already handed the cash to the seller.

create type public.cash_status as enum (
  'none',          -- nothing to collect yet (order not confirmed)
  'expected',      -- the courier or the seller collects it on delivery
  'collected',
  'not_collected'  -- cancelled, refused or returned
);
create type public.settlement_status as enum (
  'none',      -- no cash collected
  'awaiting',  -- the delivery company holds the cash
  'settled'    -- the seller has it
);
create type public.cash_collector as enum ('seller', 'courier');

alter table public.orders
  add column cash_status public.cash_status not null default 'none',
  add column cash_collected_millimes integer check (cash_collected_millimes >= 0),
  add column cash_collected_by public.cash_collector,
  add column settlement_status public.settlement_status not null default 'none',
  add column settled_at timestamptz,
  -- The seller's note on the latest step (why a delivery failed or was refused).
  add column status_note text check (char_length(btrim(status_note)) between 3 and 300),
  add column delivered_at timestamptz,
  add column completed_at timestamptz;

update public.orders set cash_status = 'expected' where status = 'confirmed';

alter table public.orders
  add constraint orders_cash_collected check (
    cash_status <> 'collected'
    or (cash_collected_millimes is not null and cash_collected_by is not null)
  ),
  add constraint orders_delivered_has_cash check (
    status not in ('delivered', 'completed')
    or (cash_status = 'collected' and delivered_at is not null)
  ),
  add constraint orders_settlement_needs_cash check (
    settlement_status = 'none' or cash_status = 'collected'
  ),
  add constraint orders_settled_at check (
    (settlement_status = 'settled') = (settled_at is not null)
  );

-- Who did what, when: the buyer's tracking (P2-05) and the seller's history.
create table public.order_events (
  id bigint generated always as identity primary key,
  order_id uuid not null references public.orders (id) on delete cascade,
  status public.order_status not null,
  note text,
  actor_id uuid,
  created_at timestamptz not null default now()
);
create index order_events_order on public.order_events (order_id, id);
alter table public.order_events enable row level security;
create policy order_events_read on public.order_events for select to authenticated
  using (exists (
    select 1 from public.orders o
    where o.id = order_id and auth.uid() in (o.buyer_id, o.seller_id)
  ));
revoke all on public.order_events from anon, authenticated;
grant select on public.order_events to authenticated;

-- Cash follows the status, whoever changes it.
create or replace function public.order_cash_rules()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if new.status = 'confirmed' and new.cash_status = 'none' then
    new.cash_status := 'expected';
  elsif new.status in ('open', 'awaiting_seller') and new.cash_status = 'expected' then
    new.cash_status := 'none';
  elsif new.status in ('cancelled', 'expired', 'refused', 'returning', 'returned')
        and new.cash_status = 'expected' then
    new.cash_status := 'not_collected';
  end if;
  return new;
end;
$$;
revoke execute on function public.order_cash_rules() from public, anon, authenticated;
create trigger order_cash_rules
  before update of status on public.orders
  for each row execute function public.order_cash_rules();

-- Every status, the first one included, lands in the history. The acting
-- user is set by the functions below (fripi.actor), null for the system.
create or replace function public.log_order_status()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if tg_op = 'INSERT' or new.status is distinct from old.status then
    insert into public.order_events (order_id, status, note, actor_id)
    values (
      new.id,
      new.status,
      case
        when new.status = 'cancelled' then new.cancel_reason
        when new.status in ('delivery_failed', 'refused') then new.status_note
      end,
      nullif(current_setting('fripi.actor', true), '')::uuid
    );
  end if;
  return null;
end;
$$;
revoke execute on function public.log_order_status() from public, anon, authenticated;
create trigger log_order_status
  after insert or update of status on public.orders
  for each row execute function public.log_order_status();

-- The steps a seller can take from each status. Mirrored in the app
-- (orderNextSteps in lib/features/orders/domain/order.dart).
create or replace function public.order_next_steps(p_status public.order_status)
returns public.order_status[]
language sql
immutable
as $$
  select (case p_status
    when 'confirmed' then '{preparing}'
    when 'preparing' then '{ready}'
    when 'ready' then '{shipped}'
    when 'shipped' then '{out_for_delivery,delivered,delivery_failed,refused}'
    when 'out_for_delivery' then '{delivered,delivery_failed,refused}'
    when 'delivery_failed' then '{out_for_delivery,returning}'
    when 'refused' then '{returning}'
    when 'returning' then '{returned}'
    else '{}'
  end)::public.order_status[]
$$;

-- The seller moves an order one step on.
--   delivered: p_cash_millimes and p_collected_by are required; cash the
--     seller collected is settled at once, the courier's awaits settlement.
--   delivery_failed, refused: p_note (3 to 300 characters) is required.
--   returned: p_restock puts the products back in stock.
create or replace function public.advance_order(
  p_order_id uuid,
  p_seller_id uuid,
  p_to public.order_status,
  p_note text default null,
  p_cash_millimes integer default null,
  p_collected_by public.cash_collector default null,
  p_restock boolean default false
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_order public.orders;
  v_note text := nullif(btrim(coalesce(p_note, '')), '');
begin
  select * into v_order from public.orders where id = p_order_id for update;
  if not found then perform public.rule_error('notFound'); end if;
  if v_order.seller_id <> p_seller_id then perform public.rule_error('notOwner'); end if;
  if not p_to = any (public.order_next_steps(v_order.status)) then
    perform public.rule_error('wrongOrderStatus');
  end if;
  if p_to in ('delivery_failed', 'refused') and v_note is null then
    perform public.rule_error('invalidReason');
  end if;
  if v_note is not null and char_length(v_note) not between 3 and 300 then
    perform public.rule_error('invalidReason');
  end if;
  if p_to = 'delivered' and (
    p_cash_millimes is null or p_cash_millimes < 0 or p_collected_by is null
  ) then
    perform public.rule_error('invalidCash');
  end if;

  perform set_config('fripi.actor', p_seller_id::text, true);
  update public.orders set
    status = p_to,
    status_note = case when p_to in ('delivery_failed', 'refused') then v_note end,
    cash_status = case when p_to = 'delivered' then 'collected' else cash_status end,
    cash_collected_millimes = case when p_to = 'delivered' then p_cash_millimes
      else cash_collected_millimes end,
    cash_collected_by = case when p_to = 'delivered' then p_collected_by
      else cash_collected_by end,
    settlement_status = case
      when p_to = 'delivered' and p_collected_by = 'seller' then 'settled'
      when p_to = 'delivered' then 'awaiting'
      else settlement_status end,
    settled_at = case
      when p_to = 'delivered' and p_collected_by = 'seller' then now()
      else settled_at end,
    delivered_at = case when p_to = 'delivered' then now() else delivered_at end,
    closed_at = case when p_to = 'returned' then now() else closed_at end,
    updated_at = now()
  where id = p_order_id;

  if p_to = 'returned' and p_restock then
    update public.items i set stock = i.stock + l.n
    from (
      select item_id, count(*)::integer as n from public.purchases
      where order_id = p_order_id and status = 'reserved'
      group by item_id
    ) l
    where i.id = l.item_id;
  end if;
end;
$$;

-- The buyer confirms the package arrived (scope 3.10).
create or replace function public.confirm_receipt(p_order_id uuid, p_buyer_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_order public.orders;
begin
  select * into v_order from public.orders where id = p_order_id for update;
  if not found or v_order.buyer_id <> p_buyer_id then
    perform public.rule_error('notFound');
  end if;
  if v_order.status <> 'delivered' then perform public.rule_error('wrongOrderStatus'); end if;
  perform set_config('fripi.actor', p_buyer_id::text, true);
  update public.orders
    set status = 'completed', completed_at = now(), closed_at = now(), updated_at = now()
    where id = p_order_id;
end;
$$;

-- The seller received the cash the delivery company held (scope 2.16).
-- P2-03 adds settlements of many orders at once.
create or replace function public.settle_order(p_order_id uuid, p_seller_id uuid)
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
  if v_order.settlement_status <> 'awaiting' then
    perform public.rule_error('wrongOrderStatus');
  end if;
  update public.orders
    set settlement_status = 'settled', settled_at = now(), updated_at = now()
    where id = p_order_id;
end;
$$;

-- Delivered orders the buyer did not confirm complete after 7 days.
create or replace function public.complete_delivered_orders()
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_count integer;
begin
  update public.orders
    set status = 'completed', completed_at = now(), closed_at = now(), updated_at = now()
    where status = 'delivered' and delivered_at <= now() - interval '7 days';
  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

-- The one job to schedule (see supabase/README.md).
create or replace function public.order_housekeeping()
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  perform public.expire_orders();
  perform public.complete_delivered_orders();
end;
$$;

-- The seller can still cancel before the package leaves.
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
  if v_order.status not in ('open', 'awaiting_seller', 'confirmed', 'preparing', 'ready') then
    perform public.rule_error('wrongOrderStatus');
  end if;
  if char_length(v_reason) not between 3 and 300 then
    perform public.rule_error('invalidReason');
  end if;
  perform set_config('fripi.actor', p_seller_id::text, true);
  perform public.close_order(p_order_id, 'cancelled', v_reason);
end;
$$;

-- A product in an order that is being prepared or is on its way can no
-- longer be passed to another buyer.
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

-- The view gains the new columns.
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

-- Only Edge Functions (service role) call these; they take the user id from
-- the verified token.
revoke execute on function public.checkout_order(uuid, uuid, uuid) from public, anon, authenticated;
revoke execute on function public.advance_order(uuid, uuid, public.order_status, text, integer, public.cash_collector, boolean) from public, anon, authenticated;
revoke execute on function public.confirm_receipt(uuid, uuid) from public, anon, authenticated;
revoke execute on function public.settle_order(uuid, uuid) from public, anon, authenticated;
revoke execute on function public.complete_delivered_orders() from public, anon, authenticated;
revoke execute on function public.order_housekeeping() from public, anon, authenticated;
revoke execute on function public.cancel_order(uuid, uuid, text) from public, anon, authenticated;
revoke execute on function public.pass_to_next(uuid, uuid) from public, anon, authenticated;
grant execute on function public.checkout_order(uuid, uuid, uuid) to service_role;
grant execute on function public.advance_order(uuid, uuid, public.order_status, text, integer, public.cash_collector, boolean) to service_role;
grant execute on function public.confirm_receipt(uuid, uuid) to service_role;
grant execute on function public.settle_order(uuid, uuid) to service_role;
grant execute on function public.order_housekeeping() to service_role;
grant execute on function public.cancel_order(uuid, uuid, text) to service_role;
grant execute on function public.pass_to_next(uuid, uuid) to service_role;

-- The seller's confirmation lands in the history with the seller's id.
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
  perform set_config('fripi.actor', p_seller_id::text, true);
  update public.orders
    set status = 'confirmed', seller_confirmed_at = now(), updated_at = now()
    where id = p_order_id;
end;
$$;
revoke execute on function public.confirm_order(uuid, uuid) from public, anon, authenticated;
grant execute on function public.confirm_order(uuid, uuid) to service_role;

do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    alter publication supabase_realtime add table public.order_events;
  end if;
end $$;
