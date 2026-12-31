-- ADR 0022 (scope 18.8): the mini boutique for buyers. The numbers are the
-- test groups of the ADR; the race of group 1 is in buyer_boutique_race.sh.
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
create function pg_temp.expect_denied(p_sql text) returns void language plpgsql as $$
begin
  execute p_sql;
  raise exception 'allowed: %', p_sql;
exception when insufficient_privilege then null;
end;
$$;
create function pg_temp.ok(p boolean, p_what text) returns void language plpgsql as $$
begin
  if p is not true then raise exception 'failed: %', p_what; end if;
end;
$$;
-- Signs in as a person of this file, or out (the server) with null.
create function pg_temp.sign_in(p_user text) returns void language sql as $$
  select set_config('request.jwt.claim.sub',
    coalesce(pg_temp.id(p_user)::text, ''), true)
$$;
create function pg_temp.on_sale(p_user text) returns integer language sql as $$
  select count(*)::integer from public.items
  where seller_id = pg_temp.id(p_user) and status = 'active' and stock > 0
$$;
create function pg_temp.status(p_item text) returns text language sql as $$
  select status::text from public.items where id = pg_temp.id(p_item)
$$;
create function pg_temp.add(p_item text, p_user text, p_category text default 'hwayej.robe',
  p_stock integer default 1, p_status text default 'active', p_governorate text default 'gabes')
returns text language sql as $$
  select format('insert into public.items (id, seller_id, title, category, price_millimes, stock,
      status, governorate) values (%L, %L, %L, %L, 20000, %s, %L, %L)',
    pg_temp.id(p_item), pg_temp.id(p_user), 'Zzbout ' || p_item, p_category, p_stock, p_status,
    p_governorate)
$$;
-- Orders of a buyer in one status, which is where the buyer score comes from.
create function pg_temp.give_orders(p_user text, p_status text, p_count integer default 1,
  p_checked_out boolean default true) returns void language sql as $$
  insert into public.orders (live_id, seller_id, buyer_id, status, checked_out_at, closed_at, cancel_reason,
    recipient_name, phone, governorate, delegation, street, delivery_fee_millimes, seller_confirmed_at,
    delivered_at, cash_status, cash_collected_millimes, cash_collected_by)
  select null, pg_temp.id('ab01'), pg_temp.id(p_user), p_status::public.order_status,
    case when p_checked_out then now() end, now(), 'test', 'P', '+21622123450', 'ariana', 'A', 'N', 7000, now(),
    case when done then now() end, case when done then 'collected' else 'none' end::public.cash_status,
    case when done then 20000 end, case when done then 'seller' end::public.cash_collector
  from generate_series(1, p_count), (select p_status in ('delivered', 'completed') as done) d
$$;

-- ab01 seller with a shop; ab02 to ab09 buyers.
insert into auth.users (id) select pg_temp.id('ab0' || n) from generate_series(1, 9) n;
insert into public.profiles (id, display_name, is_seller, created_at)
select pg_temp.id('ab0' || n), 'P' || n, n = 1, now() - interval '1 year'
from generate_series(1, 9) n;
insert into public.shops (seller_id, name, governorate) values (pg_temp.id('ab01'), 'Shop', 'sfax');
insert into public.addresses (id, user_id, recipient_name, phone, governorate, delegation, street)
select pg_temp.id('ab1' || n), pg_temp.id('ab0' || n), 'P' || n, '+2162212345' || n, 'ariana', 'A', 'N ' || n
from generate_series(2, 9) n;

-- 1: at most 5 on sale. 3: what a buyer may list.
set local role authenticated;
select pg_temp.sign_in('ab02');
do $$
declare sql text; n integer; b uuid := pg_temp.id('ab02');
begin
  -- 3.
  perform pg_temp.expect_rule(pg_temp.add('aba9', 'ab02', p_category => ''), 'invalidItem');
  perform pg_temp.expect_rule(pg_temp.add('aba9', 'ab02', p_category => 'Not one'), 'invalidItem');
  perform pg_temp.expect_rule(pg_temp.add('aba9', 'ab02', p_category => '', p_status => 'draft'), 'invalidItem');
  perform pg_temp.expect_rule(pg_temp.add('aba9', 'ab02', p_governorate => null), 'invalidItem');
  perform pg_temp.expect_rule(format('insert into public.items (seller_id, title, category, price_millimes,
    governorate, selling_method) values (%L, %L, %L, 1000, %L, %L)', b, 'x', 'hwayej', 'gabes', 'auction'), 'invalidItem');
  perform pg_temp.expect_rule(format('insert into public.items (seller_id, title, category, price_millimes,
    governorate, live_only) values (%L, %L, %L, 1000, %L, true)', b, 'x', 'hwayej', 'gabes'), 'invalidItem');
  perform pg_temp.expect_denied(pg_temp.add('aba9', 'ab03'));

  -- 1. Six in one insert: refused whole.
  perform pg_temp.expect_rule(format('insert into public.items (seller_id, title, category, price_millimes, governorate)
    select %L, %L || n, %L, 1000, %L from generate_series(1, 6) n', b, 'x', 'hwayej', 'gabes'), 'buyerItemLimit');
  perform pg_temp.ok(pg_temp.on_sale('ab02') = 0, 'nothing kept');

  for n in 1..5 loop execute pg_temp.add('aba' || n, 'ab02'); end loop;
  perform pg_temp.expect_rule(pg_temp.add('aba6', 'ab02'), 'buyerItemLimit');
  -- Neither a draft without a place nor a sold out one takes a place.
  execute pg_temp.add('aba6', 'ab02', p_status => 'draft', p_governorate => null);
  execute pg_temp.add('aba7', 'ab02', p_stock => 0);
  execute pg_temp.add('aba8', 'ab02', p_status => 'inactive');
  perform pg_temp.expect_rule(format('update public.items set status = %L where id = %L', 'active', pg_temp.id('aba8')), 'buyerItemLimit');
  perform pg_temp.expect_rule(format('update public.items set stock = 1 where id = %L', pg_temp.id('aba7')), 'buyerItemLimit');
  perform pg_temp.expect_rule(format('update public.items set status = %L where id = %L', 'active', pg_temp.id('aba6')), 'invalidItem');
  -- At 5: editing one works, and so does saving it with an upsert.
  update public.items set title = 'Zzbout new', stock = 3 where id = pg_temp.id('aba1');
  execute pg_temp.add('aba2', 'ab02') || ' on conflict (id) do update set title = excluded.title';
  perform pg_temp.expect_rule(format('update public.items set live_only = true where id = %L', pg_temp.id('aba1')), 'invalidItem');
  perform pg_temp.expect_rule(format('update public.items set governorate = null where id = %L', pg_temp.id('aba1')), 'invalidItem');
  perform pg_temp.ok(pg_temp.on_sale('ab02') = 5, 'still 5');
  -- Someone else's row: nothing changes.
  perform pg_temp.sign_in('ab03');
  update public.items set title = 'Hacked' where id = pg_temp.id('aba1');
  perform pg_temp.ok((select title from public.items where id = pg_temp.id('aba1')) = 'Zzbout new', 'not theirs');
end $$;
reset role;

-- 1 (a sale frees a place), 2 (a piece that comes back).
do $$
declare b uuid := pg_temp.id('ab02'); r uuid := pg_temp.id('ab03'); o public.orders; o2 public.orders;
begin
  perform pg_temp.sign_in(null);
  o := public.buy_direct(gen_random_uuid(), r, pg_temp.id('aba2'), pg_temp.id('ab13'), 20000, 27000);
  o2 := public.buy_direct(gen_random_uuid(), r, pg_temp.id('aba1'), pg_temp.id('ab13'), 20000, 27000);
  perform pg_temp.ok(pg_temp.on_sale('ab02') = 4 and pg_temp.status('aba2') = 'active', 'sold out, still active');
  perform pg_temp.sign_in('ab02');
  update public.items set status = 'active' where id = pg_temp.id('aba8');
  perform pg_temp.ok(pg_temp.on_sale('ab02') = 5, 'the place is free again');

  perform pg_temp.sign_in(null);
  perform public.cancel_order(o.id, b, 'mouch mawjoud');
  perform pg_temp.ok((select status from public.orders where id = o.id) = 'cancelled'
    and (select stock from public.items where id = pg_temp.id('aba2')) = 1
    and pg_temp.status('aba2') = 'inactive' and pg_temp.on_sale('ab02') = 5, 'back, but off sale');
  -- One still on sale just gets its piece back; an expired order is the same.
  update public.orders set status = 'open', created_at = now() - interval '2 days' where id = o2.id;
  perform public.expire_orders();
  perform pg_temp.ok((select status from public.orders where id = o2.id) = 'expired'
    and (select stock from public.items where id = pg_temp.id('aba1')) = 3
    and pg_temp.status('aba1') = 'active', 'piece back on an item on sale');
  -- With a place free, a sold out one goes back on sale by itself.
  update public.items set status = 'inactive' where id = pg_temp.id('aba3');
  o := public.buy_direct(gen_random_uuid(), pg_temp.id('ab04'), pg_temp.id('aba4'), pg_temp.id('ab14'), 20000, 27000);
  perform public.cancel_order(o.id, b, 'mouch mawjoud');
  perform pg_temp.ok(pg_temp.status('aba4') = 'active' and pg_temp.on_sale('ab02') = 4, 'back on sale');
end $$;

-- 4: another buyer finds it, buys it, makes an offer and writes; the owner
-- answers as a seller does.
set local role authenticated;
select pg_temp.sign_in('ab05');
do $$ begin
  perform pg_temp.ok((select governorate from public.search_products('zzbout new', p_governorate => 'gabes')) = 'gabes'
    and not exists (select 1 from public.search_products('zzbout', p_governorate => 'sfax')), 'found by place');
  perform pg_temp.ok(not exists (select 1 from public.search_products('zzbout', p_min_rating => 1))
    and exists (select 1 from public.search_products('zzbout', p_min_rating => 0)), 'no shop, no stars');
  perform pg_temp.ok(exists (select 1 from public.items where id = pg_temp.id('aba1')), 'opens');
end $$;
reset role;
do $$
declare
  b uuid := pg_temp.id('ab02'); r uuid := pg_temp.id('ab05'); shop uuid := pg_temp.id('ab01');
  item uuid := pg_temp.id('aba1'); o public.orders; x public.price_offers; m public.messages; c public.conversations;
begin
  perform pg_temp.sign_in(null);
  -- The owner cannot write first; someone without the item in hand neither.
  perform pg_temp.expect_rule(format('select public.send_message(gen_random_uuid(), %L, %L, %L, %L)', b, r, 'Salem', item), 'notOwner');
  perform pg_temp.expect_rule(format('select public.send_message(gen_random_uuid(), %L, %L, %L)', r, b, 'Salem'), 'notFound');
  perform pg_temp.expect_rule(format('select public.send_message(gen_random_uuid(), %L, %L, %L, %L)', r, pg_temp.id('ab06'), 'Salem', item), 'notFound');
  m := public.send_message(gen_random_uuid(), r, b, 'Mazel mawjoud?', item);
  select * into c from public.conversations where id = m.conversation_id;
  perform pg_temp.ok(c.buyer_id = r and c.seller_id = b, 'the owner is the seller');
  -- Answers without the item stay in the same thread.
  m := public.send_message(gen_random_uuid(), b, r, 'Ey');
  perform pg_temp.ok(m.conversation_id = c.id, 'answer');
  m := public.send_message(gen_random_uuid(), r, b, 'Behi');
  perform pg_temp.ok(m.conversation_id = c.id, 'next message');

  x := public.make_direct_offer(gen_random_uuid(), r, item, 15000, 20000);
  x := public.answer_offer(x.id, b, 'counter', 18000);
  x := public.answer_offer(x.id, r, 'accept');
  perform pg_temp.ok(x.status = 'accepted', 'offer');
  select od.* into o from public.orders od join public.purchases p on p.order_id = od.id where p.id = x.purchase_id;
  perform pg_temp.ok((select confirm_by from public.order_summaries where id = o.id) = o.created_at + interval '24 hours', '24 h');
  perform public.cancel_order(o.id, b, 'badelt rayi');

  o := public.buy_direct(gen_random_uuid(), r, item, pg_temp.id('ab15'), 20000, 27000);
  perform pg_temp.ok(o.seller_id = b and o.delivery_fee_millimes = 7000, '7 DT');
  perform pg_temp.ok(exists (select 1 from public.notifications where user_id = b and kind = 'order_update'
    and data->>'order_id' = o.id::text), 'owner told');
  perform public.confirm_order(o.id, b);
  perform public.advance_order(o.id, b, 'preparing');
  perform public.advance_order(o.id, b, 'ready');
  perform public.advance_order(o.id, b, 'shipped');
  perform public.advance_order(o.id, b, 'delivered', null, 27000, 'seller');
  perform pg_temp.ok((select status = 'delivered' and cash_collected_millimes = 27000
    from public.orders where id = o.id), 'cash recorded');
  perform public.confirm_receipt(o.id, r);
  perform pg_temp.ok(public.buyer_points(r) = 10, 'points for the one who bought');
  perform pg_temp.ok(public.buyer_points(b) = 0, 'none for the one who sold');

  -- A shop writes to a buyer about the buyer's item: the shop buys here.
  m := public.send_message(gen_random_uuid(), shop, b, 'B9addech?', item);
  perform pg_temp.ok((select buyer_id = shop and seller_id = b from public.conversations where id = m.conversation_id), 'shop as buyer');
  m := public.send_message(gen_random_uuid(), b, shop, '20 DT');
  perform pg_temp.ok((select seller_id = b from public.conversations where id = m.conversation_id), 'same thread');
  -- The same two people about an order in the shop: the other way round.
  insert into public.orders (id, live_id, seller_id, buyer_id) values (pg_temp.id('abe1'), null, shop, b);
  m := public.send_message(gen_random_uuid(), shop, b, 'Commande mte3ek', null, pg_temp.id('abe1'));
  perform pg_temp.ok((select buyer_id = b and seller_id = shop from public.conversations where id = m.conversation_id), 'order decides');
  perform pg_temp.expect_rule(format('select public.send_message(gen_random_uuid(), %L, %L, %L, %L, %L)',
    shop, b, 'x', item, pg_temp.id('abe1')), 'notFound');

  -- When both have a shop, the receiver sells, as before.
  insert into public.shops (seller_id, name) values (pg_temp.id('ab06'), 'S6'), (pg_temp.id('ab07'), 'S7');
  m := public.send_message(gen_random_uuid(), pg_temp.id('ab06'), pg_temp.id('ab07'), 'Salem');
  perform pg_temp.ok((select seller_id = pg_temp.id('ab07') from public.conversations where id = m.conversation_id), 'two shops');
  m := public.send_message(gen_random_uuid(), pg_temp.id('ab07'), pg_temp.id('ab06'), 'Salem');
  perform pg_temp.ok((select seller_id = pg_temp.id('ab06') from public.conversations where id = m.conversation_id), 'two shops back');
  delete from public.shops where seller_id in (pg_temp.id('ab06'), pg_temp.id('ab07'));

  -- Its owner cannot buy it.
  perform pg_temp.expect_rule(format('select public.buy_direct(gen_random_uuid(), %L, %L, %L, 20000, 27000)',
    b, item, pg_temp.id('ab12')), 'notForSale');
end $$;

-- 5: Accueil and "Lik inti".
set local role authenticated;
select pg_temp.sign_in('ab06');
do $$
declare item uuid := pg_temp.id('aba5');
begin
  perform pg_temp.ok(not exists (select 1 from public.product_feed() where from_buyer), 'hidden without a search');
  perform pg_temp.ok(not exists (select 1 from public.for_you_products(50) where from_buyer), 'not picked without history');
  perform pg_temp.ok(exists (select 1 from public.product_feed('hwayej') where id = item and from_buyer)
    and exists (select 1 from public.product_feed('hwayej.robe', 'gabes') where id = item and governorate = 'gabes')
    and not exists (select 1 from public.product_feed('hwayej.robe', 'sfax') where id = item)
    and not exists (select 1 from public.product_feed('sbabet') where from_buyer), 'category picked');
  -- Their own page: everything on sale, no category needed.
  perform pg_temp.ok((select count(*) = pg_temp.on_sale('ab02') and bool_and(from_buyer)
    from public.product_feed(p_seller => pg_temp.id('ab02'))), 'boutique page');
  -- Opening a live or shop is not a search; another leaf is not this one.
  perform public.record_browse('search', p_category => 'hwayej.jupe');
  perform pg_temp.ok(not exists (select 1 from public.product_feed() where from_buyer), 'other leaf');
  -- For "Lik inti" the group is enough.
  perform pg_temp.ok(exists (select 1 from public.for_you_products(50) where from_buyer), 'picked by group');
  perform public.clear_browsing_history();
  perform pg_temp.ok(not exists (select 1 from public.for_you_products(50) where from_buyer), 'cleared for you');
  perform public.record_browse('search', p_query => 'robe', p_category => 'hwayej.robe');
  perform pg_temp.ok(exists (select 1 from public.product_feed() where id = item), 'leaf searched');
  perform public.clear_browsing_history();
  perform public.record_browse('search', p_category => 'hwayej');
  perform pg_temp.ok(exists (select 1 from public.product_feed() where id = item), 'group searched');
  -- Nobody else's search counts.
  perform pg_temp.sign_in('ab07');
  perform pg_temp.ok(not exists (select 1 from public.product_feed() where from_buyer), 'their own search only');
  perform pg_temp.sign_in('ab06');
  perform public.clear_browsing_history();
  perform pg_temp.ok(not exists (select 1 from public.product_feed() where from_buyer), 'cleared');
  -- An opened product is not a search, and it leaves "Lik inti" for a day.
  perform public.record_browse('product', p_item => item);
  perform pg_temp.ok(not exists (select 1 from public.product_feed() where from_buyer), 'opened, not searched');
  perform pg_temp.ok(exists (select 1 from public.for_you_products(50) where from_buyer)
    and not exists (select 1 from public.for_you_products(50) where id = item), 'just opened stays out');
  -- Their own items are never picked for them.
  perform pg_temp.sign_in('ab02');
  perform public.record_browse('search', p_category => 'hwayej');
  perform pg_temp.ok(not exists (select 1 from public.for_you_products(50) where seller_id = pg_temp.id('ab02')), 'own stay out');
end $$;
reset role;
-- 91 days later the search no longer counts.
insert into public.browsing_events (user_id, kind, category, at)
values (pg_temp.id('ab07'), 'search', 'hwayej', now() - interval '91 days');
select pg_temp.sign_in('ab07');
do $$ begin
  perform pg_temp.ok(not exists (select 1 from public.product_feed() where from_buyer), 'old search');
end $$;

-- 6: the buyer score, for every status, as in score.dart.
select pg_temp.sign_in(null);
delete from public.orders;
delete from public.browsing_events;
do $$
declare s text; checked boolean; want integer;
begin
  perform pg_temp.ok(public.buyer_points(pg_temp.id('ab09')) = 0, 'no orders');
  foreach s in array enum_range(null::public.order_status)::text[] loop
    foreach checked in array array[true, false] loop
      -- Not possible without a checkout.
      continue when not checked and s in ('awaiting_seller', 'confirmed');
      want := case when s in ('delivered', 'completed') then 10
        when s in ('refused', 'delivery_failed', 'returning', 'returned') then -10
        when s = 'expired' and not checked then -10
        when s in ('open', 'awaiting_seller', 'confirmed', 'expired', 'cancelled', 'preparing', 'ready',
          'shipped', 'out_for_delivery') then 0 end;
      perform pg_temp.give_orders('ab09', s, 1, checked);
      perform pg_temp.ok(public.buyer_points(pg_temp.id('ab09')) = want, format('%s, checked out %s', s, checked));
      delete from public.orders;
    end loop;
  end loop;
  -- Returned after its delivery: not the buyer's fault, the order counts for nothing.
  foreach s in array array['returning', 'returned'] loop
    perform pg_temp.give_orders('ab09', s);
    update public.orders set delivered_at = now() where buyer_id = pg_temp.id('ab09');
    perform pg_temp.ok(public.buyer_points(pg_temp.id('ab09')) = 0, s || ' after delivery');
    delete from public.orders;
  end loop;
  -- They add up, below zero too. Loyalty points and other people's orders do not count.
  perform pg_temp.give_orders('ab09', 'refused', 3);
  perform pg_temp.give_orders('ab09', 'delivered');
  perform pg_temp.give_orders('ab08', 'delivered');
  insert into public.loyalty_points (user_id, order_id, seller_id, kind, points)
  select buyer_id, id, seller_id, 'earned', 5000 from public.orders
  where buyer_id = pg_temp.id('ab09') and status = 'delivered';
  perform pg_temp.ok(public.buyer_points(pg_temp.id('ab09')) = -20, 'sum below zero');
  delete from public.orders;
end $$;

-- 25 seller items and 25 buyer items (5 people), in a category of its own.
-- Scores: ab04 50, ab05 10, ab06 20 - 10 = 10, ab07 0, ab08 -10. The seller
-- has 600, which changes nothing.
select pg_temp.give_orders('ab04', 'delivered', 3), pg_temp.give_orders('ab04', 'completed', 2),
  pg_temp.give_orders('ab05', 'delivered'), pg_temp.give_orders('ab06', 'delivered', 2),
  pg_temp.give_orders('ab06', 'refused'), pg_temp.give_orders('ab07', 'cancelled'),
  pg_temp.give_orders('ab07', 'expired'), pg_temp.give_orders('ab08', 'expired', 1, false),
  pg_temp.give_orders('ab01', 'delivered', 60);
insert into public.items (id, seller_id, title, category, price_millimes, stock, tags, created_at)
select pg_temp.id('ac' || lpad(n::text, 2, '0')), pg_temp.id('ab01'), 'Zzmany', 'zzmany.a', 1000 * n, 1,
  '{coton}', now() - interval '30 days' - make_interval(mins => n)
from generate_series(1, 25) n;
insert into public.items (id, seller_id, title, category, price_millimes, stock, tags, governorate, created_at)
select pg_temp.id('ad' || p || n), pg_temp.id('ab0' || p), 'Zzmany', 'zzmany.a', 1000 * n, 1,
  '{coton}', 'gabes', now() + make_interval(mins => n * 10 + p)
from generate_series(4, 8) p, generate_series(1, 5) n;

-- One page like the app: 20 shown, the 21st means "more", and the cursor is
-- made of what the last card shows.
create type pg_temp.walk as (ids uuid[], tiers boolean[]);
-- p_status: the last card's owner gets p_count such orders after page 2.
create function pg_temp.walk(p_category text, p_status text default null, p_count integer default 1) returns pg_temp.walk
language plpgsql as $$
declare
  w pg_temp.walk; r record; n integer; page integer := 0;
  c_at timestamptz; c_id uuid; c_buyer boolean := false; c_seller uuid;
begin
  loop
    n := 0;
    for r in select * from public.product_feed(p_category => p_category, p_before => c_at,
        p_before_id => c_id, p_before_buyer => c_buyer, p_before_seller => c_seller) loop
      n := n + 1;
      exit when n = 21;
      w.ids := w.ids || r.id; w.tiers := w.tiers || r.from_buyer;
      c_at := r.created_at; c_id := r.id; c_buyer := r.from_buyer; c_seller := r.seller_id;
    end loop;
    page := page + 1;
    if page = 2 and p_status is not null then
      perform pg_temp.give_orders(right(c_seller::text, 4), p_status, p_count);
    end if;
    exit when n < 21 or page > 5;
  end loop;
  return w;
end;
$$;
-- The expected order, with the scores of ab04 to ab08.
create function pg_temp.want(p_scores integer[]) returns uuid[] language sql as $$
  select array_agg(i.id order by p.is_seller desc,
    p_scores[right(i.seller_id::text, 1)::integer - 3] desc, i.created_at desc, i.id desc)
  from public.items i join public.profiles p on p.id = i.seller_id where i.category = 'zzmany.a'
$$;
-- Every card as the cursor: exactly the next 21 come. Then the search pages.
create function pg_temp.check_pages(p_want uuid[], p_what text) returns void language plpgsql as $$
declare c record; got uuid[] := '{}'; n integer;
begin
  for c in select i.*, not p.is_seller as from_buyer, k from unnest(p_want) with ordinality u(id, k)
      join public.items i on i.id = u.id join public.profiles p on p.id = i.seller_id loop
    perform pg_temp.ok(array(select f.id from public.product_feed('zzmany', p_before => c.created_at,
        p_before_id => c.id, p_before_buyer => c.from_buyer, p_before_seller => c.seller_id)
        with ordinality f order by f.ordinality) = p_want[c.k + 1:c.k + 21], p_what || ': feed after card ' || c.k);
  end loop;
  for n in 1..3 loop
    got := got || array(select s.id from public.search_products('zzmany', p_page => n) with ordinality s
      order by s.ordinality limit 20);
  end loop;
  perform pg_temp.ok(got = p_want, p_what || ': search');
end;
$$;
do $$
declare
  w pg_temp.walk; want uuid[]; got uuid[]; n integer;
begin
  perform pg_temp.sign_in('ab09');
  -- Sellers newest first; then 50 points, then the two with 10 mixed by
  -- date, then none, then below zero.
  want := pg_temp.want('{50,10,10,0,-10}');
  w := pg_temp.walk('zzmany');
  perform pg_temp.ok(w.ids = want and cardinality(w.ids) = 50, 'feed order over 3 pages');
  perform pg_temp.ok(w.ids[26] = pg_temp.id('ad45') and w.ids[31] = pg_temp.id('ad65')
    and w.ids[32] = pg_temp.id('ad55'), '50 above 10, equal points newest first');
  perform pg_temp.ok(w.ids[41] = pg_temp.id('ad75') and w.ids[46] = pg_temp.id('ad85'), 'zero above negative');
  perform pg_temp.check_pages(want, 'mixed scores');

  -- Search: the same order on the pages, with each filter.
  got := '{}';
  for n in 1..3 loop
    got := got || array(select s.id from public.search_products('zzmany', p_page => n) with ordinality s
      order by s.ordinality limit 20);
  end loop;
  perform pg_temp.ok(got = want, 'search order over 3 pages');
  for n in 1..3 loop
    got := got || array(select s.id from public.search_products(p_category => 'zzmany', p_page => n,
      p_tags => '[["coton"]]', p_format => 'fixed_price', p_min_rating => 0, p_min_price => 1000,
      p_max_price => 25000) with ordinality s order by s.ordinality limit 20);
  end loop;
  perform pg_temp.ok(got = want || want, 'search order with filters');
  perform pg_temp.ok(array(select seller_id = pg_temp.id('ab01') from public.search_products('zzmany', p_max_price => 2000))
    = array[true, true] || array_fill(false, array[10]), 'price filter');
  perform pg_temp.ok((select count(*) = 21 and bool_and(seller_id <> pg_temp.id('ab01'))
    from public.search_products('zzmany', p_governorate => 'gabes'))
    and (select count(*) = 21 and bool_and(not from_buyer) from public.product_feed('zzmany', 'sfax')), 'place filter');

  -- "Lik inti": the sellers' row as always, then 5 buyer items, 3 per person.
  perform public.record_browse('search', p_category => 'zzmany');
  got := array(select f.id from public.for_you_products(50) with ordinality f where f.from_buyer order by f.ordinality);
  perform pg_temp.ok(got = array[pg_temp.id('ad45'), pg_temp.id('ad44'), pg_temp.id('ad43'),
    pg_temp.id('ad65'), pg_temp.id('ad55')], 'for you buyers');
  -- A full sellers' row still leaves their places.
  perform pg_temp.ok(array(select from_buyer from public.for_you_products(2)) = array[false, false, true, true, true, true, true],
    'for you sellers above');
  perform public.clear_browsing_history();
  -- A bookmark or a purchase is an interest too.
  insert into public.bookmarks (user_id, item_id) values (pg_temp.id('ab09'), pg_temp.id('ac01'));
  perform pg_temp.ok((select count(*) from public.for_you_products(50) where from_buyer) = 5, 'for you by bookmark');
  delete from public.bookmarks where user_id = pg_temp.id('ab09');

  -- Points that change between two pages. Up: rows may come again (the app
  -- drops them), none is lost, and no seller comes back under a buyer.
  w := pg_temp.walk('zzmany', 'delivered', 6);
  perform pg_temp.ok(cardinality(w.ids) > 50, 'the points moved the cursor');
  perform pg_temp.ok((select count(distinct x) from unnest(w.ids) x) = 50
    and not exists (select 1 from generate_subscripts(w.tiers, 1) k where w.tiers[k] and not w.tiers[k + 1]), 'points up');
  -- Down, below everyone: some may be missed until a refresh, none comes
  -- again, and no seller comes back.
  w := pg_temp.walk('zzmany', 'refused', 20);
  perform pg_temp.ok((select count(*) = count(distinct x) and count(*) between 40 and 49 from unnest(w.ids) x)
    and not exists (select 1 from generate_subscripts(w.tiers, 1) k where w.tiers[k] and not w.tiers[k + 1]), 'points down');
  -- The last card was sold and its owner is a seller now: still buyers only.
  select * into w from pg_temp.walk('zzmany');
  perform pg_temp.sign_in(null);
  update public.items set stock = 0 where id = w.ids[40];
  update public.profiles set is_seller = true where id = (select seller_id from public.items where id = w.ids[40]);
  perform pg_temp.sign_in('ab09');
  perform pg_temp.ok((select count(*) > 0 and bool_and(from_buyer) and not (w.ids[40] = any (array_agg(id)))
    from public.product_feed('zzmany', p_before => (select created_at from public.items where id = w.ids[40]),
      p_before_id => w.ids[40], p_before_buyer => true,
      p_before_seller => (select seller_id from public.items where id = w.ids[40]))), 'cursor keeps its tier');
  perform pg_temp.sign_in(null);
  update public.profiles set is_seller = false where id = (select seller_id from public.items where id = w.ids[40]);
end $$;

-- Everyone below zero, ab05 and ab07 equal: still after the sellers, the
-- least negative first, on every page.
select pg_temp.sign_in(null);
delete from public.orders;
-- The person switched off above gets their items back.
update public.items set stock = 1, status = 'active' where category = 'zzmany.a';
select pg_temp.give_orders('ab04', 'returned', 3), pg_temp.give_orders('ab05', 'delivery_failed', 2),
  pg_temp.give_orders('ab06', 'refused', 1), pg_temp.give_orders('ab07', 'expired', 2, false),
  pg_temp.give_orders('ab08', 'returning', 11);
select pg_temp.sign_in('ab09');
do $$
declare want uuid[] := pg_temp.want('{-30,-20,-10,-20,-110}');
begin
  perform pg_temp.ok(cardinality(want) = 50 and want[26] = pg_temp.id('ad65') and want[31] = pg_temp.id('ad75')
    and want[32] = pg_temp.id('ad55') and want[41] = pg_temp.id('ad45') and want[46] = pg_temp.id('ad85'), 'what is expected');
  perform pg_temp.ok((pg_temp.walk('zzmany')).ids = want, 'negative scores: 3 pages');
  perform pg_temp.check_pages(want, 'negative scores');
  perform public.record_browse('search', p_category => 'zzmany');
  perform pg_temp.ok(array(select f.id from public.for_you_products(3) with ordinality f where f.ordinality > 3
      order by f.ordinality) = want[26:28] || want[31:32]
    and array(select from_buyer from public.for_you_products(3)) = array[false, false, false, true, true, true, true, true],
    'negative scores: for you');
  perform public.clear_browsing_history();
end $$;

-- 7: points stay private.
do $$ begin
  perform pg_temp.ok(not exists (
    select 1 from pg_proc where pronamespace = 'public'::regnamespace
      and proname in ('product_feed', 'search_products', 'for_you_products')
      and pg_get_function_result(oid) ~* 'point')
    and not exists (select 1 from information_schema.columns
      where table_schema = 'public' and table_name in ('items', 'profiles') and column_name ~* 'point'), 'no points returned');
  perform pg_temp.sign_in('ab09');
  perform public.record_browse('search', p_category => 'zzmany');
  perform pg_temp.ok((select bool_and(score = 0) from public.for_you_products(50) where from_buyer), 'score says nothing');
end $$;
set local role authenticated;
select pg_temp.expect_denied('select public.buyer_points(pg_temp.id(''ab04''))');
do $$ begin
  perform pg_temp.ok(not exists (select 1 from public.loyalty_points where user_id <> auth.uid()), 'own points only');
end $$;
set local role anon;
select pg_temp.expect_denied('select public.product_feed()');
select pg_temp.expect_denied('select public.search_products()');
select pg_temp.expect_denied('select public.for_you_products()');
select pg_temp.expect_denied('select public.buyer_points(pg_temp.id(''ab04''))');
reset role;

-- 8: lives stay for sellers. (The token is refused in livekit-token.)
set local role authenticated;
select pg_temp.sign_in('ab02');
select pg_temp.expect_denied(format('insert into public.lives (seller_id, title, category) values (%L, %L, %L)',
  pg_temp.id('ab02'), 'L', 'hwayej'));
select pg_temp.sign_in('ab01');
insert into public.lives (id, seller_id, title, category, scheduled_at)
values (pg_temp.id('abf1'), pg_temp.id('ab01'), 'L', 'hwayej', now() + interval '1 day');
update public.lives set title = 'L2' where id = pg_temp.id('abf1');
do $$ begin
  perform pg_temp.ok((select title from public.lives where id = pg_temp.id('abf1')) = 'L2', 'seller plans a live');
end $$;
reset role;

-- 9: a frozen buyer.
insert into public.account_freezes (user_id) values (pg_temp.id('ab02'));
set local role authenticated;
select pg_temp.sign_in('ab02');
select pg_temp.expect_rule(pg_temp.add('abaf', 'ab02', p_status => 'inactive'), 'accountFrozen');
select pg_temp.sign_in('ab09');
do $$ begin
  perform public.record_browse('search', p_category => 'hwayej');
  perform pg_temp.ok(not exists (select 1 from public.search_products('zzbout') where seller_id = pg_temp.id('ab02'))
    and not exists (select 1 from public.product_feed('hwayej') where seller_id = pg_temp.id('ab02'))
    and not exists (select 1 from public.product_feed(p_seller => pg_temp.id('ab02')))
    and not exists (select 1 from public.for_you_products(50) where seller_id = pg_temp.id('ab02')), 'gone from the lists');
  perform pg_temp.ok(pg_temp.status('aba5') = 'active', 'its page still opens');
end $$;
reset role;
select pg_temp.sign_in(null);
select pg_temp.expect_rule(format('select public.buy_direct(gen_random_uuid(), %L, %L, %L, 20000, 27000)',
  pg_temp.id('ab09'), pg_temp.id('aba5'), pg_temp.id('ab19')), 'notForSale');
select pg_temp.expect_rule(format('select public.make_direct_offer(gen_random_uuid(), %L, %L, 15000, 20000)',
  pg_temp.id('ab09'), pg_temp.id('aba5')), 'notForSale');
delete from public.account_freezes;

-- 10: approved as a seller, then switched off.
do $$
declare
  b uuid := pg_temp.id('ab02'); n integer := pg_temp.on_sale('ab02'); v_code integer;
begin
  select code into v_code from public.items where id = pg_temp.id('aba5');
  perform public.submit_seller_application(pg_temp.id('abf9'), b, 'Boutique', '+21622123452', 'nabeul', 'individual',
    null, null, b || '/front.jpg', b || '/back.jpg', null);
  perform public.review_seller_application(pg_temp.id('abf9'), true);
  perform pg_temp.ok(pg_temp.on_sale('ab02') = n
    and (select code from public.items where id = pg_temp.id('aba5')) = v_code, 'nothing moved');
  perform pg_temp.sign_in('ab09');
  perform pg_temp.ok((select not from_buyer and governorate = 'nabeul' from public.product_feed(p_seller => b)
    where id = pg_temp.id('aba5')), 'first tier, place of the shop');
  perform pg_temp.ok(exists (select 1 from public.product_feed() where id = pg_temp.id('aba5')), 'on every Accueil');
  perform pg_temp.sign_in('ab02');
  for k in 0..5 loop execute pg_temp.add('abb' || k, 'ab02', p_governorate => null); end loop;
  perform pg_temp.ok(pg_temp.on_sale('ab02') > 5, 'no limit for a seller');
  insert into public.items (id, seller_id, title, category, price_millimes, stock, selling_method)
  values (pg_temp.id('abb9'), b, 'Auction', 'hwayej', 5000, 1, 'auction');

  -- Switched off with an auction running: ended unsold, everything off sale.
  perform pg_temp.sign_in(null);
  insert into public.lives (id, seller_id, title, category, status) values (pg_temp.id('abf2'), b, 'L', 'hwayej', 'live');
  insert into public.auctions (id, live_id, item_id, seller_id, start_price_millimes, min_increment_millimes, mode, ends_at)
  values (pg_temp.id('abf3'), pg_temp.id('abf2'), pg_temp.id('abb9'), b, 5000, 500, 'standard', now() + interval '1 minute');
  update public.profiles set is_seller = false where id = b;
  perform pg_temp.ok(not exists (select 1 from public.items where seller_id = b and status = 'active')
    and (select status from public.auctions where id = pg_temp.id('abf3')) = 'unsold', 'all off sale');
  -- Up to 5 can be put back, and an auction product cannot.
  perform pg_temp.sign_in('ab02');
  update public.items set status = 'active', governorate = 'gabes'
  where id = any (array[pg_temp.id('abb0'), pg_temp.id('abb1'), pg_temp.id('abb2'), pg_temp.id('abb3'), pg_temp.id('abb4')]);
  perform pg_temp.expect_rule(format('update public.items set status = %L, governorate = %L where id = %L',
    'active', 'gabes', pg_temp.id('abb5')), 'buyerItemLimit');
  perform pg_temp.expect_rule(format('update public.items set status = %L, governorate = %L where id = %L',
    'active', 'gabes', pg_temp.id('abb9')), 'invalidItem');
end $$;
rollback;
