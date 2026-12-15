-- P1-02: seller shops (scope 2.2). One shop per seller; fees in millimes.
create table public.shops (
  seller_id uuid primary key references public.profiles (id) on delete cascade,
  name text not null check (char_length(btrim(name)) between 1 and 60),
  description text check (char_length(description) <= 1000),
  logo_path text,
  cover_path text,
  categories text[] not null default '{}',
  contact_phone text check (contact_phone ~ '^\+216[234579][0-9]{7}$'),
  governorate public.governorate,
  city text check (char_length(city) <= 60),
  default_delivery_fee_millimes integer not null default 7000
    check (default_delivery_fee_millimes between 0 and 100000),
  delivery_policy text check (char_length(delivery_policy) <= 2000),
  return_policy text check (char_length(return_policy) <= 2000),
  exchange_policy text check (char_length(exchange_policy) <= 2000),
  updated_at timestamptz not null default now()
);

create table public.shop_delivery_fees (
  seller_id uuid not null references public.shops (seller_id) on delete cascade,
  governorate public.governorate not null,
  fee_millimes integer not null check (fee_millimes between 0 and 100000),
  primary key (seller_id, governorate)
);

alter table public.shops enable row level security;
alter table public.shop_delivery_fees enable row level security;

create function public.is_seller(uid uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((select is_seller from public.profiles where id = uid), false)
$$;

create policy "shops readable" on public.shops
  for select to authenticated using (true);
create policy "own shop write" on public.shops
  for all to authenticated
  using (seller_id = auth.uid())
  with check (seller_id = auth.uid() and public.is_seller(auth.uid()));

create policy "fees readable" on public.shop_delivery_fees
  for select to authenticated using (true);
create policy "own fees write" on public.shop_delivery_fees
  for all to authenticated
  using (seller_id = auth.uid()) with check (seller_id = auth.uid());

-- Fee the shop charges for a governorate (falls back to the default).
create function public.delivery_fee_for(p_seller uuid, p_to public.governorate)
returns integer language sql stable as $$
  select coalesce(
    (select fee_millimes from public.shop_delivery_fees
      where seller_id = p_seller and governorate = p_to),
    (select default_delivery_fee_millimes from public.shops where seller_id = p_seller)
  )
$$;
