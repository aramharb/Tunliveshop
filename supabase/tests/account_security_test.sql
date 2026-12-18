-- Account safety: "my account was hacked" freezes the shop, lives, open
-- orders and messages until the owner releases it by hand.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000a501'), ('00000000-0000-0000-0000-00000000a502'),
  ('00000000-0000-0000-0000-00000000a503');
insert into public.profiles (id, display_name, is_seller, created_at) values
  ('00000000-0000-0000-0000-00000000a501', 'Hacked seller', true, now() - interval '1 year'),
  ('00000000-0000-0000-0000-00000000a502', 'Buyer', false, now() - interval '1 year'),
  ('00000000-0000-0000-0000-00000000a503', 'Other', false, now() - interval '1 year');
insert into public.shops (seller_id, name) values ('00000000-0000-0000-0000-00000000a501', 'Fripe');
insert into public.items (id, seller_id, title, category, price_millimes, stock, status) values
  ('00000000-0000-0000-0000-00000000a5c1', '00000000-0000-0000-0000-00000000a501', 'Veste', 'hwayej', 10000, 5, 'active'),
  ('00000000-0000-0000-0000-00000000a5c2', '00000000-0000-0000-0000-00000000a501', 'Sac', 'hwayej', 10000, 1, 'active');
insert into public.lives (id, seller_id, title, category, status) values
  ('00000000-0000-0000-0000-00000000a5b1', '00000000-0000-0000-0000-00000000a501', 'Now', 'women', 'live'),
  ('00000000-0000-0000-0000-00000000a5b2', '00000000-0000-0000-0000-00000000a501', 'Later', 'women', 'scheduled');
insert into public.auctions (live_id, item_id, seller_id, start_price_millimes,
    min_increment_millimes, mode, ends_at)
values ('00000000-0000-0000-0000-00000000a5b1', '00000000-0000-0000-0000-00000000a5c2',
  '00000000-0000-0000-0000-00000000a501', 5000, 500, 'standard', now() + interval '1 minute');
insert into public.conversations (id, buyer_id, seller_id) values
  ('00000000-0000-0000-0000-00000000a5d1', '00000000-0000-0000-0000-00000000a502',
   '00000000-0000-0000-0000-00000000a501');

create function pg_temp.expect_rule(p_sql text, p_code text) returns void language plpgsql as $$
begin
  execute p_sql;
  raise exception 'expected %', p_code;
exception when sqlstate 'P0001' then
  if sqlerrm <> p_code then raise exception 'expected %, got %', p_code, sqlerrm; end if;
end;
$$;
create function pg_temp.as_user(p uuid) returns void language sql as $$
  select set_config('request.jwt.claim.sub', coalesce(p::text, ''), true)
$$;

do $$
declare
  s uuid := '00000000-0000-0000-0000-00000000a501';
  b uuid := '00000000-0000-0000-0000-00000000a502';
  o uuid := '00000000-0000-0000-0000-00000000a503';
  v_order uuid;
  v_status text;
begin
  -- The buyer reserves a product: an open order with the seller.
  perform pg_temp.as_user(b);
  insert into public.purchases (id, live_id, item_id, buyer_id, seller_id, price_millimes, position, status)
  values (gen_random_uuid(), '00000000-0000-0000-0000-00000000a5b1',
    '00000000-0000-0000-0000-00000000a5c1', b, s, 10000, 1, 'reserved');
  select id into v_order from public.orders where buyer_id = b and seller_id = s;
  if v_order is null then raise exception 'order created'; end if;

  -- A note over 500 characters is refused.
  perform pg_temp.as_user(o);
  perform pg_temp.expect_rule(
    format('select public.report_hacked_account(%L)', repeat('x', 501)), 'invalidRequest');
  if public.is_frozen(o) then raise exception 'not frozen on a refused report'; end if;

  -- The seller reports the hack.
  perform pg_temp.as_user(s);
  perform public.report_hacked_account('  telephone tsarq  ');
  if not public.is_frozen(s) then raise exception 'frozen'; end if;
  if (select note from public.account_freezes where user_id = s) <> 'telephone tsarq' then
    raise exception 'note trimmed';
  end if;
  if (select status from public.lives where id = '00000000-0000-0000-0000-00000000a5b1') <> 'ended' then
    raise exception 'live on air ended';
  end if;
  if exists (select 1 from public.auctions where seller_id = s and status = 'running') then
    raise exception 'auction ended';
  end if;
  if (select count(*) from public.audit_log
      where entity = 'account_freezes' and entity_id = s and action = 'insert') <> 1 then
    raise exception 'audit insert';
  end if;
  -- A second report changes nothing.
  perform public.report_hacked_account('again');
  if (select note from public.account_freezes where user_id = s) <> 'telephone tsarq'
      or (select count(*) from public.audit_log where entity = 'account_freezes' and entity_id = s) <> 1 then
    raise exception 'second report is a no-op';
  end if;

  -- The frozen seller cannot sell, edit, go live or write.
  perform pg_temp.expect_rule(
    format('update public.shops set name = %L where seller_id = %L', 'Hack', s), 'accountFrozen');
  perform pg_temp.expect_rule(
    format('update public.items set price_millimes = 1000 where seller_id = %L', s), 'accountFrozen');
  perform pg_temp.expect_rule(
    format('insert into public.items (seller_id, title, category, price_millimes, stock, status) values (%L, %L, %L, 1000, 1, %L)',
      s, 'New', 'hwayej', 'active'), 'accountFrozen');
  perform pg_temp.expect_rule(
    'update public.lives set status = ''live'' where id = ''00000000-0000-0000-0000-00000000a5b2''',
    'accountFrozen');
  perform pg_temp.expect_rule(
    format('insert into public.lives (seller_id, title, category) values (%L, %L, %L)', s, 'X', 'women'),
    'accountFrozen');
  perform pg_temp.expect_rule(
    format('insert into public.auctions (live_id, item_id, seller_id, start_price_millimes, min_increment_millimes, mode, ends_at) values (%L, %L, %L, 1000, 100, %L, now() + interval %L)',
      '00000000-0000-0000-0000-00000000a5b2', '00000000-0000-0000-0000-00000000a5c1', s, 'standard', '1 minute'),
    'accountFrozen');
  perform pg_temp.expect_rule(
    format('insert into public.messages (id, conversation_id, sender_id, body) values (gen_random_uuid(), %L, %L, %L)',
      '00000000-0000-0000-0000-00000000a5d1', s, 'pay me first'), 'accountFrozen');
  perform pg_temp.expect_rule(
    format('update public.orders set status = %L where id = %L', 'cancelled', v_order), 'accountFrozen');
  perform pg_temp.expect_rule(format('select public.check_reservation(%L)', s), 'accountFrozen');
  -- Cancelling a planned live is still allowed.
  update public.lives set status = 'cancelled' where id = '00000000-0000-0000-0000-00000000a5b2';

  -- The buyer's open order with the frozen seller waits too.
  perform pg_temp.as_user(b);
  perform pg_temp.expect_rule(
    format('update public.orders set status = %L where id = %L', 'awaiting_seller', v_order), 'accountFrozen');
  -- The buyer can still write to the seller (to ask what is going on).
  insert into public.messages (id, conversation_id, sender_id, body)
  values (gen_random_uuid(), '00000000-0000-0000-0000-00000000a5d1', b, 'ça va ?');

  -- The expiry job skips it quietly.
  perform pg_temp.as_user(null);
  update public.orders set status = 'expired' where id = v_order;
  select status::text into v_status from public.orders where id = v_order;
  if v_status <> 'open' then raise exception 'expiry skipped, got %', v_status; end if;

  -- The owner releases it by hand; everything works again.
  perform public.release_account_freeze(s, 'checked by phone');
  if public.is_frozen(s) then raise exception 'released'; end if;
  if (select count(*) from public.audit_log
      where entity = 'account_freezes' and entity_id = s and action = 'update'
        and details ->> 'new' = 'released') <> 1 then
    raise exception 'audit release';
  end if;
  perform pg_temp.expect_rule(format('select public.release_account_freeze(%L)', s), 'notFound');
  perform pg_temp.as_user(s);
  update public.shops set name = 'Fripe 2' where seller_id = s;
end $$;

-- Who may call what.
do $$
begin
  if not has_function_privilege('authenticated', 'public.report_hacked_account(text)', 'execute') then
    raise exception 'members report';
  end if;
  if has_function_privilege('authenticated', 'public.release_account_freeze(uuid, text)', 'execute')
      or has_function_privilege('anon', 'public.report_hacked_account(text)', 'execute')
      or has_function_privilege('authenticated', 'public.is_frozen(uuid)', 'execute') then
    raise exception 'owner-only functions';
  end if;
  if has_table_privilege('authenticated', 'public.account_freezes', 'insert')
      or has_table_privilege('authenticated', 'public.account_freezes', 'update') then
    raise exception 'members cannot write freezes';
  end if;
end $$;

-- Each person reads only their own report.
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000a502', true);
do $$
begin
  if exists (select 1 from public.account_freezes) then raise exception 'not my report'; end if;
end $$;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000a501', true);
do $$
begin
  if (select count(*) from public.account_freezes) <> 1 then raise exception 'my report'; end if;
end $$;
reset role;
rollback;
