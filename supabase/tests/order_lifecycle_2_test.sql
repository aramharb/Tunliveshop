-- P2-01: each step only from the right status; cash and settlement apart.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000e001'), ('00000000-0000-0000-0000-00000000e002');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000e001', 'Seller', true),
  ('00000000-0000-0000-0000-00000000e002', 'B1', false);
insert into public.addresses (id, user_id, recipient_name, phone, governorate, delegation, street)
values ('00000000-0000-0000-0000-00000000e0d1', '00000000-0000-0000-0000-00000000e002', 'Yassine', '+21622123456', 'ariana', 'Ariana Ville', 'Nahj 12');
insert into public.items (id, seller_id, title, category, price_millimes, stock, status, selling_method)
values
  ('00000000-0000-0000-0000-00000000e0a1', '00000000-0000-0000-0000-00000000e001', 'A', 'hwayej', 30000, 3, 'active', 'fixed_price'),
  ('00000000-0000-0000-0000-00000000e0a2', '00000000-0000-0000-0000-00000000e001', 'B', 'hwayej', 10000, 3, 'active', 'fixed_price');
insert into public.lives (id, seller_id, title, category, status) values
  ('00000000-0000-0000-0000-00000000e0b1', '00000000-0000-0000-0000-00000000e001', 'L1', 'hwayej', 'live'),
  ('00000000-0000-0000-0000-00000000e0b2', '00000000-0000-0000-0000-00000000e001', 'L2', 'hwayej', 'live');

create function pg_temp.expect_rule(p_sql text, p_code text) returns void language plpgsql as $$
begin
  execute p_sql;
  raise exception 'expected % from %', p_code, p_sql;
exception when sqlstate 'P0001' then
  if sqlerrm <> p_code then raise exception 'expected % got % from %', p_code, sqlerrm, p_sql; end if;
end $$;

do $$
declare
  s uuid := '00000000-0000-0000-0000-00000000e001';
  b uuid := '00000000-0000-0000-0000-00000000e002';
  addr uuid := '00000000-0000-0000-0000-00000000e0d1';
  a1 uuid := '00000000-0000-0000-0000-00000000e0a1';
  a2 uuid := '00000000-0000-0000-0000-00000000e0a2';
  o1 uuid;
  o2 uuid;
  p1 uuid;
  v public.order_summaries;
begin
  -- Order 1: one product, all the way to completed with the courier's cash.
  p1 := gen_random_uuid();
  perform public.buy_now(p1, '00000000-0000-0000-0000-00000000e0b1', a1, b);
  select id into o1 from public.orders where live_id = '00000000-0000-0000-0000-00000000e0b1';
  perform public.checkout_order(o1, b, addr);
  perform pg_temp.expect_rule(format('select public.advance_order(%L, %L, %L)', o1, s, 'preparing'), 'wrongOrderStatus');
  perform public.confirm_order(o1, s);
  select * into v from public.order_summaries where id = o1;
  if v.cash_status <> 'expected' or v.settlement_status <> 'none' then
    raise exception 'confirmed cash: % %', v.cash_status, v.settlement_status;
  end if;

  -- Skipping steps is refused; so is someone else.
  perform pg_temp.expect_rule(format('select public.advance_order(%L, %L, %L)', o1, s, 'shipped'), 'wrongOrderStatus');
  perform pg_temp.expect_rule(format('select public.advance_order(%L, %L, %L)', o1, b, 'preparing'), 'notOwner');
  perform public.advance_order(o1, s, 'preparing');
  -- A product being prepared cannot be passed on.
  perform pg_temp.expect_rule(format('select public.pass_to_next(%L, %L)', p1, s), 'wrongOrderStatus');
  perform public.advance_order(o1, s, 'ready');
  perform public.advance_order(o1, s, 'shipped');
  -- Too late to cancel once shipped.
  perform pg_temp.expect_rule(format('select public.cancel_order(%L, %L, %L)', o1, s, 'changed my mind'), 'wrongOrderStatus');
  perform public.advance_order(o1, s, 'out_for_delivery');
  -- A failed attempt needs a reason, then a new attempt.
  perform pg_temp.expect_rule(format('select public.advance_order(%L, %L, %L)', o1, s, 'delivery_failed'), 'invalidReason');
  perform public.advance_order(o1, s, 'delivery_failed', 'Ma jawebch');
  perform public.advance_order(o1, s, 'out_for_delivery');
  -- Delivered needs the cash amount and who took it.
  perform pg_temp.expect_rule(format('select public.advance_order(%L, %L, %L)', o1, s, 'delivered'), 'invalidCash');
  perform public.advance_order(o1, s, 'delivered', null, 37000, 'courier');
  select * into v from public.order_summaries where id = o1;
  if v.status <> 'delivered' or v.cash_status <> 'collected' or v.cash_collected_millimes <> 37000
     or v.settlement_status <> 'awaiting' or v.settled_at is not null then
    raise exception 'delivered: % % % %', v.status, v.cash_status, v.cash_collected_millimes, v.settlement_status;
  end if;
  -- Only the buyer confirms receipt; then the seller settles with the courier.
  perform pg_temp.expect_rule(format('select public.confirm_receipt(%L, %L)', o1, s), 'notFound');
  perform public.confirm_receipt(o1, b);
  perform pg_temp.expect_rule(format('select public.confirm_receipt(%L, %L)', o1, b), 'wrongOrderStatus');
  perform public.settle_order(o1, s);
  perform pg_temp.expect_rule(format('select public.settle_order(%L, %L)', o1, s), 'wrongOrderStatus');
  select * into v from public.order_summaries where id = o1;
  if v.status <> 'completed' or v.closed_at is null or v.settlement_status <> 'settled' then
    raise exception 'completed: % %', v.status, v.settlement_status;
  end if;
  if (select string_agg(status::text, ',' order by id) from public.order_events where order_id = o1)
     <> 'open,awaiting_seller,confirmed,preparing,ready,shipped,out_for_delivery,delivery_failed,out_for_delivery,delivered,completed' then
    raise exception 'history: %', (select string_agg(status::text, ',' order by id) from public.order_events where order_id = o1);
  end if;
  if (select note from public.order_events where order_id = o1 and status = 'delivery_failed') <> 'Ma jawebch'
     or (select actor_id from public.order_events where order_id = o1 and status = 'completed') <> b
     or (select actor_id from public.order_events where order_id = o1 and status = 'preparing') <> s then
    raise exception 'history notes or actors wrong';
  end if;

  -- Order 2: refused, back to the seller, products restocked.
  perform public.buy_now(gen_random_uuid(), '00000000-0000-0000-0000-00000000e0b2', a1, b);
  perform public.buy_now(gen_random_uuid(), '00000000-0000-0000-0000-00000000e0b2', a2, b);
  select id into o2 from public.orders where live_id = '00000000-0000-0000-0000-00000000e0b2';
  perform public.checkout_order(o2, b, addr);
  perform public.confirm_order(o2, s);
  perform public.advance_order(o2, s, 'preparing');
  perform public.advance_order(o2, s, 'ready');
  perform public.advance_order(o2, s, 'shipped');
  perform public.advance_order(o2, s, 'refused', 'Rfadh el colis');
  select * into v from public.order_summaries where id = o2;
  if v.cash_status <> 'not_collected' or v.status_note <> 'Rfadh el colis' then
    raise exception 'refused: % %', v.cash_status, v.status_note;
  end if;
  perform pg_temp.expect_rule(format('select public.advance_order(%L, %L, %L)', o2, s, 'delivered'), 'wrongOrderStatus');
  perform public.advance_order(o2, s, 'returning');
  perform public.advance_order(o2, s, 'returned', null, null, null, true);
  select * into v from public.order_summaries where id = o2;
  if v.status <> 'returned' or v.closed_at is null then raise exception 'returned: %', v.status; end if;
  -- a1: 3 - 1 (order 1) - 1 (order 2) + 1 restocked = 2; a2: 3 - 1 + 1 = 3.
  if (select stock from public.items where id = a1) <> 2 or (select stock from public.items where id = a2) <> 3 then
    raise exception 'restock wrong';
  end if;
  perform pg_temp.expect_rule(format('select public.advance_order(%L, %L, %L)', o2, s, 'returned'), 'wrongOrderStatus');

  -- Auto-complete after 7 days; the seller's own cash is settled at once.
  delete from public.order_events;
  update public.orders set status = 'out_for_delivery' where id = o1; -- reuse o1 as a fresh delivery
  perform set_config('fripi.actor', '', true);
  update public.orders set completed_at = null, closed_at = null, cash_status = 'expected',
    cash_collected_millimes = null, cash_collected_by = null, settlement_status = 'none',
    settled_at = null, delivered_at = null where id = o1;
  perform public.advance_order(o1, s, 'delivered', null, 37000, 'seller');
  select * into v from public.order_summaries where id = o1;
  if v.settlement_status <> 'settled' or v.settled_at is null then raise exception 'seller cash not settled'; end if;
  if public.complete_delivered_orders() <> 0 then raise exception 'completed too early'; end if;
  update public.orders set delivered_at = now() - interval '8 days' where id = o1;
  perform public.order_housekeeping();
  if (select status from public.orders where id = o1) <> 'completed' then raise exception 'not auto-completed'; end if;
end $$;

-- The history is readable by the order's buyer and seller only, and never writable.
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000e002', true);
do $$ begin
  if (select count(*) from public.order_events) = 0 then raise exception 'buyer sees no history'; end if;
end $$;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f00f', true);
do $$ begin
  if (select count(*) from public.order_events) <> 0 then raise exception 'stranger sees history'; end if;
end $$;
do $$ begin
  insert into public.order_events (order_id, status) select id, 'completed' from public.orders limit 1;
  raise exception 'history writable';
exception when insufficient_privilege then null;
end $$;
reset role;
rollback;
