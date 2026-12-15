-- P3-12: reliability levels, reservation limits, blocks, appeals, rate
-- limits, fraud flags and the audit log.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000f101'), ('00000000-0000-0000-0000-00000000f102'),
  ('00000000-0000-0000-0000-00000000f103'), ('00000000-0000-0000-0000-00000000f104'),
  ('00000000-0000-0000-0000-00000000f105');
insert into public.profiles (id, display_name, is_seller, created_at) values
  ('00000000-0000-0000-0000-00000000f101', 'Seller', true, now() - interval '1 year'),
  ('00000000-0000-0000-0000-00000000f102', 'Refuser', false, now() - interval '1 year'),
  ('00000000-0000-0000-0000-00000000f103', 'Good', false, now() - interval '1 year'),
  ('00000000-0000-0000-0000-00000000f104', 'Fresh', false, now()),
  ('00000000-0000-0000-0000-00000000f105', 'Blocked', false, now() - interval '1 year');
insert into public.shops (seller_id, name) values ('00000000-0000-0000-0000-00000000f101', 'Fripe');
insert into public.items (id, seller_id, title, category, price_millimes, stock, status)
select ('00000000-0000-0000-0000-0000000f1a' || lpad(i::text, 2, '0'))::uuid,
  '00000000-0000-0000-0000-00000000f101', 'Item ' || i, 'hwayej', 10000, 10, 'active'
from generate_series(1, 12) i;
insert into public.lives (id, seller_id, title, category, status) values
  ('00000000-0000-0000-0000-00000000f1b1', '00000000-0000-0000-0000-00000000f101', 'Old 1', 'women', 'ended'),
  ('00000000-0000-0000-0000-00000000f1b2', '00000000-0000-0000-0000-00000000f101', 'Old 2', 'women', 'ended'),
  ('00000000-0000-0000-0000-00000000f1b3', '00000000-0000-0000-0000-00000000f101', 'Now', 'women', 'live');
update public.trust_settings set max_open_reservations = 3, restricted_max_open_reservations = 1;

create function pg_temp.expect_rule(p_sql text, p_code text) returns void language plpgsql as $$
begin
  execute p_sql;
  raise exception 'expected %', p_code;
exception when sqlstate 'P0001' then
  if sqlerrm <> p_code then raise exception 'expected %, got %', p_code, sqlerrm; end if;
end;
$$;

-- Buy Now of item n in live l.
create function pg_temp.buy(p_buyer uuid, p_item integer,
    p_live uuid default '00000000-0000-0000-0000-00000000f1b3') returns void language sql as $$
  insert into public.purchases (id, live_id, item_id, buyer_id, seller_id, price_millimes, position, status)
  select gen_random_uuid(), p_live,
    ('00000000-0000-0000-0000-0000000f1a' || lpad(p_item::text, 2, '0'))::uuid, p_buyer,
    '00000000-0000-0000-0000-00000000f101', 10000,
    coalesce(max(position), 0) + 1, 'reserved'
  from public.purchases where live_id = p_live
    and item_id = ('00000000-0000-0000-0000-0000000f1a' || lpad(p_item::text, 2, '0'))::uuid
$$;

do $$
declare
  s uuid := '00000000-0000-0000-0000-00000000f101';
  r uuid := '00000000-0000-0000-0000-00000000f102';
  g uuid := '00000000-0000-0000-0000-00000000f103';
  n uuid := '00000000-0000-0000-0000-00000000f104';
  x uuid := '00000000-0000-0000-0000-00000000f105';
  t record;
  a uuid;
  i integer;
begin
  -- A new buyer can hold 3 open reservations, not 4.
  if public.buyer_level(g) <> 'new' then raise exception 'new buyer'; end if;
  perform pg_temp.buy(g, 1);
  perform pg_temp.buy(g, 2);
  perform pg_temp.buy(g, 3);
  if public.open_reservations(g) <> 3 then raise exception 'open count'; end if;
  perform pg_temp.expect_rule(format('select pg_temp.buy(%L, 4)', g), 'reservationLimit');
  -- Once the order moves on, those no longer count.
  update public.orders set status = 'delivered', cash_status = 'collected', delivered_at = now(),
    cash_collected_millimes = 30000, cash_collected_by = 'courier'
  where buyer_id = g and live_id = '00000000-0000-0000-0000-00000000f1b3';
  if public.open_reservations(g) <> 0 then raise exception 'confirmed not open'; end if;
  perform pg_temp.buy(g, 4, '00000000-0000-0000-0000-00000000f1b1');

  -- Two refused deliveries restrict a buyer to 1 open reservation.
  perform pg_temp.buy(r, 5, '00000000-0000-0000-0000-00000000f1b1');
  perform pg_temp.buy(r, 6, '00000000-0000-0000-0000-00000000f1b2');
  update public.orders set status = 'refused', status_note = 'Rafadh el colis'
  where buyer_id = r and live_id = '00000000-0000-0000-0000-00000000f1b1';
  if public.buyer_level(r) <> 'watch' then raise exception 'one refusal is watch'; end if;
  update public.orders set status = 'refused', status_note = 'Rafadh el colis'
  where buyer_id = r and live_id = '00000000-0000-0000-0000-00000000f1b2';
  -- A refused order moving on to returned still counts.
  update public.orders set status = 'returned', status_note = 'Rja3 lel bayya3'
  where buyer_id = r and live_id = '00000000-0000-0000-0000-00000000f1b2';
  if public.buyer_level(r) <> 'restricted' then raise exception 'two refusals restrict'; end if;
  perform pg_temp.buy(r, 7);
  perform pg_temp.expect_rule(format('select pg_temp.buy(%L, 8)', r), 'reservationLimit');

  -- Bids count against the same limit.
  insert into public.auctions (id, live_id, item_id, seller_id, start_price_millimes,
    min_increment_millimes, mode, ends_at)
  values ('00000000-0000-0000-0000-00000000f1c1', '00000000-0000-0000-0000-00000000f1b3',
    '00000000-0000-0000-0000-0000000f1a09', s, 5000, 1000, 'standard', now() + interval '1 minute')
  returning id into a;
  perform pg_temp.expect_rule(format(
    'insert into public.bids (id, auction_id, bidder_id, amount_millimes) values (gen_random_uuid(), %L, %L, 6000)',
    a, r), 'reservationLimit');

  -- The owner lifts the automatic restriction: back to watch, limit 3.
  insert into public.account_restrictions (user_id, level, reason) values (r, 'none', 'Appeal accepted');
  if public.buyer_level(r) <> 'watch' then raise exception 'override none'; end if;
  perform pg_temp.buy(r, 8);
  -- A watched bidder is flagged, never stopped.
  insert into public.bids (id, auction_id, bidder_id, amount_millimes)
  values (gen_random_uuid(), a, r, 6000);
  if not exists (select 1 from public.fraud_flags where kind = 'risky_bidder' and user_id = r) then
    raise exception 'risky bidder flag';
  end if;

  -- Blocked: no buying, bidding or offers.
  insert into public.account_restrictions (user_id, level, reason) values (x, 'blocked', 'Fraud');
  perform pg_temp.expect_rule(format('select pg_temp.buy(%L, 10)', x), 'accountRestricted');
  perform pg_temp.expect_rule(format(
    'insert into public.bids (id, auction_id, bidder_id, amount_millimes) values (gen_random_uuid(), %L, %L, 9000)',
    a, x), 'accountRestricted');
  perform pg_temp.expect_rule(format(
    'insert into public.price_offers (id, live_id, item_id, buyer_id, seller_id, regular_price_millimes, amount_millimes)
     values (gen_random_uuid(), %L, %L, %L, %L, 10000, 8000)',
    '00000000-0000-0000-0000-00000000f1b3', '00000000-0000-0000-0000-0000000f1a10', x, s),
    'accountRestricted');
  -- A restriction with an end date stops applying after it.
  update public.account_restrictions set until = now() - interval '1 second' where user_id = x;
  if public.buyer_level(x) <> 'new' then raise exception 'restriction ended'; end if;
  update public.account_restrictions set until = null where user_id = x;

  -- Flags: a fresh account bidding, and one bidding on one seller only.
  for i in 1..3 loop
    update public.auctions set status = 'unsold' where status = 'running' and live_id = '00000000-0000-0000-0000-00000000f1b3';
    insert into public.auctions (live_id, item_id, seller_id, start_price_millimes,
      min_increment_millimes, mode, ends_at)
    values ('00000000-0000-0000-0000-00000000f1b3',
      ('00000000-0000-0000-0000-0000000f1a' || lpad((9 + i)::text, 2, '0'))::uuid,
      s, 5000, 1000, 'standard', now() + interval '1 minute')
    returning id into a;
    insert into public.bids (id, auction_id, bidder_id, amount_millimes)
    values (gen_random_uuid(), a, n, 6000);
  end loop;
  if (select count(*) from public.fraud_flags where kind = 'new_account_bid' and user_id = n) <> 3 then
    raise exception 'new account flags';
  end if;
  if not exists (select 1 from public.fraud_flags
                 where kind = 'one_seller_bidder' and user_id = n and ref_id = s) then
    raise exception 'one seller flag';
  end if;

  -- The same phone on two accounts.
  insert into public.addresses (user_id, recipient_name, phone, governorate, delegation, street)
  values (g, 'Good', '+21620123456', 'tunis', 'Bab Bhar', 'Rue 1'),
         (n, 'Fresh', '+21620123456', 'tunis', 'Bab Bhar', 'Rue 2');
  if not exists (select 1 from public.fraud_flags
                 where kind = 'shared_phone' and user_id = n and ref_id = g) then
    raise exception 'shared phone flag';
  end if;

  -- Audit log: purchases, auction results and restrictions.
  if not exists (select 1 from public.audit_log where entity = 'purchases' and action = 'insert'
                 and details ->> 'buyer' = g::text) then
    raise exception 'purchase audit';
  end if;
  if not exists (select 1 from public.audit_log where entity = 'auctions' and action = 'update'
                 and details ->> 'new' = 'unsold') then
    raise exception 'auction audit';
  end if;
  if (select count(*) from public.audit_log where entity = 'account_restrictions') < 3 then
    raise exception 'restriction audit';
  end if;

  -- Rate limit: 20 comments a minute, then a new window.
  for i in 1..20 loop
    insert into public.live_messages (live_id, author_id, body)
    values ('00000000-0000-0000-0000-00000000f1b3', g, 'msg ' || i);
  end loop;
  perform pg_temp.expect_rule(format(
    'insert into public.live_messages (live_id, author_id, body) values (%L, %L, %L)',
    '00000000-0000-0000-0000-00000000f1b3', g, 'one more'), 'tooManyRequests');
  update public.rate_hits set window_start = now() - interval '61 seconds'
  where user_id = g and action = 'comment';
  insert into public.live_messages (live_id, author_id, body)
  values ('00000000-0000-0000-0000-00000000f1b3', g, 'new window');
end;
$$;

-- As the people themselves.
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f105', true);
do $$
declare
  t record;
begin
  select * into t from public.my_trust();
  if t.level <> 'blocked' or t.reservation_limit <> 0 or t.appeal_status is not null then
    raise exception 'my_trust blocked: %', t;
  end if;
  -- An appeal: 10 to 500 characters, one open at a time.
  perform pg_temp.expect_rule(
    $q$insert into public.restriction_appeals (user_id, message)
       values ('00000000-0000-0000-0000-00000000f105', 'ghalta')$q$, 'invalidAppeal');
  insert into public.restriction_appeals (user_id, message)
  values ('00000000-0000-0000-0000-00000000f105', '  Ma 3malt chay, hedhi ghalta  ');
  perform pg_temp.expect_rule(
    $q$insert into public.restriction_appeals (user_id, message)
       values ('00000000-0000-0000-0000-00000000f105', 'Marra okhra svp, ghalta')$q$, 'appealOpen');
  if (select message from public.restriction_appeals) <> 'Ma 3malt chay, hedhi ghalta' then
    raise exception 'appeal trimmed';
  end if;
  select * into t from public.my_trust();
  if t.appeal_status <> 'open' then raise exception 'appeal status'; end if;
  -- Nobody answers their own appeal.
  begin
    update public.restriction_appeals set status = 'answered';
    raise exception 'appeal updated';
  exception when insufficient_privilege then null;
  end;
end;
$$;

select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f103', true);
do $$
declare
  t record;
begin
  select * into t from public.my_trust();
  if t.level <> 'good' or t.open_reservations <> 1 or t.reservation_limit <> 3 then
    raise exception 'my_trust good: %', t;
  end if;
  -- Only a restricted account appeals.
  perform pg_temp.expect_rule(
    $q$insert into public.restriction_appeals (user_id, message)
       values ('00000000-0000-0000-0000-00000000f103', 'Ma 3malt chay, hedhi ghalta')$q$, 'invalidAppeal');
  -- Not someone else's appeal, restriction or the owner's tables.
  if exists (select 1 from public.restriction_appeals) then raise exception 'reads other appeal'; end if;
  if exists (select 1 from public.account_restrictions) then raise exception 'reads restriction'; end if;
  begin
    perform 1 from public.fraud_flags;
    raise exception 'reads flags';
  exception when insufficient_privilege then null;
  end;
  begin
    perform 1 from public.audit_log;
    raise exception 'reads audit';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.account_restrictions (user_id, level) values ('00000000-0000-0000-0000-00000000f103', 'none');
    raise exception 'writes restriction';
  exception when insufficient_privilege then null;
  end;
end;
$$;
rollback;
