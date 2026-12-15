-- P3-09: loyalty points, badges and seller loyalty programs (scope 3.13,
-- 2.19). Rules, also in lib/features/loyalty/domain/loyalty.dart:
--   * a buyer earns 1 point per whole dinar paid for products (after any
--     code discount) when an order is completed; it is taken back if the
--     order leaves completed (a return). Points are promotional only: they
--     are never paid out or moved to someone else, and nothing here spends
--     them yet (owner decision);
--   * badges come from the points: first order, bronze 100, silver 500,
--     gold 2000 (computed in the app);
--   * a seller may run one loyalty program: every N completed orders (2 to
--     20) a buyer gets a personal code (percent 1 to 90 or an amount) valid
--     7 to 90 days, for one order with that seller;
--   * a seller code may be for returning buyers only: those with at least
--     one completed order with the seller (couponReturningOnly).

alter type public.notification_kind add value 'loyalty_reward';

create type public.loyalty_entry_kind as enum ('earned', 'reversed');

create table public.loyalty_points (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles (id) on delete cascade,
  order_id uuid not null references public.orders (id) on delete cascade,
  seller_id uuid not null references public.profiles (id) on delete cascade,
  kind public.loyalty_entry_kind not null,
  points integer not null,
  created_at timestamptz not null default now(),
  unique (order_id, kind)
);
create index loyalty_points_user on public.loyalty_points (user_id, created_at desc);

create table public.loyalty_programs (
  seller_id uuid primary key references public.profiles (id) on delete cascade,
  orders_needed integer not null check (orders_needed between 2 and 20),
  kind public.flash_discount not null,
  value integer not null check (value > 0),
  days integer not null check (days between 7 and 90),
  active boolean not null default true,
  updated_at timestamptz not null default now(),
  check (kind <> 'percent' or value <= 90)
);

-- Personal codes (loyalty rewards) and codes for returning buyers.
alter table public.coupons
  add column buyer_id uuid references public.profiles (id) on delete cascade,
  add column returning_only boolean not null default false,
  add column reward_order_id uuid unique references public.orders (id) on delete set null;

alter table public.loyalty_points enable row level security;
alter table public.loyalty_programs enable row level security;
create policy loyalty_points_own on public.loyalty_points for select to authenticated
  using (user_id = auth.uid());
-- Buyers see a seller's program to know what they work towards.
create policy loyalty_programs_read on public.loyalty_programs for select to authenticated
  using (true);
create policy "coupons personal read" on public.coupons
  for select to authenticated using (buyer_id = auth.uid());
revoke all on public.loyalty_points, public.loyalty_programs from anon, authenticated;
grant select on public.loyalty_points, public.loyalty_programs to authenticated;

create or replace function public.notification_group(p_kind public.notification_kind)
returns text language sql immutable as $$
  select case p_kind::text
    when 'followed_live' then 'lives'
    when 'outbid' then 'auctions'
    when 'auction_won' then 'auctions'
    when 'low_stock' then 'selling'
    when 'application_reviewed' then 'selling'
    when 'review_received' then 'selling'
    when 'offer_received' then 'selling'
    when 'message_received' then 'messages'
    else 'orders'
  end
$$;

-- Same rule as loyaltyPointsFor in the app.
create function public.loyalty_points_for(p_paid_millimes integer)
returns integer language sql immutable as $$
  select greatest(coalesce(p_paid_millimes, 0), 0) / 1000
$$;

-- Points and seller rewards when an order completes; points back when it
-- leaves completed.
create function public.loyalty_on_order() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_paid integer;
  v_program public.loyalty_programs;
  v_count integer;
  v_coupon public.coupons;
  v_shop text;
begin
  if new.status = 'completed' and old.status is distinct from 'completed' then
    -- An order completed again after a return earns and rewards nothing new.
    if exists (select 1 from loyalty_points where order_id = new.id) then return null; end if;
    v_paid := order_subtotal(new.id)
      - coupon_discount(new.coupon_kind, new.coupon_value, order_subtotal(new.id));
    if loyalty_points_for(v_paid) > 0 then
      insert into loyalty_points (user_id, order_id, seller_id, kind, points)
      values (new.buyer_id, new.id, new.seller_id, 'earned', loyalty_points_for(v_paid))
      on conflict (order_id, kind) do nothing;
    end if;

    select * into v_program from loyalty_programs where seller_id = new.seller_id and active;
    if found then
      select count(*) into v_count from orders
      where buyer_id = new.buyer_id and seller_id = new.seller_id and status = 'completed';
      if v_count > 0 and v_count % v_program.orders_needed = 0 then
        insert into coupons
          (id, seller_id, code, kind, value, max_uses, once_per_buyer, expires_at,
           buyer_id, reward_order_id)
        values
          (gen_random_uuid(), new.seller_id,
           'MERCI' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 6)),
           v_program.kind, v_program.value, 1, true,
           now() + make_interval(days => v_program.days), new.buyer_id, new.id)
        on conflict do nothing
        returning * into v_coupon;
        if v_coupon.id is not null then
          select name into v_shop from shops where seller_id = new.seller_id;
          perform notify_user(new.buyer_id, 'loyalty_reward', jsonb_build_object(
            'coupon_id', v_coupon.id, 'code', v_coupon.code, 'seller_id', new.seller_id,
            'shop', v_shop, 'kind', v_coupon.kind, 'value', v_coupon.value));
        end if;
      end if;
    end if;
  elsif old.status = 'completed' and new.status <> 'completed' then
    insert into loyalty_points (user_id, order_id, seller_id, kind, points)
    select user_id, order_id, seller_id, 'reversed', -points
    from loyalty_points where order_id = new.id and kind = 'earned'
    on conflict (order_id, kind) do nothing;
  end if;
  return null;
end;
$$;
create trigger orders_loyalty after update of status on public.orders
  for each row execute function public.loyalty_on_order();

-- The seller sets or switches off their program. Called by the `loyalty`
-- Edge Function with the caller's id.
create function public.set_loyalty_program(
  p_seller_id uuid,
  p_orders_needed integer,
  p_kind text,
  p_value integer,
  p_days integer,
  p_active boolean
)
returns public.loyalty_programs
language plpgsql
security definer
set search_path = public
as $$
declare v_result public.loyalty_programs;
begin
  if not exists (select 1 from shops where seller_id = p_seller_id) then
    perform rule_error('notOwner');
  end if;
  if p_orders_needed is null or p_orders_needed not between 2 and 20
     or p_kind is null or p_kind not in ('percent', 'amount')
     or p_value is null or p_value <= 0 or (p_kind = 'percent' and p_value > 90)
     or p_days is null or p_days not between 7 and 90 then
    perform rule_error('invalidLoyalty');
  end if;
  insert into loyalty_programs (seller_id, orders_needed, kind, value, days, active)
  values (p_seller_id, p_orders_needed, p_kind::flash_discount, p_value, p_days,
          coalesce(p_active, true))
  on conflict (seller_id) do update set
    orders_needed = excluded.orders_needed, kind = excluded.kind, value = excluded.value,
    days = excluded.days, active = excluded.active, updated_at = now()
  returning * into v_result;
  return v_result;
end;
$$;

-- Returning-buyer numbers for the signed-in seller (works on auth.uid()).
create function public.seller_loyalty_stats()
returns table (buyers integer, returning_buyers integer, orders integer, returning_orders integer)
language sql
stable
security definer
set search_path = public
as $$
  with per_buyer as (
    select buyer_id, count(*)::integer as n
    from orders
    where seller_id = auth.uid() and status in ('delivered', 'completed')
    group by buyer_id
  )
  select count(*)::integer,
         count(*) filter (where n >= 2)::integer,
         coalesce(sum(n), 0)::integer,
         coalesce(sum(n - 1) filter (where n >= 2), 0)::integer
  from per_buyer
$$;

-- Codes for returning buyers and personal codes.
drop function public.create_coupon(uuid, uuid, text, text, integer, integer, integer, boolean, boolean, integer);
create function public.create_coupon(
  p_id uuid,
  p_seller_id uuid,
  p_code text,
  p_kind text,
  p_value integer,
  p_min_subtotal integer,
  p_max_uses integer,
  p_once_per_buyer boolean,
  p_followers_only boolean,
  p_days integer,
  p_returning_only boolean default false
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
      where seller_id = p_seller_id and buyer_id is null and active and expires_at > now()) >= 50 then
    perform public.rule_error('limitReached');
  end if;
  insert into public.coupons
    (id, seller_id, code, kind, value, min_subtotal_millimes, max_uses,
     once_per_buyer, followers_only, returning_only, expires_at)
  values
    (p_id, p_seller_id, v_code, p_kind::public.flash_discount, p_value,
     coalesce(p_min_subtotal, 0), p_max_uses, coalesce(p_once_per_buyer, true),
     coalesce(p_followers_only, false), coalesce(p_returning_only, false),
     now() + make_interval(days => p_days))
  returning * into v_result;
  return v_result;
end;
$$;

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
  -- Someone else's personal code answers like an unknown one.
  if not found or not v_coupon.active or v_coupon.expires_at <= now()
     or (v_coupon.buyer_id is not null and v_coupon.buyer_id <> p_buyer_id) then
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
  if v_coupon.returning_only and not exists (
    select 1 from public.orders
    where buyer_id = p_buyer_id and seller_id = v_order.seller_id and status = 'completed'
  ) then
    perform public.rule_error('couponReturningOnly');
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

revoke execute on function public.loyalty_points_for(integer) from public, anon;
revoke execute on function public.set_loyalty_program(uuid, integer, text, integer, integer, boolean)
  from public, anon, authenticated;
revoke execute on function public.seller_loyalty_stats() from public, anon;
revoke execute on function public.create_coupon(uuid, uuid, text, text, integer, integer, integer, boolean, boolean, integer, boolean)
  from public, anon, authenticated;
revoke execute on function public.check_coupon(uuid, uuid, text) from public, anon, authenticated;
grant execute on function public.set_loyalty_program(uuid, integer, text, integer, integer, boolean)
  to service_role;
grant execute on function public.seller_loyalty_stats() to authenticated;
grant execute on function public.create_coupon(uuid, uuid, text, text, integer, integer, integer, boolean, boolean, integer, boolean)
  to service_role;
