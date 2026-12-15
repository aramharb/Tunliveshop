-- P3-09: points when an order completes (back on a return), the seller's
-- loyalty reward code, codes for returning buyers, returning-buyer numbers.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000f901'), ('00000000-0000-0000-0000-00000000f902'),
  ('00000000-0000-0000-0000-00000000f903');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000f901', 'Seller', true),
  ('00000000-0000-0000-0000-00000000f902', 'Buyer', false),
  ('00000000-0000-0000-0000-00000000f903', 'Other', false);
insert into public.shops (seller_id, name) values ('00000000-0000-0000-0000-00000000f901', 'Fripe');
insert into public.items (id, seller_id, title, category, price_millimes, stock, status)
values ('00000000-0000-0000-0000-00000000f9a1', '00000000-0000-0000-0000-00000000f901',
  'Sac', 'hwayej', 25500, 10, 'active');
insert into public.lives (id, seller_id, title, category, status) values
  ('00000000-0000-0000-0000-00000000f9b1', '00000000-0000-0000-0000-00000000f901', 'L1', 'women', 'ended'),
  ('00000000-0000-0000-0000-00000000f9b2', '00000000-0000-0000-0000-00000000f901', 'L2', 'women', 'ended'),
  ('00000000-0000-0000-0000-00000000f9b3', '00000000-0000-0000-0000-00000000f901', 'L3', 'women', 'ended'),
  ('00000000-0000-0000-0000-00000000f9b4', '00000000-0000-0000-0000-00000000f901', 'L4', 'women', 'live');
insert into public.purchases (id, live_id, item_id, buyer_id, seller_id, price_millimes, position, status)
select gen_random_uuid(), l, '00000000-0000-0000-0000-00000000f9a1',
  '00000000-0000-0000-0000-00000000f902', '00000000-0000-0000-0000-00000000f901', 25500, 1, 'reserved'
from unnest(array['00000000-0000-0000-0000-00000000f9b1', '00000000-0000-0000-0000-00000000f9b2',
  '00000000-0000-0000-0000-00000000f9b3', '00000000-0000-0000-0000-00000000f9b4']::uuid[]) l;

create function pg_temp.expect_rule(p_sql text, p_code text) returns void language plpgsql as $$
begin
  execute p_sql;
  raise exception 'expected %', p_code;
exception when sqlstate 'P0001' then
  if sqlerrm <> p_code then raise exception 'expected %, got %', p_code, sqlerrm; end if;
end;
$$;

create function pg_temp.complete(p_live uuid) returns uuid language plpgsql as $$
declare o uuid;
begin
  select id into o from public.orders where live_id = p_live;
  update public.orders set status = 'delivered', cash_status = 'collected', delivered_at = now(),
    cash_collected_millimes = 25500, cash_collected_by = 'courier' where id = o;
  update public.orders set status = 'completed', completed_at = now(), closed_at = now() where id = o;
  return o;
end;
$$;

do $$
declare
  s uuid := '00000000-0000-0000-0000-00000000f901';
  b uuid := '00000000-0000-0000-0000-00000000f902';
  x uuid := '00000000-0000-0000-0000-00000000f903';
  o1 uuid; o2 uuid; o3 uuid; o4 uuid;
  prog public.loyalty_programs;
  c public.coupons;
begin
  if public.loyalty_points_for(25999) <> 25 or public.loyalty_points_for(-5) <> 0 then
    raise exception 'points rule';
  end if;

  -- Program: every 2 completed orders, 10% off, valid 30 days.
  perform pg_temp.expect_rule(format(
    'select public.set_loyalty_program(%L, 1, %L, 10, 30, true)', s, 'percent'), 'invalidLoyalty');
  perform pg_temp.expect_rule(format(
    'select public.set_loyalty_program(%L, 2, %L, 10, 30, true)', x, 'percent'), 'notOwner');
  prog := public.set_loyalty_program(s, 2, 'percent', 10, 30, true);
  if prog.orders_needed <> 2 then raise exception 'program %', prog; end if;

  -- First completed order: 25 points, no reward yet.
  o1 := pg_temp.complete('00000000-0000-0000-0000-00000000f9b1');
  if (select sum(points) from public.loyalty_points where user_id = b) <> 25 then
    raise exception 'points after one';
  end if;
  if exists (select 1 from public.coupons where buyer_id = b) then raise exception 'early reward'; end if;

  -- Second: the reward code, for this buyer only, once.
  o2 := pg_temp.complete('00000000-0000-0000-0000-00000000f9b2');
  select * into c from public.coupons where buyer_id = b;
  if c.code !~ '^MERCI[0-9A-F]{6}$' or c.kind <> 'percent' or c.value <> 10 or c.max_uses <> 1
     or c.reward_order_id <> o2 or c.expires_at <> now() + interval '30 days' then
    raise exception 'reward %', c;
  end if;
  if not exists (select 1 from public.notifications where user_id = b and kind = 'loyalty_reward'
                 and data->>'code' = c.code) then
    raise exception 'buyer not told';
  end if;
  select id into o4 from public.orders where live_id = '00000000-0000-0000-0000-00000000f9b4';
  if public.preview_coupon(b, o4, lower(c.code)) <> 2550 then raise exception 'reward preview'; end if;

  -- A code for returning buyers.
  perform public.create_coupon(gen_random_uuid(), s, 'FIDELE', 'amount', 3000, 0, null, true, false, 7, true);
  if public.preview_coupon(b, o4, 'FIDELE') <> 3000 then raise exception 'returning code'; end if;

  -- A return takes the points back.
  update public.orders set status = 'returning' where id = o1;
  if (select sum(points) from public.loyalty_points where user_id = b) <> 25 then
    raise exception 'points after return';
  end if;
  update public.orders set status = 'completed' where id = o1;
  if (select sum(points) from public.loyalty_points where user_id = b) <> 25 then
    raise exception 'points twice';
  end if;

  -- Switched off: no more rewards.
  perform public.set_loyalty_program(s, 2, 'percent', 10, 30, false);
  o3 := pg_temp.complete('00000000-0000-0000-0000-00000000f9b3');
  if (select count(*) from public.coupons where buyer_id = b) <> 1 then raise exception 'reward off'; end if;
end $$;

-- Someone else's personal code, and the returning-only code for a new buyer.
insert into public.purchases (id, live_id, item_id, buyer_id, seller_id, price_millimes, position, status)
values (gen_random_uuid(), '00000000-0000-0000-0000-00000000f9b4', '00000000-0000-0000-0000-00000000f9a1',
  '00000000-0000-0000-0000-00000000f903', '00000000-0000-0000-0000-00000000f901', 25500, 2, 'reserved');
do $$
declare
  x uuid := '00000000-0000-0000-0000-00000000f903';
  o uuid;
  code text;
begin
  select id into o from public.orders where buyer_id = x;
  select c.code into code from public.coupons c where buyer_id = '00000000-0000-0000-0000-00000000f902';
  perform pg_temp.expect_rule(format('select public.preview_coupon(%L, %L, %L)', x, o, code),
    'couponNotValid');
  perform pg_temp.expect_rule(format('select public.preview_coupon(%L, %L, %L)', x, o, 'FIDELE'),
    'couponReturningOnly');
end $$;

-- The buyer reads their points and personal code; the seller their numbers.
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f902', true);
do $$
begin
  if (select count(*) from public.loyalty_points) <> 4 then raise exception 'own points'; end if;
  if (select count(*) from public.coupons) <> 1 then raise exception 'own code'; end if;
  begin
    insert into public.loyalty_points (user_id, order_id, seller_id, kind, points)
    select user_id, order_id, seller_id, 'earned', 1000 from public.loyalty_points limit 1;
    raise exception 'wrote points';
  exception when insufficient_privilege then null;
  end;
end $$;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f901', true);
do $$
declare r record;
begin
  select * into r from public.seller_loyalty_stats();
  if r.buyers <> 1 or r.returning_buyers <> 1 or r.orders <> 3 or r.returning_orders <> 2 then
    raise exception 'stats %', r;
  end if;
end $$;
rollback;
