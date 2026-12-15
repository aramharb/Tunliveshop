-- P1-10 Bundled orders (scope 3.8, 2.15, section 10).
-- Every reserved purchase of one buyer in one live, Buy Now and auction wins
-- alike, belongs to one order: one package, one delivery fee (P1-11).

create type public.order_status as enum (
  'open',            -- the live is on, the buyer can still add products
  'awaiting_seller', -- checkout sent (P1-11)
  'confirmed',
  'expired',
  'cancelled'
);

-- Shown as FRP-10001, FRP-10002…
create sequence public.order_number_seq start 10001;

create table public.orders (
  id uuid primary key default gen_random_uuid(),
  number bigint not null unique default nextval('public.order_number_seq'),
  live_id uuid not null references public.lives (id) on delete cascade,
  seller_id uuid not null references public.profiles (id) on delete cascade,
  buyer_id uuid not null references public.profiles (id) on delete cascade,
  status public.order_status not null default 'open',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (live_id, buyer_id)
);
create index orders_seller_idx on public.orders (seller_id, created_at desc);
create index orders_buyer_idx on public.orders (buyer_id, created_at desc);

alter table public.orders enable row level security;

-- Read only: the trigger below writes orders.
create policy "orders buyer or seller read" on public.orders
  for select to authenticated using (buyer_id = auth.uid() or seller_id = auth.uid());

alter table public.purchases
  add column order_id uuid references public.orders (id) on delete set null;
create index purchases_order_idx on public.purchases (order_id);

-- A purchase that becomes reserved (Buy Now with stock, an auction win, or a
-- backup promoted by pass_to_next) joins its buyer's order in that live,
-- which is created on the first one. Any other status leaves the order.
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
      on conflict (live_id, buyer_id) do update set updated_at = now()
      returning id into new.order_id;
  else
    new.order_id := null;
  end if;
  return new;
end;
$$;

create trigger purchases_attach_order
  before insert or update of status on public.purchases
  for each row execute function public.attach_purchase_to_order();

-- Existing reservations, if any, get their order.
update public.purchases set status = status where status = 'reserved';

-- An order with its running total. Lines are its purchases (order_id).
create view public.order_summaries
with (security_invoker = true) as
select
  o.*,
  coalesce(sum(p.price_millimes), 0)::integer as subtotal_millimes,
  count(p.id)::integer as item_count
from public.orders o
left join public.purchases p on p.order_id = o.id
group by o.id;

grant select on public.order_summaries to authenticated;
