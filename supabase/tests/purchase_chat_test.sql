-- Purchase chat: each Buy Now tells the seller who pressed, with their phone;
-- the seller can then write first to that buyer.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000f501'), ('00000000-0000-0000-0000-00000000f502'),
  ('00000000-0000-0000-0000-00000000f503'), ('00000000-0000-0000-0000-00000000f504');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000f501', 'Shop', true),
  ('00000000-0000-0000-0000-00000000f502', 'Mariem', false),
  ('00000000-0000-0000-0000-00000000f503', 'Oussema', false),
  ('00000000-0000-0000-0000-00000000f504', 'Stranger', false);
insert into public.shops (seller_id, name) values ('00000000-0000-0000-0000-00000000f501', 'Fripe');
-- Mariem has a phone on her profile; Oussema only on his address.
insert into public.profile_contacts (user_id, phone) values
  ('00000000-0000-0000-0000-00000000f502', '+21622123456');
insert into public.addresses (user_id, recipient_name, phone, governorate, delegation, street) values
  ('00000000-0000-0000-0000-00000000f503', 'Oussema', '+21650111222', 'gabes', 'Gabes', 'Rue 1');
insert into public.items (id, seller_id, title, category, price_millimes, stock, status, code) values
  ('00000000-0000-0000-0000-00000000f5a1', '00000000-0000-0000-0000-00000000f501',
   'Jebba', 'hwayej', 25000, 1, 'active', 1);
insert into public.lives (id, seller_id, title, category, status) values
  ('00000000-0000-0000-0000-00000000f5b1', '00000000-0000-0000-0000-00000000f501', 'Fripe', 'women', 'live');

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
  s uuid := '00000000-0000-0000-0000-00000000f501';
  b1 uuid := '00000000-0000-0000-0000-00000000f502';
  b2 uuid := '00000000-0000-0000-0000-00000000f503';
  x uuid := '00000000-0000-0000-0000-00000000f504';
  l uuid := '00000000-0000-0000-0000-00000000f5b1';
  i uuid := '00000000-0000-0000-0000-00000000f5a1';
  n jsonb;
begin
  -- Before anyone presses Buy, the shop cannot write first.
  perform pg_temp.expect_rule(format('select public.send_message(gen_random_uuid(), %L, %L, %L)',
    s, b2, 'Salem'), 'notOwner');

  insert into public.purchases (id, live_id, item_id, buyer_id, seller_id, price_millimes, position, status)
    values (gen_random_uuid(), l, i, b1, s, 25000, 1, 'reserved');
  insert into public.purchases (id, live_id, item_id, buyer_id, seller_id, price_millimes, position, status)
    values (gen_random_uuid(), l, i, b2, s, 25000, 2, 'backup');

  if (select count(*) from public.notifications where user_id = s and kind = 'buy_request') <> 2 then
    raise exception 'one buy_request per press';
  end if;
  select data into n from public.notifications
    where user_id = s and kind = 'buy_request' and data->>'buyer_id' = b1::text;
  if n->>'buyer_name' <> 'Mariem' or n->>'buyer_phone' <> '+21622123456'
     or n->>'title' <> 'Jebba' or (n->>'code')::int <> 1
     or (n->>'amount_millimes')::int <> 25000 or (n->>'position')::int <> 1 then
    raise exception 'buy_request data: %', n;
  end if;
  select data into n from public.notifications
    where user_id = s and kind = 'buy_request' and data->>'buyer_id' = b2::text;
  if n->>'buyer_phone' <> '+21650111222' or (n->>'position')::int <> 2 then
    raise exception 'phone from the address: %', n;
  end if;
  if public.notification_group('buy_request') <> 'selling' then
    raise exception 'group';
  end if;

  -- The shop can now write first to the backup buyer, not to a stranger.
  perform public.send_message(gen_random_uuid(), s, b2, 'Salem, mazelt theb el jebba?');
  perform pg_temp.expect_rule(format('select public.send_message(gen_random_uuid(), %L, %L, %L)',
    s, x, 'Salem'), 'notOwner');

end;
$$;

-- A buyer reads only their own notifications: the phone stays with the seller.
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f503', true);
set local role authenticated;
do $$
begin
  if (select count(*) from public.notifications where kind = 'buy_request') <> 0 then
    raise exception 'buyer sees the seller notifications';
  end if;
end;
$$;
reset role;
rollback;
