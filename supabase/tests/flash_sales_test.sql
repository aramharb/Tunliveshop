-- P3-06: flash sales. The sale price applies while the sale runs, then the
-- regular price comes back (deadline, sale pieces gone, or stopped).
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000f601'), ('00000000-0000-0000-0000-00000000f602'),
  ('00000000-0000-0000-0000-00000000f603'), ('00000000-0000-0000-0000-00000000f604'),
  ('00000000-0000-0000-0000-00000000f605');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000f601', 'Shop', true),
  ('00000000-0000-0000-0000-00000000f602', 'B2', false),
  ('00000000-0000-0000-0000-00000000f603', 'B3', false),
  ('00000000-0000-0000-0000-00000000f604', 'B4', false),
  ('00000000-0000-0000-0000-00000000f605', 'Other shop', true);
insert into public.items (id, seller_id, title, category, price_millimes, stock, status, selling_method) values
  ('00000000-0000-0000-0000-00000000f6a1', '00000000-0000-0000-0000-00000000f601', 'Veste', 'hwayej', 40000, 5, 'active', 'fixed_price'),
  ('00000000-0000-0000-0000-00000000f6a2', '00000000-0000-0000-0000-00000000f601', 'Sac', 'hwayej', 20000, 1, 'active', 'auction'),
  ('00000000-0000-0000-0000-00000000f6a3', '00000000-0000-0000-0000-00000000f601', 'Jean', 'hwayej', 30000, 3, 'active', 'fixed_price');
insert into public.lives (id, seller_id, title, category, status) values
  ('00000000-0000-0000-0000-00000000f6b1', '00000000-0000-0000-0000-00000000f601', 'L', 'hwayej', 'live');

create function pg_temp.expect_rule(p_sql text, p_code text) returns void language plpgsql as $$
begin
  execute p_sql;
  raise exception 'expected %', p_code;
exception when sqlstate 'P0001' then
  if sqlerrm <> p_code then raise exception 'expected %, got %', p_code, sqlerrm; end if;
end;
$$;

do $$
declare
  s uuid := '00000000-0000-0000-0000-00000000f601';
  other uuid := '00000000-0000-0000-0000-00000000f605';
  live uuid := '00000000-0000-0000-0000-00000000f6b1';
  veste uuid := '00000000-0000-0000-0000-00000000f6a1';
  sac uuid := '00000000-0000-0000-0000-00000000f6a2';
  jean uuid := '00000000-0000-0000-0000-00000000f6a3';
  sale public.flash_sales;
  p public.purchases;
begin
  -- Price rule.
  if public.flash_sale_price(40000, 'percent', 25) <> 30000 then raise exception 'percent'; end if;
  if public.flash_sale_price(33333, 'percent', 10) <> 30000 then raise exception 'rounding'; end if;
  if public.flash_sale_price(40000, 'amount', 5000) <> 35000 then raise exception 'amount'; end if;
  if public.flash_sale_price(40000, 'amount', 40000) is not null then raise exception 'free'; end if;
  if public.flash_sale_price(40000, 'percent', 95) is not null then raise exception 'too much'; end if;

  -- Who and what.
  perform pg_temp.expect_rule(format(
    'select public.start_flash_sale(gen_random_uuid(), %L, %L, %L, %L, 20, 2, 5)',
    other, live, veste, 'percent'), 'notOwner');
  perform pg_temp.expect_rule(format(
    'select public.start_flash_sale(gen_random_uuid(), %L, %L, %L, %L, 20, 1, 5)',
    s, live, sac, 'percent'), 'notForSale');
  perform pg_temp.expect_rule(format(
    'select public.start_flash_sale(gen_random_uuid(), %L, %L, %L, %L, 20, 6, 5)',
    s, live, veste, 'percent'), 'invalidFlashSale');
  perform pg_temp.expect_rule(format(
    'select public.start_flash_sale(gen_random_uuid(), %L, %L, %L, %L, 20, 2, 61)',
    s, live, veste, 'percent'), 'invalidFlashSale');
  perform pg_temp.expect_rule(format(
    'select public.start_flash_sale(gen_random_uuid(), %L, %L, %L, %L, 50000, 2, 5)',
    s, live, veste, 'amount'), 'invalidFlashSale');

  -- 25% off, 2 sale pieces, 5 minutes. The product is pinned.
  sale := public.start_flash_sale('00000000-0000-0000-0000-00000000f6c1', s, live, veste,
    'percent', 25, 2, 5);
  if sale.sale_price_millimes <> 30000 or sale.regular_price_millimes <> 40000
     or sale.ends_at <> now() + interval '5 minutes' then
    raise exception 'sale %', sale;
  end if;
  if (select pinned_item_id from public.lives where id = live) <> veste then raise exception 'not pinned'; end if;
  -- Same id again: the same sale.
  sale := public.start_flash_sale('00000000-0000-0000-0000-00000000f6c1', s, live, veste,
    'percent', 25, 2, 5);
  if (select count(*) from public.flash_sales where live_id = live) <> 1 then raise exception 'twice'; end if;
  -- One sale at a time in a live.
  perform pg_temp.expect_rule(format(
    'select public.start_flash_sale(gen_random_uuid(), %L, %L, %L, %L, 10, 1, 5)',
    s, live, jean, 'percent'), 'flashSaleRunning');

  -- Two buyers get the sale price; the last sale piece ends the sale.
  p := public.buy_now(gen_random_uuid(), live, veste, '00000000-0000-0000-0000-00000000f602');
  if p.price_millimes <> 30000 or p.flash_sale_id <> sale.id then raise exception 'p1 %', p; end if;
  p := public.buy_now(gen_random_uuid(), live, veste, '00000000-0000-0000-0000-00000000f603');
  if p.price_millimes <> 30000 then raise exception 'p2 %', p; end if;
  select * into sale from public.flash_sales where id = sale.id;
  if sale.claimed <> 2 or sale.ended_at is null then raise exception 'not ended %', sale; end if;
  p := public.buy_now(gen_random_uuid(), live, veste, '00000000-0000-0000-0000-00000000f604');
  if p.price_millimes <> 40000 or p.flash_sale_id is not null then raise exception 'p3 %', p; end if;
  if (select price_millimes from public.items where id = veste) <> 40000 then raise exception 'price changed'; end if;

  -- A new sale on the jeans; its timer runs out and the regular price is back.
  sale := public.start_flash_sale('00000000-0000-0000-0000-00000000f6c2', s, live, jean,
    'amount', 5000, 3, 1);
  update public.flash_sales set started_at = now() - interval '2 minutes',
    ends_at = now() - interval '1 minute' where id = sale.id;
  p := public.buy_now(gen_random_uuid(), live, jean, '00000000-0000-0000-0000-00000000f602');
  if p.price_millimes <> 30000 or p.flash_sale_id is not null then raise exception 'timer %', p; end if;

  -- A third sale, stopped by the seller.
  sale := public.start_flash_sale('00000000-0000-0000-0000-00000000f6c3', s, live, jean,
    'percent', 10, 1, 5);
  perform pg_temp.expect_rule(format('select public.end_flash_sale(%L, %L)', sale.id, other), 'notOwner');
  sale := public.end_flash_sale(sale.id, s);
  if sale.ended_at is null then raise exception 'not stopped'; end if;
  sale := public.end_flash_sale(sale.id, s);
  p := public.buy_now(gen_random_uuid(), live, jean, '00000000-0000-0000-0000-00000000f603');
  if p.price_millimes <> 30000 then raise exception 'stopped %', p; end if;
end $$;

-- Signed-in people read sales but cannot write them or call the functions.
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f602', true);
do $$
begin
  if (select count(*) from public.flash_sales where live_id = '00000000-0000-0000-0000-00000000f6b1') <> 3 then
    raise exception 'not readable';
  end if;
  begin
    update public.flash_sales set sale_price_millimes = 1;
    if found then raise exception 'wrote a sale'; end if;
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.end_flash_sale('00000000-0000-0000-0000-00000000f6c3',
      '00000000-0000-0000-0000-00000000f601');
    raise exception 'called end_flash_sale';
  exception when insufficient_privilege then null;
  end;
end $$;
rollback;
