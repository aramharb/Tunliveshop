-- P3-07: seller discount codes checked at checkout.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000f701'), ('00000000-0000-0000-0000-00000000f702'),
  ('00000000-0000-0000-0000-00000000f703'), ('00000000-0000-0000-0000-00000000f704');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000f701', 'Seller', true),
  ('00000000-0000-0000-0000-00000000f702', 'B1', false),
  ('00000000-0000-0000-0000-00000000f703', 'B2', false),
  ('00000000-0000-0000-0000-00000000f704', 'No shop', true);
insert into public.shops (seller_id, name, default_delivery_fee_millimes)
  values ('00000000-0000-0000-0000-00000000f701', 'Shop', 7000);
insert into public.addresses (id, user_id, recipient_name, phone, governorate, delegation, street) values
  ('00000000-0000-0000-0000-00000000f7d1', '00000000-0000-0000-0000-00000000f702', 'Yassine', '+21622123456', 'ariana', 'Ariana Ville', 'Nahj 12'),
  ('00000000-0000-0000-0000-00000000f7d2', '00000000-0000-0000-0000-00000000f703', 'Amel', '+21622123457', 'sfax', 'Sfax Ville', 'Nahj 3');
insert into public.items (id, seller_id, title, category, price_millimes, stock, status, selling_method) values
  ('00000000-0000-0000-0000-00000000f7a1', '00000000-0000-0000-0000-00000000f701', 'Veste', 'hwayej', 40000, 9, 'active', 'fixed_price'),
  ('00000000-0000-0000-0000-00000000f7a2', '00000000-0000-0000-0000-00000000f701', 'Sac', 'hwayej', 15000, 9, 'active', 'fixed_price');
insert into public.lives (id, seller_id, title, category, status) values
  ('00000000-0000-0000-0000-00000000f7b1', '00000000-0000-0000-0000-00000000f701', 'L1', 'hwayej', 'live'),
  ('00000000-0000-0000-0000-00000000f7b2', '00000000-0000-0000-0000-00000000f701', 'L2', 'hwayej', 'live');

create function pg_temp.expect_rule(p_sql text, p_code text) returns void language plpgsql as $$
begin
  execute p_sql;
  raise exception 'expected % from %', p_code, p_sql;
exception when sqlstate 'P0001' then
  if sqlerrm <> p_code then raise exception 'expected % got % from %', p_code, sqlerrm, p_sql; end if;
end $$;

do $$
declare
  s uuid := '00000000-0000-0000-0000-00000000f701';
  b1 uuid := '00000000-0000-0000-0000-00000000f702';
  b2 uuid := '00000000-0000-0000-0000-00000000f703';
  a1 uuid := '00000000-0000-0000-0000-00000000f7d1';
  a2 uuid := '00000000-0000-0000-0000-00000000f7d2';
  veste uuid := '00000000-0000-0000-0000-00000000f7a1';
  sac uuid := '00000000-0000-0000-0000-00000000f7a2';
  l1 uuid := '00000000-0000-0000-0000-00000000f7b1';
  l2 uuid := '00000000-0000-0000-0000-00000000f7b2';
  c public.coupons;
  o1 uuid;
  o2 uuid;
  o3 uuid;
  sum public.order_summaries;
begin
  if public.coupon_discount('percent', 10, 40000) <> 4000 then raise exception 'pct'; end if;
  if public.coupon_discount('amount', 50000, 40000) <> 40000 then raise exception 'cap'; end if;

  -- Creating codes.
  perform pg_temp.expect_rule(format(
    'select public.create_coupon(gen_random_uuid(), %L, %L, %L, 10, 0, null, true, false, 7)',
    '00000000-0000-0000-0000-00000000f704', 'SOLDES', 'percent'), 'notOwner');
  perform pg_temp.expect_rule(format(
    'select public.create_coupon(gen_random_uuid(), %L, %L, %L, 10, 0, null, true, false, 7)',
    s, 'no', 'percent'), 'invalidCoupon');
  perform pg_temp.expect_rule(format(
    'select public.create_coupon(gen_random_uuid(), %L, %L, %L, 95, 0, null, true, false, 7)',
    s, 'SOLDES', 'percent'), 'invalidCoupon');
  perform pg_temp.expect_rule(format(
    'select public.create_coupon(gen_random_uuid(), %L, %L, %L, 10, 0, null, true, false, 91)',
    s, 'SOLDES', 'percent'), 'invalidCoupon');
  c := public.create_coupon('00000000-0000-0000-0000-00000000f7c1', s, ' soldes10 ', 'percent',
    10, 30000, 2, true, false, 7);
  if c.code <> 'SOLDES10' or c.expires_at <> now() + interval '7 days' then raise exception 'coupon %', c; end if;
  perform pg_temp.expect_rule(format(
    'select public.create_coupon(gen_random_uuid(), %L, %L, %L, 5000, 0, null, true, false, 7)',
    s, 'SOLDES10', 'amount'), 'couponCodeTaken');
  perform public.create_coupon('00000000-0000-0000-0000-00000000f7c2', s, 'FANS', 'amount',
    5000, 0, null, false, true, 7);

  -- B1's first order: 40 DT, code applies (10% = 4 DT), fee 7 DT.
  perform public.buy_now(gen_random_uuid(), l1, veste, b1);
  select id into o1 from public.orders where live_id = l1 and buyer_id = b1;
  perform pg_temp.expect_rule(format('select public.preview_coupon(%L, %L, %L)', b1, o1, 'NOPE'),
    'couponNotValid');
  perform pg_temp.expect_rule(format('select public.preview_coupon(%L, %L, %L)', b2, o1, 'SOLDES10'),
    'notFound');
  if public.preview_coupon(b1, o1, 'soldes10') <> 4000 then raise exception 'preview'; end if;
  sum := public.checkout_order(o1, b1, a1, 'soldes10');
  if sum.coupon_code <> 'SOLDES10' or sum.discount_millimes <> 4000
     or sum.total_millimes <> 40000 - 4000 + 7000 then
    raise exception 'checkout %', sum;
  end if;

  -- Once per buyer: B1's second order (another live) cannot use it again.
  perform public.buy_now(gen_random_uuid(), l2, veste, b1);
  select id into o2 from public.orders where live_id = l2 and buyer_id = b1;
  perform pg_temp.expect_rule(format('select public.checkout_order(%L, %L, %L, %L)', o2, b1, a1, 'SOLDES10'),
    'couponUsedUp');

  -- Minimum: B2 with 15 DT only.
  perform public.buy_now(gen_random_uuid(), l1, sac, b2);
  select id into o3 from public.orders where live_id = l1 and buyer_id = b2;
  perform pg_temp.expect_rule(format('select public.preview_coupon(%L, %L, %L)', b2, o3, 'SOLDES10'),
    'couponMinimum');
  -- Followers only.
  perform pg_temp.expect_rule(format('select public.preview_coupon(%L, %L, %L)', b2, o3, 'FANS'),
    'couponFollowersOnly');
  insert into public.follows (follower_id, seller_id) values (b2, s);
  if public.preview_coupon(b2, o3, 'FANS') <> 5000 then raise exception 'fans'; end if;

  -- Switched off: not valid any more; the order already sent keeps it.
  perform pg_temp.expect_rule(format('select public.set_coupon_active(%L, %L, false)',
    c.id, b1), 'notFound');
  perform public.set_coupon_active(c.id, s, false);
  perform pg_temp.expect_rule(format('select public.preview_coupon(%L, %L, %L)', b1, o2, 'SOLDES10'),
    'couponNotValid');
  if (select discount_millimes from public.order_summaries where id = o1) <> 4000 then
    raise exception 'sent order lost its discount';
  end if;

  -- Checkout without a code clears it; expired codes are not valid.
  perform public.set_coupon_active(c.id, s, true);
  update public.coupons set expires_at = now() - interval '1 second', created_at = now() - interval '1 day'
  where id = c.id;
  perform pg_temp.expect_rule(format('select public.preview_coupon(%L, %L, %L)', b1, o2, 'SOLDES10'),
    'couponNotValid');
  sum := public.checkout_order(o2, b1, a1);
  if sum.coupon_id is not null or sum.discount_millimes <> 0 then raise exception 'no code %', sum; end if;
end $$;

-- Sellers see only their own codes; buyers none.
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f702', true);
do $$
begin
  if exists (select 1 from public.coupons) then raise exception 'buyer sees coupons'; end if;
  begin
    perform public.preview_coupon('00000000-0000-0000-0000-00000000f702',
      '00000000-0000-0000-0000-00000000f702', 'FANS');
    raise exception 'called preview_coupon';
  exception when insufficient_privilege then null;
  end;
end $$;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f701', true);
do $$
begin
  if (select count(*) from public.coupons) <> 2 then raise exception 'seller list'; end if;
end $$;
rollback;
