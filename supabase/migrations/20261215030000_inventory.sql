-- P1-03: product inventory (scope 2.3).
create type public.item_status as enum ('draft', 'active', 'inactive');
create type public.item_condition as enum ('brand_new', 'second_hand');

alter table public.items
  add column status public.item_status not null default 'active',
  add column live_only boolean not null default false,
  add column sold_count integer not null default 0 check (sold_count >= 0),
  add column updated_at timestamptz not null default now();

-- Free-text conditions become the enum ('jdid', 'new' ... -> brand_new).
alter table public.items
  alter column condition type public.item_condition using (
    case
      when condition is null then null
      when lower(condition) similar to '(jdid|jdida|new|neuf)%' then 'brand_new'
      else 'second_hand'
    end
  )::public.item_condition;

-- A draft needs only a title; anything else needs a price above 0. Existing
-- products without a price become drafts.
update public.items set status = 'draft' where price_millimes <= 0;
alter table public.items
  add constraint items_price_unless_draft
  check (status = 'draft' or price_millimes > 0);

create index items_seller_code_idx on public.items (seller_id, code);

-- Sellers can no longer change sold_count, stock is changed by the Buy Now
-- functions and by the seller's own edits.
revoke update (sold_count) on public.items from authenticated;

-- A product that someone bought or waits for cannot be deleted.
create function public.items_before_delete() returns trigger
language plpgsql as $$
begin
  if old.sold_count > 0 or exists (
    select 1 from public.purchases
    where item_id = old.id and status <> 'released'
  ) then
    perform public.rule_error('itemHasSales');
  end if;
  return old;
end $$;

create trigger items_before_delete
  before delete on public.items
  for each row execute function public.items_before_delete();

-- Only active products can be bought (drafts and hidden ones cannot).
create function public.purchases_item_active() returns trigger
language plpgsql as $$
begin
  if not exists (
    select 1 from public.items where id = new.item_id and status = 'active'
  ) then
    perform public.rule_error('notForSale');
  end if;
  return new;
end $$;

create trigger purchases_item_active
  before insert on public.purchases
  for each row execute function public.purchases_item_active();

-- Pinning also needs an active product (FE-31).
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
  if v_item.status <> 'active' or v_item.code is null
     or v_item.price_millimes <= 0 or v_item.stock <= 0 then
    perform public.rule_error('notPinnable');
  end if;
  update public.lives set pinned_item_id = p_item_id where id = p_live_id;
end;
$$;
revoke execute on function public.pin_item(uuid, uuid, uuid) from public, anon, authenticated;
grant execute on function public.pin_item(uuid, uuid, uuid) to service_role;
