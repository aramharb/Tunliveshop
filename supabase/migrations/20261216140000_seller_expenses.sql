-- P2-07: the seller's own expenses for the financial dashboard (scope 2.17):
-- delivery costs the delivery company charged, packaging and the rest. The
-- seller's bookkeeping only; no money moves through FripiLive.
create type public.expense_category as enum ('delivery', 'packaging', 'other');

create table public.seller_expenses (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null references public.profiles (id) on delete cascade,
  category public.expense_category not null,
  amount_millimes integer not null check (amount_millimes between 1 and 100000000),
  spent_on date not null default current_date,
  note text check (char_length(note) <= 200),
  created_at timestamptz not null default now()
);
create index seller_expenses_seller on public.seller_expenses (seller_id, spent_on);
alter table public.seller_expenses enable row level security;
create policy seller_expenses_own on public.seller_expenses for all to authenticated
  using (seller_id = auth.uid())
  with check (seller_id = auth.uid() and public.is_seller(auth.uid()));
revoke all on public.seller_expenses from anon;
grant select, insert, update, delete on public.seller_expenses to authenticated;
