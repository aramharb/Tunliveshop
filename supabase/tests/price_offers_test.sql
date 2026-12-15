-- P3-07 (part 2): buyer price offers. Offer, counter, accept; an accepted
-- offer holds a piece at the agreed price in the buyer's order.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000f701'), ('00000000-0000-0000-0000-00000000f702'),
  ('00000000-0000-0000-0000-00000000f703'), ('00000000-0000-0000-0000-00000000f704');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000f701', 'Shop', true),
  ('00000000-0000-0000-0000-00000000f702', 'B2', false),
  ('00000000-0000-0000-0000-00000000f703', 'B3', false),
  ('00000000-0000-0000-0000-00000000f704', 'B4', false);
insert into public.items (id, seller_id, title, category, price_millimes, stock, status, selling_method) values
  ('00000000-0000-0000-0000-00000000f7a1', '00000000-0000-0000-0000-00000000f701', 'Veste', 'hwayej', 40000, 2, 'active', 'fixed_price'),
  ('00000000-0000-0000-0000-00000000f7a2', '00000000-0000-0000-0000-00000000f701', 'Sac', 'hwayej', 20000, 1, 'active', 'auction'),
  ('00000000-0000-0000-0000-00000000f7a3', '00000000-0000-0000-0000-00000000f701', 'Jean', 'hwayej', 30000, 1, 'active', 'fixed_price');
insert into public.lives (id, seller_id, title, category, status) values
  ('00000000-0000-0000-0000-00000000f7b1', '00000000-0000-0000-0000-00000000f701', 'L', 'hwayej', 'live');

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
  s uuid := '00000000-0000-0000-0000-00000000f701';
  b2 uuid := '00000000-0000-0000-0000-00000000f702';
  b3 uuid := '00000000-0000-0000-0000-00000000f703';
  b4 uuid := '00000000-0000-0000-0000-00000000f704';
  live uuid := '00000000-0000-0000-0000-00000000f7b1';
  veste uuid := '00000000-0000-0000-0000-00000000f7a1';
  sac uuid := '00000000-0000-0000-0000-00000000f7a2';
  jean uuid := '00000000-0000-0000-0000-00000000f7a3';
  o public.price_offers;
  p public.purchases;
begin
  -- What can be offered.
  perform pg_temp.expect_rule(format(
    'select public.make_offer(gen_random_uuid(), %L, %L, %L, 15000)', b2, live, sac), 'notForSale');
  perform pg_temp.expect_rule(format(
    'select public.make_offer(gen_random_uuid(), %L, %L, %L, 30000)', s, live, veste), 'notForSale');
  perform pg_temp.expect_rule(format(
    'select public.make_offer(gen_random_uuid(), %L, %L, %L, 19999)', b2, live, veste), 'invalidOffer');
  perform pg_temp.expect_rule(format(
    'select public.make_offer(gen_random_uuid(), %L, %L, %L, 40000)', b2, live, veste), 'invalidOffer');
  insert into public.blocks (blocker_id, blocked_id) values (s, b4);
  perform pg_temp.expect_rule(format(
    'select public.make_offer(gen_random_uuid(), %L, %L, %L, 30000)', b4, live, veste), 'blocked');

  -- B2 offers 30 DT; the seller is told. Retrying returns the same offer.
  o := public.make_offer('00000000-0000-0000-0000-00000000f7c1', b2, live, veste, 30000);
  if o.status <> 'pending' or o.regular_price_millimes <> 40000 or o.seller_id <> s
     or o.expires_at <> now() + interval '24 hours' then
    raise exception 'offer %', o;
  end if;
  o := public.make_offer('00000000-0000-0000-0000-00000000f7c1', b2, live, veste, 25000);
  if o.amount_millimes <> 30000 then raise exception 'retry %', o; end if;
  if not exists (select 1 from public.notifications where user_id = s and kind = 'offer_received'
                 and data->>'offer_id' = '00000000-0000-0000-0000-00000000f7c1') then
    raise exception 'seller not told';
  end if;
  perform pg_temp.expect_rule(format(
    'select public.make_offer(gen_random_uuid(), %L, %L, %L, 31000)', b2, live, veste), 'offerAlreadyOpen');

  -- Only the seller answers a pending offer; a counter sits between.
  perform pg_temp.expect_rule(format(
    'select public.answer_offer(%L, %L, %L)', o.id, b3, 'reject'), 'notFound');
  perform pg_temp.expect_rule(format(
    'select public.answer_offer(%L, %L, %L)', o.id, b2, 'accept'), 'offerClosed');
  perform pg_temp.expect_rule(format(
    'select public.answer_offer(%L, %L, %L, 30000)', o.id, s, 'counter'), 'invalidOffer');
  perform pg_temp.expect_rule(format(
    'select public.answer_offer(%L, %L, %L, 40000)', o.id, s, 'counter'), 'invalidOffer');
  o := public.answer_offer(o.id, s, 'counter', 35000);
  if o.status <> 'countered' or o.counter_millimes <> 35000 then raise exception 'counter %', o; end if;
  if not exists (select 1 from public.notifications where user_id = b2 and kind = 'offer_answered'
                 and (data->>'amount_millimes')::int = 35000) then
    raise exception 'buyer not told';
  end if;
  perform pg_temp.expect_rule(format(
    'select public.answer_offer(%L, %L, %L)', o.id, s, 'accept'), 'offerClosed');

  -- The buyer accepts the counter: one piece held at 35 DT, in their order.
  o := public.answer_offer(o.id, b2, 'accept');
  select * into p from public.purchases where id = o.purchase_id;
  if o.status <> 'accepted' or p.price_millimes <> 35000 or p.status <> 'reserved'
     or p.offer_id <> o.id or p.order_id is null then
    raise exception 'accepted % %', o, p;
  end if;
  if (select stock from public.items where id = veste) <> 1 then raise exception 'stock'; end if;
  perform pg_temp.expect_rule(format(
    'select public.answer_offer(%L, %L, %L)', o.id, b2, 'withdraw'), 'offerClosed');
  -- B2 now holds the jacket: no more offers on it.
  perform pg_temp.expect_rule(format(
    'select public.make_offer(gen_random_uuid(), %L, %L, %L, 30000)', b2, live, veste), 'notForSale');

  -- B3 offers on the jeans; B2 buys the last pair first; accepting fails.
  o := public.make_offer('00000000-0000-0000-0000-00000000f7c2', b3, live, jean, 20000);
  perform public.buy_now(gen_random_uuid(), live, jean, b2);
  perform pg_temp.expect_rule(format(
    'select public.answer_offer(%L, %L, %L)', o.id, s, 'accept'), 'soldOut');
  o := public.answer_offer(o.id, s, 'reject');
  if o.status <> 'rejected' then raise exception 'reject %', o; end if;
  perform pg_temp.expect_rule(format(
    'select public.make_offer(gen_random_uuid(), %L, %L, %L, 20000)', b3, live, jean), 'soldOut');

  -- The seller accepts B3's offer on the jacket at the offered price.
  o := public.make_offer('00000000-0000-0000-0000-00000000f7c3', b3, live, veste, 20000);
  o := public.answer_offer(o.id, s, 'accept');
  if (select price_millimes from public.purchases where id = o.purchase_id) <> 20000 then
    raise exception 'seller accept %', o;
  end if;

  -- Withdrawn, and closed once the live is over.
  update public.items set stock = 3 where id = veste;
  delete from public.blocks where blocker_id = s;
  o := public.make_offer('00000000-0000-0000-0000-00000000f7c4', b4, live, veste, 30000);
  o := public.answer_offer(o.id, b4, 'withdraw');
  if o.status <> 'withdrawn' then raise exception 'withdraw %', o; end if;
  o := public.make_offer('00000000-0000-0000-0000-00000000f7c5', b4, live, veste, 30000);
  update public.lives set status = 'ended' where id = live;
  perform pg_temp.expect_rule(format(
    'select public.answer_offer(%L, %L, %L)', o.id, s, 'accept'), 'offerClosed');
end $$;

-- Each side reads only their own offers and writes none.
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f703', true);
do $$
begin
  if exists (select 1 from public.price_offers where buyer_id <> '00000000-0000-0000-0000-00000000f703') then
    raise exception 'read another buyer''s offer';
  end if;
  if (select count(*) from public.price_offers) <> 2 then raise exception 'own offers'; end if;
  begin
    update public.price_offers set amount_millimes = 1;
    if found then raise exception 'wrote an offer'; end if;
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.make_offer(gen_random_uuid(), '00000000-0000-0000-0000-00000000f703',
      '00000000-0000-0000-0000-00000000f7b1', '00000000-0000-0000-0000-00000000f7a1', 30000);
    raise exception 'called make_offer';
  exception when insufficient_privilege then null;
  end;
end $$;
rollback;
