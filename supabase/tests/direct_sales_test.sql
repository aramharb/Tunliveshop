-- ADR 0021: buying and price offers outside a live.
begin;
create function pg_temp.id(n text) returns uuid language sql immutable as $$
  select ('00000000-0000-0000-0000-00000000' || n)::uuid
$$;
create function pg_temp.expect_rule(p_sql text, p_code text) returns void language plpgsql as $$
begin
  execute p_sql;
  raise exception 'expected %', p_code;
exception when sqlstate 'P0001' then
  if sqlerrm <> p_code then raise exception 'expected %, got % for %', p_code, sqlerrm, p_sql; end if;
end;
$$;
create function pg_temp.ok(p boolean, p_what text) returns void language plpgsql as $$
begin
  if p is not true then raise exception 'failed: %', p_what; end if;
end;
$$;

-- d1 seller, d2..d6 buyers, d7 second seller.
insert into auth.users (id) select pg_temp.id('ed0' || n) from generate_series(1, 7) n;
insert into public.profiles (id, display_name, is_seller, created_at)
select pg_temp.id('ed0' || n), 'P' || n, n in (1, 7), now() - interval '1 year'
from generate_series(1, 7) n;
insert into public.shops (seller_id, name, default_delivery_fee_millimes, confirm_window_hours)
values (pg_temp.id('ed01'), 'Fripe', 7000, 24), (pg_temp.id('ed07'), 'Fripe 7', 7000, 24);
insert into public.addresses (id, user_id, recipient_name, phone, governorate, delegation, street)
select pg_temp.id('ed1' || n), pg_temp.id('ed0' || n), 'P' || n, '+2162212345' || n, 'ariana', 'Ariana Ville', 'Nahj ' || n
from generate_series(2, 6) n;
insert into public.items (id, seller_id, title, category, price_millimes, stock, status, selling_method, live_only)
select pg_temp.id(v.n), pg_temp.id('ed01'), v.t, 'hwayej', v.p, v.s, v.st::public.item_status,
       v.m::public.selling_method, v.lo
from (values
  ('eda1', 'Veste', 40000, 3, 'active', 'fixed_price', false),
  ('eda2', 'Sac', 20000, 1, 'active', 'auction', false),
  ('eda3', 'Jean', 30000, 1, 'active', 'fixed_price', false),
  ('eda4', 'Robe', 30000, 5, 'active', 'fixed_price', true),
  ('eda5', 'Pull', 30000, 5, 'draft', 'fixed_price', false),
  ('eda6', 'Jupe', 30000, 5, 'inactive', 'fixed_price', false),
  ('eda7', 'Chemise', 20000, 50, 'active', 'fixed_price', false),
  ('eda8', 'Bonnet', 10000, 50, 'active', 'fixed_price', false)
) v(n, t, p, s, st, m, lo);

create function pg_temp.buy(p_id uuid, p_buyer text, p_item text, p_price integer,
  p_total integer, p_code text default null) returns text language sql as $$
  select format('select public.buy_direct(%L, %L, %L, %L, %s, %s, %L)', p_id,
    pg_temp.id('ed0' || p_buyer), pg_temp.id(p_item), pg_temp.id('ed1' || p_buyer), p_price, p_total, p_code)
$$;
create function pg_temp.stock(p_item text) returns integer language sql as $$
  select stock from public.items where id = pg_temp.id(p_item)
$$;
create function pg_temp.notes(p_user text, p_kind text) returns integer language sql as $$
  select count(*)::integer from public.notifications
  where user_id = pg_temp.id('ed0' || p_user) and kind::text = p_kind
$$;

-- 1, 2, 3, 4: buying.
do $$
declare
  s uuid := pg_temp.id('ed01'); b uuid := pg_temp.id('ed02');
  o public.orders; o2 public.orders; p public.purchases;
begin
  o := public.buy_direct(pg_temp.id('edc1'), b, pg_temp.id('eda1'), pg_temp.id('ed12'), 40000, 47000);
  select * into p from public.purchases where id = pg_temp.id('edc1');
  perform pg_temp.ok(o.live_id is null and o.status = 'awaiting_seller' and o.buyer_id = b
    and o.seller_id = s and o.delivery_fee_millimes = 7000, 'order');
  perform pg_temp.ok((select total_millimes from public.order_summaries where id = o.id) = 47000, 'total');
  perform pg_temp.ok(p.live_id is null and p.position = 1 and p.status = 'reserved'
    and p.order_id = o.id and p.price_millimes = 40000, 'purchase');
  perform pg_temp.ok(pg_temp.stock('eda1') = 2, 'stock minus 1');
  perform pg_temp.ok(not exists (select 1 from public.live_messages where author_id = b), 'no chat line');
  perform pg_temp.ok((select count(*) from public.notifications where user_id = s) = 1
    and pg_temp.notes('1', 'order_update') = 1, 'one notification to the seller');
  perform pg_temp.ok((select data->>'order_id' = o.id::text and not data ? 'live_id'
    from public.notifications where user_id = b and kind = 'purchase_confirmed'), 'buyer told');
  perform pg_temp.ok((select confirm_by from public.order_summaries where id = o.id) is null, 'no deadline');

  -- A double tap or a lost answer.
  o2 := public.buy_direct(pg_temp.id('edc1'), b, pg_temp.id('eda1'), pg_temp.id('ed12'), 40000, 47000);
  perform pg_temp.ok(o2.id = o.id and pg_temp.stock('eda1') = 2
    and (select count(*) from public.purchases where buyer_id = b) = 1
    and (select count(*) from public.orders where buyer_id = b) = 1, 'retry');
  perform pg_temp.expect_rule(pg_temp.buy(pg_temp.id('edc1'), '3', 'eda1', 40000, 47000), 'notOwner');

  -- One at a time until the seller confirms.
  perform pg_temp.expect_rule(pg_temp.buy(gen_random_uuid(), '2', 'eda1', 40000, 47000), 'alreadyOrdered');
  perform public.confirm_order(o.id, s);
  o2 := public.buy_direct(pg_temp.id('edc2'), b, pg_temp.id('eda1'), pg_temp.id('ed12'), 40000, 47000);
  perform pg_temp.ok(o2.id <> o.id and pg_temp.stock('eda1') = 1, 'again after confirmation');
  -- Same address, not left yet: it travels in the first package.
  perform pg_temp.ok(o2.package_lead_id = o.id and o2.delivery_fee_millimes = 0, 'joins direct package');

  -- The last piece.
  perform public.buy_direct(gen_random_uuid(), b, pg_temp.id('eda3'), pg_temp.id('ed12'), 30000, 37000);
  perform pg_temp.expect_rule(pg_temp.buy(gen_random_uuid(), '3', 'eda3', 30000, 37000), 'soldOut');
  perform pg_temp.ok(pg_temp.stock('eda3') = 0
    and not exists (select 1 from public.purchases where status = 'backup' and seller_id = s), 'no line');
  begin
    insert into public.purchases (id, live_id, item_id, buyer_id, seller_id, price_millimes, position, status)
    values (gen_random_uuid(), null, pg_temp.id('eda1'), pg_temp.id('ed03'), s, 40000, 1, 'backup');
    raise exception 'stored a direct backup';
  exception when check_violation then null;
  end;

  -- 14: a direct purchase is cancelled with its order, never passed on.
  perform pg_temp.expect_rule(format('select public.pass_to_next(%L, %L)', pg_temp.id('edc2'), s), 'lastLine');
  perform pg_temp.expect_rule(format('select public.cancel_order_line(%L, %L, %L, %L)',
    o2.id, pg_temp.id('edc2'), s, 'mouch mawjoud'), 'lastLine');
  perform public.cancel_order(o2.id, s, 'mouch mawjoud');
  perform pg_temp.ok(pg_temp.stock('eda1') = 2 and (select status from public.purchases
    where id = pg_temp.id('edc2')) = 'released', 'cancel returns the stock');
end $$;

-- 5, 6, 7: refusals leave nothing behind.
do $$
declare
  s uuid := pg_temp.id('ed01'); b uuid := pg_temp.id('ed03');
  v_orders integer := (select count(*) from public.orders);
  v_stock integer := pg_temp.stock('eda1');
  i text;
begin
  insert into public.blocks (blocker_id, blocked_id) values (b, s);
  perform pg_temp.expect_rule(pg_temp.buy(gen_random_uuid(), '3', 'eda1', 40000, 47000), 'blocked');
  perform pg_temp.expect_rule(format('select public.make_direct_offer(gen_random_uuid(), %L, %L, 30000, 40000)', b, pg_temp.id('eda1')), 'blocked');
  delete from public.blocks;
  insert into public.blocks (blocker_id, blocked_id) values (s, b);
  perform pg_temp.expect_rule(pg_temp.buy(gen_random_uuid(), '3', 'eda1', 40000, 47000), 'blocked');
  delete from public.blocks;

  perform pg_temp.expect_rule(format('select public.buy_direct(gen_random_uuid(), %L, %L, %L, 40000, 47000)',
    s, pg_temp.id('eda1'), pg_temp.id('ed12')), 'notForSale');
  perform pg_temp.expect_rule(format('select public.make_direct_offer(gen_random_uuid(), %L, %L, 30000, 40000)', s, pg_temp.id('eda1')), 'notForSale');
  foreach i in array array['eda2', 'eda4', 'eda5', 'eda6'] loop
    perform pg_temp.expect_rule(pg_temp.buy(gen_random_uuid(), '3', i, 30000, 99000), 'notForSale');
  end loop;
  perform pg_temp.expect_rule(format('select public.make_direct_offer(gen_random_uuid(), %L, %L, 15000, 20000)', b, pg_temp.id('eda2')), 'notForSale');
  insert into public.account_freezes (user_id) values (s);
  perform pg_temp.expect_rule(pg_temp.buy(gen_random_uuid(), '3', 'eda1', 40000, 47000), 'notForSale');
  delete from public.account_freezes;
  insert into public.account_freezes (user_id) values (b);
  perform pg_temp.expect_rule(pg_temp.buy(gen_random_uuid(), '3', 'eda1', 40000, 47000), 'accountFrozen');
  delete from public.account_freezes;
  update public.profiles set is_seller = false where id = s;
  perform pg_temp.expect_rule(pg_temp.buy(gen_random_uuid(), '3', 'eda1', 40000, 47000), 'notForSale');
  update public.profiles set is_seller = true where id = s;
  -- Switched off, their items left the lists (ADR 0022): put them back.
  update public.items set status = 'active'
  where id = any (array[pg_temp.id('eda1'), pg_temp.id('eda2'), pg_temp.id('eda3'),
                        pg_temp.id('eda4'), pg_temp.id('eda7'), pg_temp.id('eda8')]);

  perform pg_temp.expect_rule(pg_temp.buy(gen_random_uuid(), '3', 'eda1', 39000, 47000), 'priceChanged');
  perform pg_temp.expect_rule(pg_temp.buy(gen_random_uuid(), '3', 'eda1', 41000, 48000), 'priceChanged');
  update public.shops set default_delivery_fee_millimes = 8000 where seller_id = s;
  perform pg_temp.expect_rule(pg_temp.buy(gen_random_uuid(), '3', 'eda1', 40000, 47000), 'priceChanged');
  update public.shops set default_delivery_fee_millimes = 7000 where seller_id = s;
  perform pg_temp.expect_rule(format('select public.buy_direct(gen_random_uuid(), %L, %L, %L, 40000, 47000)',
    b, pg_temp.id('eda1'), pg_temp.id('ed12')), 'notFound');
  perform pg_temp.expect_rule(pg_temp.buy(gen_random_uuid(), '3', 'eda1', 40000, 47000, 'NOPE'), 'couponNotValid');
  perform pg_temp.ok(pg_temp.stock('eda1') = v_stock
    and (select count(*) from public.orders) = v_orders, 'nothing held after a refusal');
end $$;

-- 8: coupon, free delivery, joining a live order's package.
do $$
declare
  s uuid := pg_temp.id('ed01'); b uuid := pg_temp.id('ed03');
  o public.orders; v_lead uuid; l uuid := pg_temp.id('edb1');
begin
  perform public.create_coupon(gen_random_uuid(), s, 'KHAMSA', 'amount', 5000, 0, null, true, false, 7);
  perform pg_temp.ok(public.preview_coupon_direct(b, pg_temp.id('eda1'), 'khamsa') = 5000, 'preview');
  perform pg_temp.expect_rule(format('select public.preview_coupon_direct(%L, %L, %L)',
    b, pg_temp.id('eda1'), 'NOPE'), 'couponNotValid');
  o := public.buy_direct(gen_random_uuid(), b, pg_temp.id('eda1'), pg_temp.id('ed13'), 40000, 42000, 'khamsa');
  perform pg_temp.ok((select discount_millimes = 5000 and total_millimes = 42000
    from public.order_summaries where id = o.id), 'coupon used');
  perform pg_temp.expect_rule(format('select public.preview_coupon_direct(%L, %L, %L)',
    b, pg_temp.id('eda7'), 'khamsa'), 'couponUsedUp');

  update public.shops set free_delivery_from_millimes = 20000 where seller_id = s;
  o := public.buy_direct(gen_random_uuid(), pg_temp.id('ed06'), pg_temp.id('eda7'), pg_temp.id('ed16'), 20000, 20000);
  perform pg_temp.ok(o.delivery_fee_millimes = 0 and o.package_lead_id is null, 'free delivery');
  update public.shops set free_delivery_from_millimes = null where seller_id = s;

  -- 10 (live on air): allowed, and it does not join the live's order.
  insert into public.lives (id, seller_id, title, category, status) values (l, s, 'L', 'women', 'live');
  perform public.buy_now(gen_random_uuid(), l, pg_temp.id('eda7'), pg_temp.id('ed04'));
  select id into v_lead from public.orders where live_id = l;
  perform public.checkout_order(v_lead, pg_temp.id('ed04'), pg_temp.id('ed14'));
  o := public.buy_direct(gen_random_uuid(), pg_temp.id('ed04'), pg_temp.id('eda8'), pg_temp.id('ed14'), 10000, 17000);
  perform pg_temp.ok(o.id <> v_lead and o.package_lead_id = v_lead and o.delivery_fee_millimes = 0,
    'travels with the live order');
  -- Held in the live: not again from the shop.
  perform pg_temp.expect_rule(pg_temp.buy(gen_random_uuid(), '4', 'eda7', 20000, 27000), 'alreadyOrdered');
end $$;

-- 9, 10: limits and flash sale.
do $$
declare
  s uuid := pg_temp.id('ed01'); l uuid := pg_temp.id('edb1'); b uuid := pg_temp.id('ed05');
  f uuid := gen_random_uuid(); x public.price_offers;
begin
  update public.trust_settings set max_open_reservations = 1;
  perform public.buy_direct(gen_random_uuid(), b, pg_temp.id('eda8'), pg_temp.id('ed15'), 10000, 17000);
  perform pg_temp.expect_rule(pg_temp.buy(gen_random_uuid(), '5', 'eda7', 20000, 27000), 'reservationLimit');
  update public.trust_settings set max_open_reservations = 10;
  update public.rate_hits set hits = 20 where user_id = b and action = 'purchase';
  perform pg_temp.expect_rule(pg_temp.buy(gen_random_uuid(), '5', 'eda7', 20000, 27000), 'tooManyRequests');
  delete from public.rate_hits;

  x := public.make_direct_offer(gen_random_uuid(), b, pg_temp.id('eda7'), 15000, 20000);
  perform public.start_flash_sale(f, s, l, pg_temp.id('eda7'), 'percent', 10, 5, 10);
  perform pg_temp.expect_rule(pg_temp.buy(gen_random_uuid(), '5', 'eda7', 20000, 27000), 'flashSaleRunning');
  perform pg_temp.expect_rule(format('select public.make_direct_offer(gen_random_uuid(), %L, %L, 15000, 20000)',
    pg_temp.id('ed06'), pg_temp.id('eda7')), 'flashSaleRunning');
  perform pg_temp.expect_rule(format('select public.answer_offer(%L, %L, %L)', x.id, s, 'accept'), 'flashSaleRunning');
  perform pg_temp.ok((select status from public.price_offers where id = x.id) = 'pending', 'offer stays open');
  update public.flash_sales set ended_at = now() where id = f;
  perform public.answer_offer(x.id, b, 'withdraw');
  perform public.buy_direct(gen_random_uuid(), b, pg_temp.id('eda7'), pg_temp.id('ed15'), 20000, 27000);
end $$;

-- 11: making an offer.
do $$
declare
  s uuid := pg_temp.id('ed01'); b uuid := pg_temp.id('ed06'); veste uuid := pg_temp.id('eda1');
  x public.price_offers; y public.price_offers; m public.messages; c public.conversations;
  n integer; v uuid;
begin
  delete from public.notifications;
  delete from public.rate_hits;
  update public.items set stock = 5 where id = veste;
  perform pg_temp.expect_rule(format('select public.make_direct_offer(gen_random_uuid(), %L, %L, 19999, 40000)', b, veste), 'invalidOffer');
  perform pg_temp.expect_rule(format('select public.make_direct_offer(gen_random_uuid(), %L, %L, 40000, 40000)', b, veste), 'invalidOffer');
  perform pg_temp.expect_rule(format('select public.make_direct_offer(gen_random_uuid(), %L, %L, 30000, 39000)', b, veste), 'priceChanged');
  x := public.make_direct_offer(pg_temp.id('ede1'), b, veste, 30500, 40000);
  select * into m from public.messages where id = x.id;
  select * into c from public.conversations where id = m.conversation_id;
  perform pg_temp.ok(x.live_id is null and x.status = 'pending' and m.offer_id = x.id
    and m.offer_event = 'made' and m.sender_id = b and m.body = '30.500 DT', 'message made');
  perform pg_temp.ok(c.buyer_id = b and c.seller_id = s and c.buyer_read_at is not null
    and c.seller_read_at is null, 'conversation');
  perform pg_temp.ok((select count(*) from public.notifications) = 1 and (select data->>'from_id' = b::text
    and data->>'conversation_id' = c.id::text and not data ? 'live_id' from public.notifications
    where user_id = s and kind = 'offer_received'), 'exactly one notification');
  y := public.make_direct_offer(x.id, b, veste, 35000, 40000);
  perform pg_temp.ok(y.amount_millimes = 30500 and (select count(*) from public.messages where conversation_id = c.id) = 1, 'retry');
  perform pg_temp.expect_rule(format('select public.make_direct_offer(%L, %L, %L, 30000, 40000)', x.id, pg_temp.id('ed05'), veste), 'notOwner');
  perform pg_temp.expect_rule(format('select public.make_direct_offer(gen_random_uuid(), %L, %L, 31000, 40000)', b, veste), 'offerAlreadyOpen');

  -- An expired one gets offerClosed (12) and gives way to a new one.
  update public.price_offers set expires_at = now() - interval '1 second' where id = x.id;
  perform pg_temp.expect_rule(format('select public.answer_offer(%L, %L, %L)', x.id, s, 'accept'), 'offerClosed');
  y := public.make_direct_offer(gen_random_uuid(), b, veste, 31000, 40000);
  perform pg_temp.ok((select status from public.price_offers where id = x.id) = 'withdrawn'
    and y.status = 'pending', 'expired one replaced');

  -- The 11th open offer.
  for n in 1..9 loop
    v := gen_random_uuid();
    insert into public.items (id, seller_id, title, category, price_millimes, stock, status)
    values (v, s, 'X' || n, 'hwayej', 10000, 1, 'active');
    delete from public.rate_hits;
    perform public.make_direct_offer(gen_random_uuid(), b, v, 6000, 10000);
  end loop;
  delete from public.rate_hits;
  perform pg_temp.expect_rule(format('select public.make_direct_offer(gen_random_uuid(), %L, %L, 6000, 10000)', b, pg_temp.id('eda8')), 'limitReached');
  update public.price_offers set status = 'withdrawn' where buyer_id = b;
end $$;

-- 12, 13: answers, and the hold of an accepted offer.
do $$
declare
  s uuid := pg_temp.id('ed01'); b uuid := pg_temp.id('ed06'); veste uuid := pg_temp.id('eda1');
  x public.price_offers; o public.orders; v_stock integer; v_messages integer;
  r public.order_summaries; n integer;
begin
  delete from public.rate_hits; delete from public.notifications;
  v_stock := pg_temp.stock('eda1');
  -- Accepted by the seller, twice: one hold.
  x := public.make_direct_offer(gen_random_uuid(), b, veste, 30000, 40000);
  perform pg_temp.expect_rule(format('select public.answer_offer(%L, %L, %L)', x.id, b, 'accept'), 'offerClosed');
  perform pg_temp.expect_rule(format('select public.answer_offer(%L, %L, %L)', x.id, pg_temp.id('ed02'), 'reject'), 'notFound');
  x := public.answer_offer(x.id, s, 'accept');
  perform public.answer_offer(x.id, s, 'accept');
  select * into o from public.orders where id = (select order_id from public.purchases where id = x.purchase_id);
  perform pg_temp.ok(x.status = 'accepted' and o.status = 'open' and o.live_id is null
    and pg_temp.stock('eda1') = v_stock - 1, 'held once');
  perform pg_temp.ok((select count(*) from public.messages where offer_id = x.id) = 2, 'two lines');
  perform pg_temp.ok(pg_temp.notes('6', 'offer_answered') = 1 and pg_temp.notes('6', 'purchase_confirmed') = 0
    and (select data->>'order_id' = o.id::text and data->>'from_id' = s::text from public.notifications
      where user_id = b and kind = 'offer_answered'), 'one answer, with the order');
  perform pg_temp.ok((select confirm_by from public.order_summaries where id = o.id)
    = o.created_at + interval '24 hours', 'window from acceptance');
  -- Before the window: held. After it: back to stock, one unconfirmed order.
  perform pg_temp.ok(public.expire_orders() = 0, 'still held');
  update public.orders set created_at = now() - interval '25 hours' where id = o.id;
  perform pg_temp.ok(public.expire_orders() = 1, 'expired');
  perform pg_temp.ok(pg_temp.stock('eda1') = v_stock
    and (select status from public.orders where id = o.id) = 'expired'
    and (select unconfirmed from public.buyer_history(b)) = 1, 'expired hold');

  -- Counter, then the buyer accepts and confirms at that price.
  x := public.make_direct_offer(gen_random_uuid(), b, veste, 30000, 40000);
  perform pg_temp.expect_rule(format('select public.answer_offer(%L, %L, %L, 30000)', x.id, s, 'counter'), 'invalidOffer');
  x := public.answer_offer(x.id, s, 'counter', 35000);
  perform public.answer_offer(x.id, s, 'counter', 35000);
  perform pg_temp.expect_rule(format('select public.answer_offer(%L, %L, %L, 36000)', x.id, s, 'counter'), 'offerClosed');
  x := public.answer_offer(x.id, b, 'accept');
  select * into o from public.orders where id = (select order_id from public.purchases where id = x.purchase_id);
  r := public.checkout_order(o.id, b, pg_temp.id('ed16'));
  perform pg_temp.ok(r.subtotal_millimes = 35000 and r.status = 'awaiting_seller', 'agreed price');
  perform pg_temp.ok((select count(*) from public.messages where offer_id = x.id) = 3
    and (select body from public.messages where offer_id = x.id and offer_event = 'accepted') = '35.000 DT', 'three lines');
  perform public.confirm_order(o.id, s);

  -- Counter, then refused; plain refusal; withdrawal (no notification).
  x := public.make_direct_offer(gen_random_uuid(), b, veste, 30000, 40000);
  perform public.answer_offer(x.id, s, 'counter', 35000);
  x := public.answer_offer(x.id, b, 'reject');
  perform pg_temp.ok(x.status = 'rejected', 'counter refused');
  delete from public.rate_hits;
  x := public.make_direct_offer(gen_random_uuid(), b, veste, 30000, 40000);
  x := public.answer_offer(x.id, s, 'reject');
  perform pg_temp.ok(x.status = 'rejected', 'refused');
  x := public.make_direct_offer(gen_random_uuid(), b, veste, 30000, 40000);
  n := (select count(*) from public.notifications);
  x := public.answer_offer(x.id, b, 'withdraw');
  perform pg_temp.ok(x.status = 'withdrawn' and (select count(*) from public.notifications) = n
    and exists (select 1 from public.messages where offer_id = x.id and offer_event = 'withdrawn'), 'withdrawn');

  -- Refused acceptances leave the offer open.
  x := public.make_direct_offer(gen_random_uuid(), b, veste, 30000, 40000);
  update public.items set price_millimes = 30000 where id = veste;
  perform pg_temp.expect_rule(format('select public.answer_offer(%L, %L, %L)', x.id, s, 'accept'), 'priceChanged');
  update public.items set price_millimes = 40000, stock = 0 where id = veste;
  perform pg_temp.expect_rule(format('select public.answer_offer(%L, %L, %L)', x.id, s, 'accept'), 'soldOut');
  update public.items set stock = 5 where id = veste;
  insert into public.blocks (blocker_id, blocked_id) values (b, s);
  perform pg_temp.expect_rule(format('select public.answer_offer(%L, %L, %L)', x.id, s, 'accept'), 'blocked');
  perform pg_temp.expect_rule(format('select public.answer_offer(%L, %L, %L, 35000)', x.id, s, 'counter'), 'blocked');
  n := (select count(*) from public.notifications);
  v_messages := (select count(*) from public.messages);
  x := public.answer_offer(x.id, s, 'reject');
  perform pg_temp.ok(x.status = 'rejected' and (select count(*) from public.notifications) = n
    and (select count(*) from public.messages) = v_messages, 'silent refusal after a block');
  delete from public.blocks;
end $$;

-- 15: the expiry job and frozen accounts, live and direct in one run.
do $$
declare
  s uuid := pg_temp.id('ed01'); b uuid := pg_temp.id('ed02'); b2 uuid := pg_temp.id('ed03');
  l uuid := pg_temp.id('edb1'); x public.price_offers; y public.price_offers;
  v_stock integer; v_live uuid;
begin
  delete from public.rate_hits;
  x := public.make_direct_offer(gen_random_uuid(), b, pg_temp.id('eda7'), 15000, 20000);
  x := public.answer_offer(x.id, s, 'accept');
  perform public.buy_now(gen_random_uuid(), l, pg_temp.id('eda8'), b);
  select id into v_live from public.orders where live_id = l and buyer_id = b;
  y := public.make_direct_offer(gen_random_uuid(), b2, pg_temp.id('eda7'), 15000, 20000);
  y := public.answer_offer(y.id, s, 'accept');
  update public.lives set status = 'ended', ended_at = now() - interval '3 days' where id = l;
  update public.orders set created_at = now() - interval '3 days' where status = 'open';
  insert into public.account_freezes (user_id) values (b);
  v_stock := pg_temp.stock('eda7') + pg_temp.stock('eda8');
  perform pg_temp.ok(public.expire_orders() = 1, 'only the other buyer''s order expires');
  perform pg_temp.ok((select count(*) from public.orders where buyer_id = b and status = 'open') = 2
    and (select bool_and(status = 'reserved') from public.purchases
         where order_id = v_live or id = x.purchase_id), 'frozen orders keep their products');
  perform pg_temp.ok((select status from public.purchases where id = y.purchase_id) = 'released'
    and pg_temp.stock('eda7') + pg_temp.stock('eda8') = v_stock + 1, 'the other one is released');
  delete from public.account_freezes;

  -- One order that fails does not stop the others.
  create function pg_temp.refuse() returns trigger language plpgsql as $f$
  begin raise exception 'refused'; end $f$;
  execute format('create trigger test_refuse before update on public.orders for each row
    when (old.id = %L) execute function pg_temp.refuse()', v_live);
  perform pg_temp.ok(public.expire_orders() = 1, 'one failure, the rest expires');
  perform pg_temp.ok((select status from public.orders where id = v_live) = 'open', 'the refused one stays');
  drop trigger test_refuse on public.orders;
end $$;

-- 17: deleting a product that only had offers keeps the messages.
do $$
declare x public.price_offers; v uuid := gen_random_uuid();
begin
  delete from public.rate_hits;
  insert into public.items (id, seller_id, title, category, price_millimes, stock, status)
  values (v, pg_temp.id('ed01'), 'Echarpe', 'hwayej', 10000, 1, 'active');
  x := public.make_direct_offer(pg_temp.id('ede9'), pg_temp.id('ed02'), v, 6000, 10000);
  delete from public.items where id = v;
  perform pg_temp.ok((select offer_id is null and offer_event = 'made' from public.messages
    where id = x.id) and not exists (select 1 from public.price_offers where id = x.id), 'messages kept');
end $$;

-- 16: who may call and read.
do $$
declare f text;
begin
  foreach f in array array[
    'buy_direct(uuid, uuid, uuid, uuid, integer, integer, text)',
    'make_direct_offer(uuid, uuid, uuid, integer, integer)',
    'preview_coupon_direct(uuid, uuid, text)',
    'check_direct_sale(public.items, uuid)',
    'hold_direct(uuid, public.items, uuid, integer, uuid)',
    'post_offer_message(public.price_offers, uuid, text, uuid)',
    'check_coupon_for(uuid, uuid, integer, text, uuid)'
  ] loop
    perform pg_temp.ok(not has_function_privilege('authenticated', 'public.' || f, 'execute')
      and not has_function_privilege('anon', 'public.' || f, 'execute'), f);
  end loop;
  perform pg_temp.ok(has_function_privilege('service_role', 'public.buy_direct(uuid, uuid, uuid, uuid, integer, integer, text)', 'execute')
    and has_function_privilege('service_role', 'public.make_direct_offer(uuid, uuid, uuid, integer, integer)', 'execute')
    and has_function_privilege('service_role', 'public.preview_coupon_direct(uuid, uuid, text)', 'execute'), 'service role');
end $$;
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000ed07', true);
do $$
begin
  if exists (select 1 from public.price_offers) or exists (select 1 from public.messages) then
    raise exception 'a third person reads offers or messages';
  end if;
end $$;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000ed06', true);
do $$
begin
  if not exists (select 1 from public.price_offers) or not exists (select 1 from public.messages where offer_id is not null) then
    raise exception 'the buyer reads their own offers';
  end if;
end $$;
rollback;
