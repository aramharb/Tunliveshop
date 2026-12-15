-- F-00: align the schema with the validated scope (docs/scope.md, 18.1-18.2).
-- * Products get an automatic code per seller and a selling method.
-- * The 5-point item check is dropped; pinning needs a code, a price and a
--   quantity (FE-31).
-- * Buyer requests become Buy Now with atomic reservation, and up to 2 backups
--   per sold-out product, in pressing order (FE-32).
-- Orders come back with bundling and COD checkout (P1-10, P1-11).

-- ---------------------------------------------------------------------------
-- Products: code and selling method
-- ---------------------------------------------------------------------------
create type public.selling_method as enum ('fixed_price', 'auction');

alter table public.items
  add column code integer check (code > 0),
  add column selling_method public.selling_method not null default 'fixed_price';

-- Codes are given in order per seller (#001, #002...) and never reused.
create table public.seller_code_counters (
  seller_id uuid primary key references public.profiles (id) on delete cascade,
  last_code integer not null default 0
);
alter table public.seller_code_counters enable row level security;

create or replace function public.assign_item_code()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.seller_code_counters as c (seller_id, last_code)
  values (new.seller_id, 1)
  on conflict (seller_id) do update set last_code = c.last_code + 1
  returning last_code into new.code;
  return new;
end;
$$;

create trigger items_assign_code
  before insert on public.items
  for each row execute function public.assign_item_code();

-- A seller cannot change a code by hand.
create or replace function public.keep_item_code()
returns trigger
language plpgsql
as $$
begin
  new.code := old.code;
  return new;
end;
$$;

create trigger items_keep_code
  before update on public.items
  for each row execute function public.keep_item_code();

alter table public.items alter column code set not null;
alter table public.items add constraint items_seller_code_key unique (seller_id, code);

-- ---------------------------------------------------------------------------
-- Live products: no item check any more
-- ---------------------------------------------------------------------------
alter table public.live_items
  drop column photo_ok,
  drop column price_ok,
  drop column size_ok,
  drop column condition_ok,
  drop column stock_ok,
  drop column checked_at;

alter table public.lives add column pinned_item_id uuid references public.items (id);

-- ---------------------------------------------------------------------------
-- Buy Now
-- ---------------------------------------------------------------------------
drop table public.orders;
drop type public.order_status;
drop table public.live_requests;
drop type public.request_status;

create type public.purchase_status as enum ('reserved', 'backup', 'released');

-- id is the client UUID, so a retried press is stored once (FE-15).
create table public.purchases (
  id uuid primary key,
  live_id uuid not null references public.lives (id) on delete cascade,
  item_id uuid not null references public.items (id) on delete cascade,
  buyer_id uuid not null references public.profiles (id) on delete cascade,
  seller_id uuid not null references public.profiles (id) on delete cascade,
  price_millimes integer not null check (price_millimes >= 0),
  position integer not null check (position > 0),
  status public.purchase_status not null,
  created_at timestamptz not null default now(),
  released_at timestamptz,
  unique (live_id, item_id, position)
);

-- One place in line per buyer and product in a live.
create unique index purchases_one_per_buyer
  on public.purchases (live_id, item_id, buyer_id)
  where status <> 'released';
create index purchases_live_idx on public.purchases (live_id, created_at);
create index purchases_seller_open_idx on public.purchases (seller_id) where status <> 'released';
create index purchases_buyer_idx on public.purchases (buyer_id);

alter table public.purchases enable row level security;

-- Writes only through the functions below (called by Edge Functions).
create policy "purchases buyer or seller read" on public.purchases
  for select to authenticated using (buyer_id = auth.uid() or seller_id = auth.uid());

-- Raises a stable rule code the Edge Function maps to RuleCode in the app.
create or replace function public.rule_error(code text)
returns void
language plpgsql
as $$
begin
  raise exception using errcode = 'P0001', message = code;
end;
$$;

-- Buy Now, atomic (scope 4.3). The product row is locked, so two buyers can
-- never hold the last unit. Returns the buyer's place in line.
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

  insert into public.purchases
    (id, live_id, item_id, buyer_id, seller_id, price_millimes, position, status)
  values
    (p_id, p_live_id, p_item_id, p_buyer_id, v_live.seller_id,
     v_item.price_millimes, v_position, v_status)
  returning * into v_result;
  return v_result;
end;
$$;

-- The seller passes over a buyer who did not confirm. A reserved unit goes to
-- the next backup in line, or back to the stock.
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

-- Pin rule (FE-31): a code, a price and a quantity.
create or replace function public.pin_item(p_live_id uuid, p_item_id uuid, p_seller_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_live public.lives;
  v_item public.items;
begin
  select * into v_live from public.lives where id = p_live_id;
  if not found then perform public.rule_error('notFound'); end if;
  if v_live.seller_id <> p_seller_id then perform public.rule_error('notOwner'); end if;
  if v_live.status <> 'live' then perform public.rule_error('liveNotOn'); end if;
  select * into v_item from public.items where id = p_item_id;
  if not found or v_item.seller_id <> p_seller_id then perform public.rule_error('notFound'); end if;
  if v_item.code is null or v_item.price_millimes <= 0 or v_item.stock <= 0 then
    perform public.rule_error('notPinnable');
  end if;
  update public.lives set pinned_item_id = p_item_id where id = p_live_id;
end;
$$;

-- Only Edge Functions (service role) call these.
revoke execute on function public.buy_now(uuid, uuid, uuid, uuid) from public, anon, authenticated;
revoke execute on function public.pass_to_next(uuid, uuid) from public, anon, authenticated;
revoke execute on function public.pin_item(uuid, uuid, uuid) from public, anon, authenticated;
revoke execute on function public.rule_error(text) from public, anon, authenticated;
grant execute on function public.buy_now(uuid, uuid, uuid, uuid) to service_role;
grant execute on function public.pass_to_next(uuid, uuid) to service_role;
grant execute on function public.pin_item(uuid, uuid, uuid) to service_role;
