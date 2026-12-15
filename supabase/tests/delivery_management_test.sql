-- P2-03: free delivery, shipment details, settlements and reconciliation.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000c001'), ('00000000-0000-0000-0000-00000000c002'),
  ('00000000-0000-0000-0000-00000000c003');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000c001', 'Seller', true),
  ('00000000-0000-0000-0000-00000000c002', 'B1', false),
  ('00000000-0000-0000-0000-00000000c003', 'Other seller', true);
insert into public.shops (seller_id, name, default_delivery_fee_millimes, free_delivery_from_millimes)
  values ('00000000-0000-0000-0000-00000000c001', 'Shop', 8000, 50000);
insert into public.addresses (id, user_id, recipient_name, phone, governorate, delegation, street)
values ('00000000-0000-0000-0000-00000000c0d1', '00000000-0000-0000-0000-00000000c002', 'Yassine', '+21622123456', 'ariana', 'Ariana Ville', 'Nahj 12');
insert into public.items (id, seller_id, title, category, price_millimes, stock, status, selling_method)
values
  ('00000000-0000-0000-0000-00000000c0a1', '00000000-0000-0000-0000-00000000c001', 'Cheap', 'hwayej', 20000, 5, 'active', 'fixed_price'),
  ('00000000-0000-0000-0000-00000000c0a2', '00000000-0000-0000-0000-00000000c001', 'Dear', 'hwayej', 60000, 5, 'active', 'fixed_price');
insert into public.lives (id, seller_id, title, category, status) values
  ('00000000-0000-0000-0000-00000000c0b1', '00000000-0000-0000-0000-00000000c001', 'L1', 'hwayej', 'live'),
  ('00000000-0000-0000-0000-00000000c0b2', '00000000-0000-0000-0000-00000000c001', 'L2', 'hwayej', 'live');

create function pg_temp.expect_rule(p_sql text, p_code text) returns void language plpgsql as $$
begin
  execute p_sql;
  raise exception 'expected % from %', p_code, p_sql;
exception when sqlstate 'P0001' then
  if sqlerrm <> p_code then raise exception 'expected % got % from %', p_code, sqlerrm, p_sql; end if;
end $$;

create function pg_temp.deliver(p_order uuid) returns void language plpgsql as $$
declare s uuid := '00000000-0000-0000-0000-00000000c001';
begin
  perform public.confirm_order(p_order, s);
  perform public.advance_order(p_order, s, 'preparing');
  perform public.advance_order(p_order, s, 'ready');
  perform public.advance_order(p_order, s, 'shipped');
  perform public.advance_order(p_order, s, 'delivered', null,
    (select total_millimes from public.order_summaries where id = p_order), 'courier');
end $$;

do $$
declare
  s uuid := '00000000-0000-0000-0000-00000000c001';
  other uuid := '00000000-0000-0000-0000-00000000c003';
  b uuid := '00000000-0000-0000-0000-00000000c002';
  addr uuid := '00000000-0000-0000-0000-00000000c0d1';
  cheap uuid;
  dear uuid;
  r public.settlements;
begin
  -- Below the threshold: the fee; from 50 DT: free.
  perform public.buy_now(gen_random_uuid(), '00000000-0000-0000-0000-00000000c0b1', '00000000-0000-0000-0000-00000000c0a1', b);
  perform public.buy_now(gen_random_uuid(), '00000000-0000-0000-0000-00000000c0b2', '00000000-0000-0000-0000-00000000c0a2', b);
  select id into cheap from public.orders where live_id = '00000000-0000-0000-0000-00000000c0b1';
  select id into dear from public.orders where live_id = '00000000-0000-0000-0000-00000000c0b2';
  if (public.checkout_order(cheap, b, addr)).delivery_fee_millimes <> 8000 then raise exception 'fee missing'; end if;
  if (public.checkout_order(dear, b, addr)).delivery_fee_millimes <> 0 then raise exception 'not free'; end if;

  -- Shipment details, by the seller, while the order is under way.
  perform pg_temp.expect_rule(format('select public.set_shipment(%L, %L, %L, %L, 1)', cheap, s, 'Aramex', 'TN1'), 'wrongOrderStatus');
  perform public.confirm_order(cheap, s);
  perform pg_temp.expect_rule(format('select public.set_shipment(%L, %L, %L, %L, 1)', cheap, other, 'Aramex', 'TN1'), 'notOwner');
  perform pg_temp.expect_rule(format('select public.set_shipment(%L, %L, %L, %L, 11)', cheap, s, 'Aramex', 'TN1'), 'invalidShipment');
  perform public.set_shipment(cheap, s, ' Aramex ', 'TN123', 2);
  if (select carrier || '/' || tracking_number || '/' || package_count from public.orders where id = cheap) <> 'Aramex/TN123/2' then
    raise exception 'shipment not saved';
  end if;
  perform public.advance_order(cheap, s, 'preparing');
  perform public.advance_order(cheap, s, 'ready');
  perform public.advance_order(cheap, s, 'shipped');
  perform public.advance_order(cheap, s, 'delivered', null, 28000, 'courier');
  perform pg_temp.deliver(dear);

  -- Both await settlement; one settlement records both.
  perform pg_temp.expect_rule(format('select public.record_settlement(%L, %L, null)', other, array[cheap, dear]), 'notOwner');
  perform pg_temp.expect_rule(format('select public.record_settlement(%L, %L, null)', s, '{}'::uuid[]), 'notFound');
  r := public.record_settlement(s, array[cheap, dear, cheap], 'Virement 12/12');
  if r.amount_millimes <> 88000 or r.order_count <> 2 or r.reference <> 'Virement 12/12' then
    raise exception 'settlement: % %', r.amount_millimes, r.order_count;
  end if;
  if exists (select 1 from public.orders where id in (cheap, dear)
             and (settlement_status <> 'settled' or settlement_id <> r.id)) then
    raise exception 'orders not settled';
  end if;
  perform pg_temp.expect_rule(format('select public.record_settlement(%L, %L, null)', s, array[cheap]), 'wrongOrderStatus');
end $$;

-- Only the seller reads their settlements.
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000c002', true);
do $$ begin
  if (select count(*) from public.settlements) <> 0 then raise exception 'buyer sees settlements'; end if;
end $$;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000c001', true);
do $$ begin
  if (select count(*) from public.settlements) <> 1 then raise exception 'seller lost settlement'; end if;
end $$;
reset role;
rollback;
