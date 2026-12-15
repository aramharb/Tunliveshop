-- P4-02: pre-bids before an auction; the best one opens the auction.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000f301'), ('00000000-0000-0000-0000-00000000f302'),
  ('00000000-0000-0000-0000-00000000f303'), ('00000000-0000-0000-0000-00000000f304');
insert into public.profiles (id, display_name, is_seller, created_at) values
  ('00000000-0000-0000-0000-00000000f301', 'Seller', true, now() - interval '1 year'),
  ('00000000-0000-0000-0000-00000000f302', 'Amine', false, now() - interval '1 year'),
  ('00000000-0000-0000-0000-00000000f303', 'Sarra', false, now() - interval '1 year'),
  ('00000000-0000-0000-0000-00000000f304', 'Hedi', false, now() - interval '1 year');
insert into public.shops (seller_id, name) values ('00000000-0000-0000-0000-00000000f301', 'Fripe');
insert into public.items (id, seller_id, title, category, price_millimes, stock, status, selling_method)
values
  ('00000000-0000-0000-0000-00000000f3a1', '00000000-0000-0000-0000-00000000f301',
   'Veste', 'hwayej', 10000, 1, 'active', 'auction'),
  ('00000000-0000-0000-0000-00000000f3a2', '00000000-0000-0000-0000-00000000f301',
   'Sac', 'hwayej', 5000, 1, 'active', 'fixed_price'),
  ('00000000-0000-0000-0000-00000000f3a3', '00000000-0000-0000-0000-00000000f301',
   'Kabbout', 'hwayej', 8000, 1, 'active', 'auction');
insert into public.lives (id, seller_id, title, category, status) values
  ('00000000-0000-0000-0000-00000000f3b1', '00000000-0000-0000-0000-00000000f301', 'Soon', 'women', 'scheduled');
insert into public.live_items (live_id, item_id) values
  ('00000000-0000-0000-0000-00000000f3b1', '00000000-0000-0000-0000-00000000f3a1'),
  ('00000000-0000-0000-0000-00000000f3b1', '00000000-0000-0000-0000-00000000f3a2'),
  ('00000000-0000-0000-0000-00000000f3b1', '00000000-0000-0000-0000-00000000f3a3');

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
  s uuid := '00000000-0000-0000-0000-00000000f301';
  a1 uuid := '00000000-0000-0000-0000-00000000f302';
  a2 uuid := '00000000-0000-0000-0000-00000000f303';
  a3 uuid := '00000000-0000-0000-0000-00000000f304';
  l uuid := '00000000-0000-0000-0000-00000000f3b1';
  i uuid := '00000000-0000-0000-0000-00000000f3a1';
  j uuid := '00000000-0000-0000-0000-00000000f3a2';
  k uuid := '00000000-0000-0000-0000-00000000f3a3';
  r public.auctions;
begin
  perform pg_temp.expect_rule(format('select public.place_pre_bid(%L, %L, %L, 30000)', l, i, a1), 'preBiddingOff');
  perform pg_temp.expect_rule(format(
    'update public.live_items set pre_bidding = true where live_id = %L and item_id = %L', l, j), 'notForSale');
  update public.live_items set pre_bidding = true where live_id = l and item_id in (i, k);

  perform pg_temp.expect_rule(format('select public.place_pre_bid(%L, %L, %L, 30000)', l, i, s), 'notForSale');
  perform pg_temp.expect_rule(format('select public.place_pre_bid(%L, %L, %L, 0)', l, i, a1), 'invalidAutoBid');
  perform pg_temp.expect_rule(format('select public.place_pre_bid(%L, %L, %L, 9000)', l, i, a1), 'bidTooLow');

  perform public.place_pre_bid(l, i, a1, 30000);
  perform public.place_pre_bid(l, i, a2, 11000);
  perform public.place_pre_bid(l, i, a3, 25000);
  -- Hedi raises to Amine's max: equal maxes go to the one left first.
  perform public.place_pre_bid(l, i, a3, 30000);
  if (select count(*) from public.pre_bids where item_id = i) <> 3 then
    raise exception 'one pre-bid each';
  end if;

  -- Closing pre-bidding drops the product's pre-bids.
  perform public.place_pre_bid(l, k, a1, 9000);
  update public.live_items set pre_bidding = false where live_id = l and item_id = k;
  if exists (select 1 from public.pre_bids where item_id = k) then raise exception 'closed drops'; end if;
  perform pg_temp.expect_rule(format('select public.place_pre_bid(%L, %L, %L, 9000)', l, k, a1), 'preBiddingOff');

  -- The live starts; the seller starts at 12 DT, so Sarra's 11 DT drops.
  update public.lives set status = 'live' where id = l;
  r := public.start_auction(l, i, s, 12000, 1000, 60, 'standard');
  if r.highest_bidder_id <> a1 or r.highest_bid_millimes <> 30000 then
    raise exception 'pre-bid opens: %', r;
  end if;
  if exists (select 1 from public.pre_bids where item_id = i) then raise exception 'pre-bids used'; end if;
  if exists (select 1 from public.auto_bids where auction_id = r.id and bidder_id = a2) then
    raise exception 'under start price dropped';
  end if;
  if not exists (select 1 from public.bids where auction_id = r.id and bidder_id = a1 and auto) then
    raise exception 'opening bid stored';
  end if;
  perform pg_temp.expect_rule(format('select public.place_pre_bid(%L, %L, %L, 40000)', l, i, a2), 'auctionRunning');

  update public.lives set status = 'ended' where id = l;
  perform pg_temp.expect_rule(format('select public.place_pre_bid(%L, %L, %L, 40000)', l, i, a2), 'liveNotOn');
end;
$$;

-- A single pre-bid opens at the start price.
do $$
declare
  s uuid := '00000000-0000-0000-0000-00000000f301';
  l uuid := '00000000-0000-0000-0000-00000000f3b2';
  r public.auctions;
begin
  insert into public.lives (id, seller_id, title, category, status)
  values (l, s, 'Again', 'women', 'scheduled');
  insert into public.live_items (live_id, item_id, pre_bidding)
  values (l, '00000000-0000-0000-0000-00000000f3a3', false);
  update public.live_items set pre_bidding = true where live_id = l;
  perform public.place_pre_bid(l, '00000000-0000-0000-0000-00000000f3a3',
    '00000000-0000-0000-0000-00000000f303', 20000);
  update public.lives set status = 'live' where id = l;
  r := public.start_auction(l, '00000000-0000-0000-0000-00000000f3a3', s, 8000, 500, 60, 'standard');
  if r.highest_bidder_id <> '00000000-0000-0000-0000-00000000f303' or r.highest_bid_millimes <> 8000 then
    raise exception 'single pre-bid: %', r;
  end if;
end;
$$;

-- Only the bidder reads their pre-bid; the seller sees counts only.
insert into public.lives (id, seller_id, title, category, status)
values ('00000000-0000-0000-0000-00000000f3b3', '00000000-0000-0000-0000-00000000f301', 'Later', 'women', 'scheduled');
insert into public.items (id, seller_id, title, category, price_millimes, stock, status, selling_method)
values ('00000000-0000-0000-0000-00000000f3a4', '00000000-0000-0000-0000-00000000f301',
  'Jupe', 'hwayej', 4000, 1, 'active', 'auction');
insert into public.live_items (live_id, item_id) values
  ('00000000-0000-0000-0000-00000000f3b3', '00000000-0000-0000-0000-00000000f3a4');
update public.live_items set pre_bidding = true where live_id = '00000000-0000-0000-0000-00000000f3b3';
select public.place_pre_bid('00000000-0000-0000-0000-00000000f3b3', '00000000-0000-0000-0000-00000000f3a4',
  '00000000-0000-0000-0000-00000000f302', 9000);
select public.place_pre_bid('00000000-0000-0000-0000-00000000f3b3', '00000000-0000-0000-0000-00000000f3a4',
  '00000000-0000-0000-0000-00000000f304', 7000);

set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f304', true);
do $$
begin
  if exists (select 1 from public.pre_bids where bidder_id <> '00000000-0000-0000-0000-00000000f304') then
    raise exception 'reads others pre-bid';
  end if;
  if not exists (select 1 from public.pre_bids) then raise exception 'reads own pre-bid'; end if;
  if exists (select 1 from public.pre_bid_counts('00000000-0000-0000-0000-00000000f3b3')) then
    raise exception 'buyer reads counts';
  end if;
  begin
    insert into public.pre_bids (live_id, item_id, bidder_id, max_millimes)
    values ('00000000-0000-0000-0000-00000000f3b3', '00000000-0000-0000-0000-00000000f3a4',
      '00000000-0000-0000-0000-00000000f304', 99000);
    raise exception 'writes pre-bid';
  exception when insufficient_privilege then null;
  end;
end;
$$;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f301', true);
do $$
begin
  if (select bidders from public.pre_bid_counts('00000000-0000-0000-0000-00000000f3b3')) <> 2 then
    raise exception 'seller counts';
  end if;
  if exists (select 1 from public.pre_bids) then raise exception 'seller reads amounts'; end if;
end;
$$;
rollback;
