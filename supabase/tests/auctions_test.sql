begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000c701'), ('00000000-0000-0000-0000-00000000c702'),
  ('00000000-0000-0000-0000-00000000c703');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000c701', 'Seller', true),
  ('00000000-0000-0000-0000-00000000c702', 'B1', false),
  ('00000000-0000-0000-0000-00000000c703', 'B2', false);
insert into public.items (id, seller_id, title, category, price_millimes, stock, status, selling_method)
values
  ('00000000-0000-0000-0000-00000000c7a1', '00000000-0000-0000-0000-00000000c701', 'Montre', 'tech', 20000, 1, 'active', 'auction'),
  ('00000000-0000-0000-0000-00000000c7a2', '00000000-0000-0000-0000-00000000c701', 'Sac', 'hwayej', 10000, 1, 'active', 'auction');
insert into public.lives (id, seller_id, title, category, status)
  values ('00000000-0000-0000-0000-00000000c7b1', '00000000-0000-0000-0000-00000000c701', 'L', 'tech', 'live');

create temporary table t_ids (k text primary key, v uuid);
insert into t_ids select 'a1', id from public.start_auction(
  '00000000-0000-0000-0000-00000000c7b1', '00000000-0000-0000-0000-00000000c7a1',
  '00000000-0000-0000-0000-00000000c701', 20000, 1000, 30, 'standard');

-- Pinned, and only one running auction per live.
do $$ begin
  if (select pinned_item_id from public.lives where id = '00000000-0000-0000-0000-00000000c7b1')
     <> '00000000-0000-0000-0000-00000000c7a1' then raise exception 'not pinned'; end if;
  perform public.start_auction('00000000-0000-0000-0000-00000000c7b1',
    '00000000-0000-0000-0000-00000000c7a2', '00000000-0000-0000-0000-00000000c701',
    1000, 500, 30, 'standard');
  raise exception 'second auction accepted';
exception when raise_exception then
  if sqlerrm <> 'auctionRunning' then raise; end if;
end $$;

-- Lower bid refused; a bid; the same id again is stored once.
do $$ declare a uuid := (select v from t_ids where k = 'a1'); begin
  begin
    perform public.place_bid(gen_random_uuid(), a, '00000000-0000-0000-0000-00000000c702', 19000);
    raise exception 'low bid accepted';
  exception when raise_exception then
    if sqlerrm <> 'bidTooLow' then raise; end if;
  end;
  perform public.place_bid('00000000-0000-0000-0000-00000000c7c1', a, '00000000-0000-0000-0000-00000000c702', 20000);
  perform public.place_bid('00000000-0000-0000-0000-00000000c7c1', a, '00000000-0000-0000-0000-00000000c702', 20000);
  if (select count(*) from public.bids where auction_id = a) <> 1 then raise exception 'retry stored twice'; end if;
  -- Price change refused while running.
  begin
    update public.items set price_millimes = 1 where id = '00000000-0000-0000-0000-00000000c7a1';
    raise exception 'price changed during auction';
  exception when raise_exception then
    if sqlerrm <> 'auctionRunning' then raise; end if;
  end;
end $$;

-- A late bid extends a standard auction: move the end to 5 s from now.
do $$ declare a uuid := (select v from t_ids where k = 'a1'); e timestamptz; begin
  update public.auctions set started_at = now() - interval '1 minute', ends_at = now() + interval '5 seconds' where id = a;
  perform public.place_bid(gen_random_uuid(), a, '00000000-0000-0000-0000-00000000c703', 21000);
  select ends_at into e from public.auctions where id = a;
  if e < now() + interval '9 seconds' then raise exception 'standard not extended: %', e - now(); end if;
  -- Closing before the deadline is refused.
  begin
    perform public.close_auction(a);
    raise exception 'closed early';
  exception when raise_exception then
    if sqlerrm <> 'auctionNotOver' then raise; end if;
  end;
  -- Deadline passes: the winner gets a reservation at the winning price.
  update public.auctions set started_at = now() - interval '1 minute', ends_at = now() - interval '1 second' where id = a;
  begin
    perform public.place_bid(gen_random_uuid(), a, '00000000-0000-0000-0000-00000000c702', 30000);
    raise exception 'late bid accepted';
  exception when raise_exception then
    if sqlerrm <> 'auctionOver' then raise; end if;
  end;
  perform public.close_auction(a);
  perform public.close_auction(a);
  if (select count(*) from public.purchases where auction_id = a) <> 1 then raise exception 'no single win'; end if;
  if (select buyer_id from public.purchases where auction_id = a) <> '00000000-0000-0000-0000-00000000c703'
     or (select price_millimes from public.purchases where auction_id = a) <> 21000
     or (select status from public.purchases where auction_id = a) <> 'reserved'
  then raise exception 'wrong win'; end if;
  if (select stock from public.items where id = '00000000-0000-0000-0000-00000000c7a1') <> 0 then
    raise exception 'stock not taken';
  end if;
end $$;

-- Sudden Death: a late bid does not extend; no bid means unsold, stock kept.
insert into t_ids select 'a2', id from public.start_auction(
  '00000000-0000-0000-0000-00000000c7b1', '00000000-0000-0000-0000-00000000c7a2',
  '00000000-0000-0000-0000-00000000c701', 10000, 500, 30, 'sudden_death');
do $$ declare a uuid := (select v from t_ids where k = 'a2'); e timestamptz; e2 timestamptz; begin
  update public.auctions set started_at = now() - interval '1 minute', ends_at = now() + interval '5 seconds' where id = a
    returning ends_at into e;
  perform public.place_bid(gen_random_uuid(), a, '00000000-0000-0000-0000-00000000c702', 10000);
  select ends_at into e2 from public.auctions where id = a;
  if e2 <> e then raise exception 'sudden death extended'; end if;
  update public.auctions set started_at = now() - interval '1 minute', ends_at = now() - interval '1 second',
    highest_bidder_id = null, highest_bid_millimes = null where id = a;
  perform public.close_auction(a);
  if (select status from public.auctions where id = a) <> 'unsold' then raise exception 'not unsold'; end if;
  if (select stock from public.items where id = '00000000-0000-0000-0000-00000000c7a2') <> 1 then
    raise exception 'unsold stock lost';
  end if;
end $$;
rollback;
