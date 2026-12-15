-- P4-01: automatic bids answer up to their max; only the bidder reads it.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000f201'), ('00000000-0000-0000-0000-00000000f202'),
  ('00000000-0000-0000-0000-00000000f203'), ('00000000-0000-0000-0000-00000000f204');
insert into public.profiles (id, display_name, is_seller, created_at) values
  ('00000000-0000-0000-0000-00000000f201', 'Seller', true, now() - interval '1 year'),
  ('00000000-0000-0000-0000-00000000f202', 'Amine', false, now() - interval '1 year'),
  ('00000000-0000-0000-0000-00000000f203', 'Sarra', false, now() - interval '1 year'),
  ('00000000-0000-0000-0000-00000000f204', 'Hedi', false, now() - interval '1 year');
insert into public.shops (seller_id, name) values ('00000000-0000-0000-0000-00000000f201', 'Fripe');
insert into public.items (id, seller_id, title, category, price_millimes, stock, status, selling_method)
values ('00000000-0000-0000-0000-00000000f2a1', '00000000-0000-0000-0000-00000000f201',
  'Veste', 'hwayej', 10000, 1, 'active', 'auction');
insert into public.lives (id, seller_id, title, category, status) values
  ('00000000-0000-0000-0000-00000000f2b1', '00000000-0000-0000-0000-00000000f201', 'Now', 'women', 'live');
insert into public.auctions (id, live_id, item_id, seller_id, start_price_millimes,
  min_increment_millimes, mode, ends_at)
values ('00000000-0000-0000-0000-00000000f2c1', '00000000-0000-0000-0000-00000000f2b1',
  '00000000-0000-0000-0000-00000000f2a1', '00000000-0000-0000-0000-00000000f201',
  10000, 1000, 'standard', now() + interval '1 minute');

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
  s uuid := '00000000-0000-0000-0000-00000000f201';
  a1 uuid := '00000000-0000-0000-0000-00000000f202';
  a2 uuid := '00000000-0000-0000-0000-00000000f203';
  a3 uuid := '00000000-0000-0000-0000-00000000f204';
  au uuid := '00000000-0000-0000-0000-00000000f2c1';
  r public.auctions;
begin
  perform pg_temp.expect_rule(format('select public.set_auto_bid(%L, %L, 30000)', au, s), 'notForSale');
  perform pg_temp.expect_rule(format('select public.set_auto_bid(%L, %L, 0)', au, a1), 'invalidAutoBid');
  perform pg_temp.expect_rule(format('select public.set_auto_bid(%L, %L, 9000)', au, a1), 'bidTooLow');

  -- Amine's automatic bid opens at the start price.
  perform public.set_auto_bid(au, a1, 30000);
  select * into r from public.auctions where id = au;
  if r.highest_bidder_id <> a1 or r.highest_bid_millimes <> 10000 then
    raise exception 'auto opens: %', r;
  end if;

  -- Sarra bids by hand: Amine's automatic bid answers one increment up.
  r := public.place_bid(gen_random_uuid(), au, a2, 15000);
  if r.highest_bidder_id <> a1 or r.highest_bid_millimes <> 16000 then
    raise exception 'auto answers: %', r;
  end if;
  if not exists (select 1 from public.bids where bidder_id = a1 and auto and amount_millimes = 16000) then
    raise exception 'auto bid stored';
  end if;

  -- Hedi's automatic bid of 25 DT loses to 30 DT: price goes to 26 DT.
  perform public.set_auto_bid(au, a3, 25000);
  select * into r from public.auctions where id = au;
  if r.highest_bidder_id <> a1 or r.highest_bid_millimes <> 26000 then
    raise exception 'higher max wins at one increment over: %', r;
  end if;

  -- Sarra's 40 DT max beats Amine's 30 DT: she leads at 31 DT.
  perform public.set_auto_bid(au, a2, 40000);
  select * into r from public.auctions where id = au;
  if r.highest_bidder_id <> a2 or r.highest_bid_millimes <> 31000 then
    raise exception 'new higher max: %', r;
  end if;

  -- Amine raises to 40 DT too: same max, Sarra set it first and keeps it at 40.
  perform public.set_auto_bid(au, a1, 40000);
  select * into r from public.auctions where id = au;
  if r.highest_bidder_id <> a2 or r.highest_bid_millimes <> 40000 then
    raise exception 'tie goes to the first: %', r;
  end if;

  -- Nothing left to beat 40 DT; a manual bid above takes the lead.
  r := public.place_bid(gen_random_uuid(), au, a3, 41000);
  if r.highest_bidder_id <> a3 then raise exception 'manual over max: %', r; end if;

  -- Cancelling keeps placed bids.
  perform public.cancel_auto_bid(au, a2);
  if exists (select 1 from public.auto_bids where bidder_id = a2) then raise exception 'cancel'; end if;
  if (select count(*) from public.bids where auction_id = au) < 6 then raise exception 'bids kept'; end if;
  if r.bidder_count <> 3 then raise exception 'bidder count %', r.bidder_count; end if;

  -- A blocked bidder's automatic bid is dropped, not used.
  perform public.set_auto_bid(au, a1, 60000);
  select * into r from public.auctions where id = au;
  if r.highest_bidder_id <> a1 or r.highest_bid_millimes <> 42000 then
    raise exception 'raise after manual: %', r;
  end if;
  insert into public.account_restrictions (user_id, level) values (a1, 'blocked');
  r := public.place_bid(gen_random_uuid(), au, a3, 43000);
  if r.highest_bidder_id <> a3 or exists (select 1 from public.auto_bids where bidder_id = a1) then
    raise exception 'blocked auto dropped: %', r;
  end if;
end;
$$;

-- Only the bidder reads their max.
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f204', true);
do $$
begin
  if exists (select 1 from public.auto_bids where bidder_id <> '00000000-0000-0000-0000-00000000f204') then
    raise exception 'reads others max';
  end if;
  if not exists (select 1 from public.auto_bids) then raise exception 'reads own max'; end if;
  begin
    insert into public.auto_bids (auction_id, bidder_id, max_millimes)
    values ('00000000-0000-0000-0000-00000000f2c1', '00000000-0000-0000-0000-00000000f204', 99000);
    raise exception 'writes auto bid';
  exception when insufficient_privilege then null;
  end;
end;
$$;
rollback;
