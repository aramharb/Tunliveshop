-- P3-07 (part 1): seller discount codes (scope 2.10, 3.9). The buyer types a
-- code at checkout; every condition is checked here. The order keeps the
-- coupon's settings, so the discount follows the subtotal if products change
-- and a coupon switched off later does not touch orders already sent.

create table public.coupons (
  id uuid primary key,
  seller_id uuid not null references public.profiles (id) on delete cascade,
  code text not null check (code ~ '^[A-Z0-9]{3,20}$'),
  kind public.flash_discount not null,
  value integer not null check (value > 0),
  min_subtotal_millimes integer not null default 0 check (min_subtotal_millimes >= 0),
  max_uses integer check (max_uses is null or max_uses > 0),
  once_per_buyer boolean not null default true,
  followers_only boolean not null default false,
  expires_at timestamptz not null,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  check (kind <> 'percent' or value <= 90),
  check (expires_at > created_at),
  unique (seller_id, code)
);

alter table public.coupons enable row level security;
-- Sellers list their own codes; buyers only type one at checkout.
create policy "coupons own read" on public.coupons
  for select to authenticated using (seller_id = auth.uid());

alter table public.orders
  add column coupon_id uuid references public.coupons (id),
  add column coupon_code text,
  add column coupon_kind public.flash_discount,
  add column coupon_value integer;

-- Same rule as couponDiscount in lib/features/coupons/domain/coupon.dart.
create or replace function public.coupon_discount(
  p_kind public.flash_discount,
  p_value integer,
  p_subtotal integer
)
returns integer
language sql
immutable
as $$
  select case
    when p_kind is null or p_value is null or p_subtotal is null or p_subtotal <= 0 then 0
    when p_kind = 'percent' then
      least(p_subtotal, round(p_subtotal::numeric * p_value / 100)::integer)
    else least(p_value, p_subtotal)
  end;
$$;

-- Orders sent with the coupon and not cancelled or expired; [p_buyer] counts
-- one buyer's; [p_except] leaves out the order being checked out again.
create or replace function public.coupon_uses(
  p_coupon_id uuid,
  p_buyer_id uuid default null,
  p_except uuid default null
)
returns integer
language sql
stable
set search_path = public
as $$
  select count(*)::integer from public.orders
  where coupon_id = p_coupon_id
    and (p_buyer_id is null or buyer_id = p_buyer_id)
    and (p_except is null or id <> p_except)
    and status not in ('open', 'expired', 'cancelled');
$$;

-- The seller creates a code: 3 to 20 letters or digits, a percentage (1 to
-- 90) or an amount, valid for 1 to 90 days. 50 active codes at most.
create or replace function public.create_coupon(
  p_id uuid,
  p_seller_id uuid,
  p_code text,
  p_kind text,
  p_value integer,
  p_min_subtotal integer,
  p_max_uses integer,
  p_once_per_buyer boolean,
  p_followers_only boolean,
  p_days integer
)
returns public.coupons
language plpgsql
security definer
set search_path = public
as $$
declare
  v_code text := upper(btrim(coalesce(p_code, '')));
  v_result public.coupons;
begin
  select * into v_result from public.coupons where id = p_id;
  if found then
    if v_result.seller_id <> p_seller_id then perform public.rule_error('notOwner'); end if;
    return v_result;
  end if;
  if not exists (select 1 from public.shops where seller_id = p_seller_id) then
    perform public.rule_error('notOwner');
  end if;
  if v_code !~ '^[A-Z0-9]{3,20}$' or p_kind is null or p_kind not in ('percent', 'amount')
     or p_value is null or p_value <= 0 or (p_kind = 'percent' and p_value > 90)
     or coalesce(p_min_subtotal, 0) < 0 or (p_max_uses is not null and p_max_uses < 1)
     or p_days is null or p_days < 1 or p_days > 90 then
    perform public.rule_error('invalidCoupon');
  end if;
  if exists (select 1 from public.coupons where seller_id = p_seller_id and code = v_code) then
    perform public.rule_error('couponCodeTaken');
  end if;
  if (select count(*) from public.coupons
      where seller_id = p_seller_id and active and expires_at > now()) >= 50 then
    perform public.rule_error('limitReached');
  end if;
  insert into public.coupons
    (id, seller_id, code, kind, value, min_subtotal_millimes, max_uses,
     once_per_buyer, followers_only, expires_at)
  values
    (p_id, p_seller_id, v_code, p_kind::public.flash_discount, p_value,
     coalesce(p_min_subtotal, 0), p_max_uses, coalesce(p_once_per_buyer, true),
     coalesce(p_followers_only, false), now() + make_interval(days => p_days))
  returning * into v_result;
  return v_result;
end;
$$;

create or replace function public.set_coupon_active(
  p_id uuid,
  p_seller_id uuid,
  p_active boolean
)
returns public.coupons
language plpgsql
security definer
set search_path = public
as $$
declare
  v_result public.coupons;
begin
  update public.coupons set active = coalesce(p_active, false)
  where id = p_id and seller_id = p_seller_id
  returning * into v_result;
  if not found then perform public.rule_error('notFound'); end if;
  return v_result;
end;
$$;

-- Whether [p_code] applies to the buyer's order now. Unknown, switched off
-- and expired codes all answer couponNotValid, so codes cannot be guessed
-- apart.
create or replace function public.check_coupon(p_buyer_id uuid, p_order_id uuid, p_code text)
returns public.coupons
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_order public.orders;
  v_coupon public.coupons;
begin
  select * into v_order from public.orders where id = p_order_id;
  if not found or v_order.buyer_id <> p_buyer_id then perform public.rule_error('notFound'); end if;
  select * into v_coupon from public.coupons
  where seller_id = v_order.seller_id and code = upper(btrim(coalesce(p_code, '')));
  if not found or not v_coupon.active or v_coupon.expires_at <= now() then
    perform public.rule_error('couponNotValid');
  end if;
  if public.order_subtotal(p_order_id) < v_coupon.min_subtotal_millimes then
    perform public.rule_error('couponMinimum');
  end if;
  if v_coupon.followers_only and not exists (
    select 1 from public.follows where follower_id = p_buyer_id and seller_id = v_order.seller_id
  ) then
    perform public.rule_error('couponFollowersOnly');
  end if;
  if (v_coupon.max_uses is not null
      and public.coupon_uses(v_coupon.id, null, p_order_id) >= v_coupon.max_uses)
     or (v_coupon.once_per_buyer
      and public.coupon_uses(v_coupon.id, p_buyer_id, p_order_id) > 0) then
    perform public.rule_error('couponUsedUp');
  end if;
  return v_coupon;
end;
$$;

-- The discount the code would give on the order now (checkout preview).
create or replace function public.preview_coupon(p_buyer_id uuid, p_order_id uuid, p_code text)
returns integer
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_coupon public.coupons;
begin
  v_coupon := public.check_coupon(p_buyer_id, p_order_id, p_code);
  return public.coupon_discount(v_coupon.kind, v_coupon.value, public.order_subtotal(p_order_id));
end;
$$;

-- The view gains the discount; checkout takes an optional code. The free
-- delivery threshold still looks at the products before the discount.
drop function public.checkout_order(uuid, uuid, uuid);
drop view public.order_summaries;
create view public.order_summaries
with (security_invoker = true) as
select
  o.*,
  coalesce(sum(p.price_millimes), 0)::integer as subtotal_millimes,
  count(p.id)::integer as item_count,
  public.coupon_discount(o.coupon_kind, o.coupon_value,
    coalesce(sum(p.price_millimes), 0)::integer) as discount_millimes,
  (coalesce(sum(p.price_millimes), 0)
    - public.coupon_discount(o.coupon_kind, o.coupon_value,
        coalesce(sum(p.price_millimes), 0)::integer)
    + coalesce(o.delivery_fee_millimes, 0))::integer as total_millimes,
  public.order_confirm_by(o) as confirm_by
from public.orders o
left join public.purchases p on p.order_id = o.id
group by o.id;
grant select on public.order_summaries to authenticated;

create or replace function public.checkout_order(
  p_order_id uuid,
  p_buyer_id uuid,
  p_address_id uuid,
  p_coupon_code text default null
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
  v_coupon public.coupons;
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
  if nullif(btrim(coalesce(p_coupon_code, '')), '') is not null then
    -- Lock the coupon so two buyers cannot both take its last use.
    perform 1 from public.coupons
    where seller_id = v_order.seller_id and code = upper(btrim(p_coupon_code)) for update;
    v_coupon := public.check_coupon(p_buyer_id, p_order_id, p_coupon_code);
  end if;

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
    coupon_id = v_coupon.id,
    coupon_code = v_coupon.code,
    coupon_kind = v_coupon.kind,
    coupon_value = v_coupon.value,
    updated_at = now()
  where id = p_order_id;

  select * into v_result from public.order_summaries where id = p_order_id;
  return v_result;
end;
$$;

revoke execute on function public.checkout_order(uuid, uuid, uuid, text) from public, anon, authenticated;
revoke execute on function public.create_coupon(uuid, uuid, text, text, integer, integer, integer, boolean, boolean, integer)
  from public, anon, authenticated;
revoke execute on function public.set_coupon_active(uuid, uuid, boolean) from public, anon, authenticated;
revoke execute on function public.check_coupon(uuid, uuid, text) from public, anon, authenticated;
revoke execute on function public.preview_coupon(uuid, uuid, text) from public, anon, authenticated;
revoke execute on function public.coupon_uses(uuid, uuid, uuid) from public, anon, authenticated;
grant execute on function public.checkout_order(uuid, uuid, uuid, text) to service_role;
grant execute on function public.create_coupon(uuid, uuid, text, text, integer, integer, integer, boolean, boolean, integer)
  to service_role;
grant execute on function public.set_coupon_active(uuid, uuid, boolean) to service_role;
grant execute on function public.preview_coupon(uuid, uuid, text) to service_role;
