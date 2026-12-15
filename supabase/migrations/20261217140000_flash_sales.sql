-- P3-06: flash sales in a live (scope 2.10). The product's own price never
-- changes: buy_now takes the sale price while the sale runs, so the regular
-- price comes back by itself at the deadline, when the sale pieces are gone,
-- or when the seller stops the sale. Edge Function `flash-sale` calls these.

create type public.flash_discount as enum ('percent', 'amount');

create table public.flash_sales (
  id uuid primary key,
  live_id uuid not null references public.lives (id) on delete cascade,
  item_id uuid not null references public.items (id) on delete cascade,
  seller_id uuid not null references public.profiles (id) on delete cascade,
  discount_kind public.flash_discount not null,
  discount_value integer not null check (discount_value > 0),
  regular_price_millimes integer not null check (regular_price_millimes > 0),
  sale_price_millimes integer not null
    check (sale_price_millimes > 0 and sale_price_millimes < regular_price_millimes),
  quantity integer not null check (quantity > 0),
  claimed integer not null default 0 check (claimed >= 0 and claimed <= quantity),
  started_at timestamptz not null default now(),
  ends_at timestamptz not null,
  ended_at timestamptz,
  check (ends_at > started_at)
);
create index flash_sales_live_idx on public.flash_sales (live_id, started_at desc);

alter table public.flash_sales enable row level security;
create policy "flash sales readable" on public.flash_sales
  for select to authenticated using (true);
-- No write policies: writes only through the functions below.

-- The sale price a buyer pays during the sale; the same rule as
-- flashSalePrice in lib/features/flash_sales/domain/flash_sale.dart.
alter table public.purchases
  add column flash_sale_id uuid references public.flash_sales (id);

create or replace function public.flash_sale_price(
  p_price integer,
  p_kind public.flash_discount,
  p_value integer
)
returns integer
language sql
immutable
as $$
  select case
    when p_price is null or p_price <= 0 or p_value is null or p_value <= 0 then null
    when p_kind = 'percent' then
      case when p_value <= 90
        then round(p_price::numeric * (100 - p_value) / 100)::integer end
    else
      case when p_value < p_price then p_price - p_value end
  end;
$$;

-- The sale running now for a product in a live, if any.
create or replace function public.running_flash_sale(p_live_id uuid, p_item_id uuid)
returns public.flash_sales
language sql
stable
set search_path = public
as $$
  select * from public.flash_sales
  where live_id = p_live_id
    and (p_item_id is null or item_id = p_item_id)
    and ended_at is null and ends_at > now() and claimed < quantity
  order by started_at desc
  limit 1;
$$;

-- The seller starts a sale on a fixed-price product of the live and pins it.
-- One sale at a time per live; 1 to 60 minutes; sale pieces up to the stock.
create or replace function public.start_flash_sale(
  p_id uuid,
  p_seller_id uuid,
  p_live_id uuid,
  p_item_id uuid,
  p_kind text,
  p_value integer,
  p_quantity integer,
  p_minutes integer
)
returns public.flash_sales
language plpgsql
security definer
set search_path = public
as $$
declare
  v_live public.lives;
  v_item public.items;
  v_kind public.flash_discount;
  v_price integer;
  v_result public.flash_sales;
begin
  select * into v_result from public.flash_sales where id = p_id;
  if found then
    if v_result.seller_id <> p_seller_id then perform public.rule_error('notOwner'); end if;
    return v_result;
  end if;

  select * into v_live from public.lives where id = p_live_id for update;
  if not found then perform public.rule_error('notFound'); end if;
  if v_live.seller_id <> p_seller_id then perform public.rule_error('notOwner'); end if;
  if v_live.status <> 'live' then perform public.rule_error('liveNotOn'); end if;

  select * into v_item from public.items where id = p_item_id for update;
  if not found or v_item.seller_id <> p_seller_id then perform public.rule_error('notFound'); end if;
  if v_item.selling_method <> 'fixed_price' or v_item.status::text <> 'active' then
    perform public.rule_error('notForSale');
  end if;
  if (public.running_flash_sale(p_live_id, null)).id is not null then
    perform public.rule_error('flashSaleRunning');
  end if;

  if p_kind not in ('percent', 'amount') then perform public.rule_error('invalidFlashSale'); end if;
  v_kind := p_kind::public.flash_discount;
  v_price := public.flash_sale_price(v_item.price_millimes, v_kind, p_value);
  if v_price is null or p_quantity is null or p_quantity < 1 or p_quantity > v_item.stock
     or p_minutes is null or p_minutes < 1 or p_minutes > 60 then
    perform public.rule_error('invalidFlashSale');
  end if;

  perform public.pin_item(p_live_id, p_item_id, p_seller_id);

  insert into public.flash_sales
    (id, live_id, item_id, seller_id, discount_kind, discount_value,
     regular_price_millimes, sale_price_millimes, quantity, ends_at)
  values
    (p_id, p_live_id, p_item_id, p_seller_id, v_kind, p_value,
     v_item.price_millimes, v_price, p_quantity, now() + make_interval(mins => p_minutes))
  returning * into v_result;
  return v_result;
end;
$$;

-- The seller stops a sale early. Stopping twice is harmless.
create or replace function public.end_flash_sale(p_id uuid, p_seller_id uuid)
returns public.flash_sales
language plpgsql
security definer
set search_path = public
as $$
declare
  v_sale public.flash_sales;
begin
  select * into v_sale from public.flash_sales where id = p_id for update;
  if not found then perform public.rule_error('notFound'); end if;
  if v_sale.seller_id <> p_seller_id then perform public.rule_error('notOwner'); end if;
  if v_sale.ended_at is null then
    update public.flash_sales set ended_at = least(now(), ends_at)
    where id = p_id returning * into v_sale;
  end if;
  return v_sale;
end;
$$;

-- Buy Now, as in 20261215000000_buy_now.sql, with the sale price while a
-- sale runs on the product. Each press at the sale price takes one sale
-- piece; the last one ends the sale.
create or replace function public.buy_now(
  p_id uuid,
  p_live_id uuid,
  p_item_id uuid,
  p_buyer_id uuid
)
returns public.purchases
language plpgsql
security definer
set search_path = public
as $$
declare
  v_live public.lives;
  v_item public.items;
  v_existing public.purchases;
  v_position integer;
  v_backups integer;
  v_status public.purchase_status;
  v_sale public.flash_sales;
  v_price integer;
  v_result public.purchases;
begin
  select * into v_existing from public.purchases where id = p_id;
  if found then return v_existing; end if;

  select * into v_live from public.lives where id = p_live_id;
  if not found then perform public.rule_error('notFound'); end if;
  if v_live.status <> 'live' then perform public.rule_error('liveNotOn'); end if;

  select * into v_item from public.items where id = p_item_id for update;
  if not found or v_item.seller_id <> v_live.seller_id then
    perform public.rule_error('notFound');
  end if;
  if v_item.selling_method <> 'fixed_price' or p_buyer_id = v_live.seller_id then
    perform public.rule_error('notForSale');
  end if;

  select * into v_existing from public.purchases
  where live_id = p_live_id and item_id = p_item_id
    and buyer_id = p_buyer_id and status <> 'released';
  if found then return v_existing; end if;

  select coalesce(max(position), 0) + 1 into v_position
  from public.purchases where live_id = p_live_id and item_id = p_item_id;

  if v_item.stock > 0 then
    v_status := 'reserved';
    update public.items set stock = stock - 1 where id = p_item_id;
  else
    select count(*) into v_backups from public.purchases
    where live_id = p_live_id and item_id = p_item_id and status = 'backup';
    -- Up to 2 backups: the seller sees 3 buyers per unit (scope 18.1).
    if v_backups >= 2 then perform public.rule_error('soldOut'); end if;
    v_status := 'backup';
  end if;

  v_price := v_item.price_millimes;
  select * into v_sale from public.flash_sales
  where id = (public.running_flash_sale(p_live_id, p_item_id)).id
  for update;
  if found then
    v_price := v_sale.sale_price_millimes;
    update public.flash_sales
    set claimed = claimed + 1,
        ended_at = case when claimed + 1 >= quantity then now() end
    where id = v_sale.id;
  end if;

  insert into public.purchases
    (id, live_id, item_id, buyer_id, seller_id, price_millimes, position, status,
     flash_sale_id)
  values
    (p_id, p_live_id, p_item_id, p_buyer_id, v_live.seller_id,
     v_price, v_position, v_status, v_sale.id)
  returning * into v_result;
  return v_result;
end;
$$;

revoke execute on function public.start_flash_sale(uuid, uuid, uuid, uuid, text, integer, integer, integer)
  from public, anon, authenticated;
revoke execute on function public.end_flash_sale(uuid, uuid) from public, anon, authenticated;
revoke execute on function public.running_flash_sale(uuid, uuid) from public, anon;
grant execute on function public.start_flash_sale(uuid, uuid, uuid, uuid, text, integer, integer, integer)
  to service_role;
grant execute on function public.end_flash_sale(uuid, uuid) to service_role;
