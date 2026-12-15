-- P2-02 Seller order dashboard (scope 2.15): internal preparation notes and
-- partial cancellations. Search, filters, packing lists and CSV export work
-- on the seller's order list in the app.

-- The seller's own note on an order. Kept out of `orders`, which the buyer
-- can read.
create table public.order_notes (
  order_id uuid primary key references public.orders (id) on delete cascade,
  seller_id uuid not null references public.profiles (id),
  note text not null check (char_length(btrim(note)) between 1 and 500),
  updated_at timestamptz not null default now()
);
alter table public.order_notes enable row level security;
create policy order_notes_seller on public.order_notes for all to authenticated
  using (seller_id = auth.uid())
  with check (
    seller_id = auth.uid()
    and exists (select 1 from public.orders o where o.id = order_id and o.seller_id = auth.uid())
  );
revoke all on public.order_notes from anon;
grant select, insert, update, delete on public.order_notes to authenticated;

-- Why a product was taken out of an order.
alter table public.purchases
  add column cancel_reason text check (char_length(btrim(cancel_reason)) between 3 and 300);

-- The seller takes one product out of an order before preparing it. The
-- product goes to the next buyer in line or back to stock; a sent order goes
-- back to the buyer to confirm the new amount (P1-11). The last product
-- cannot be taken out: cancel the order instead.
create or replace function public.cancel_order_line(
  p_order_id uuid,
  p_purchase_id uuid,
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
  v_code integer;
  v_reason text := btrim(coalesce(p_reason, ''));
begin
  select * into v_order from public.orders where id = p_order_id for update;
  if not found then perform public.rule_error('notFound'); end if;
  if v_order.seller_id <> p_seller_id then perform public.rule_error('notOwner'); end if;
  if v_order.status not in ('open', 'awaiting_seller', 'confirmed') then
    perform public.rule_error('wrongOrderStatus');
  end if;
  select i.code into v_code
    from public.purchases p join public.items i on i.id = p.item_id
    where p.id = p_purchase_id and p.order_id = p_order_id and p.status = 'reserved';
  if not found then perform public.rule_error('notFound'); end if;
  if char_length(v_reason) not between 3 and 300 then
    perform public.rule_error('invalidReason');
  end if;
  if (select count(*) from public.purchases
      where order_id = p_order_id and status = 'reserved') < 2 then
    perform public.rule_error('lastLine');
  end if;

  update public.purchases set cancel_reason = v_reason where id = p_purchase_id;
  perform public.pass_to_next(p_purchase_id, p_seller_id);
  insert into public.order_events (order_id, status, note, actor_id)
  select id, status, format('#%s: %s', v_code, v_reason), p_seller_id
  from public.orders where id = p_order_id;
end;
$$;
revoke execute on function public.cancel_order_line(uuid, uuid, uuid, text) from public, anon, authenticated;
grant execute on function public.cancel_order_line(uuid, uuid, uuid, text) to service_role;
