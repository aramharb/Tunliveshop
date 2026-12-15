-- P2-05: order tracking. When each person last looked at an order, so the
-- app can mark status changes they have not seen yet (in-app delivery
-- notifications; phone push comes with P2-10).
create table public.order_reads (
  order_id uuid not null references public.orders (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  seen_at timestamptz not null default now(),
  primary key (order_id, user_id)
);
alter table public.order_reads enable row level security;
-- Buyer and seller keep their own mark, on their own orders only.
create policy order_reads_own on public.order_reads for all to authenticated
  using (user_id = auth.uid())
  with check (
    user_id = auth.uid()
    and exists (
      select 1 from public.orders o
      where o.id = order_id and (o.buyer_id = auth.uid() or o.seller_id = auth.uid())
    )
  );
revoke all on public.order_reads from anon;
grant select, insert, update on public.order_reads to authenticated;
