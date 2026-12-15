-- P2-10: the database writes a notification for each event, to the right
-- person, unless their preferences turn that group off.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000b101'), ('00000000-0000-0000-0000-00000000b102'),
  ('00000000-0000-0000-0000-00000000b103');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000b101', 'Seller', true),
  ('00000000-0000-0000-0000-00000000b102', 'B1', false),
  ('00000000-0000-0000-0000-00000000b103', 'B2', false);
insert into public.shops (seller_id, name) values ('00000000-0000-0000-0000-00000000b101', 'Fripe');
insert into public.follows (follower_id, seller_id) values
  ('00000000-0000-0000-0000-00000000b102', '00000000-0000-0000-0000-00000000b101'),
  ('00000000-0000-0000-0000-00000000b103', '00000000-0000-0000-0000-00000000b101');
-- B2 turned off live alerts.
insert into public.notification_prefs (user_id, lives) values
  ('00000000-0000-0000-0000-00000000b103', false);
insert into public.items (id, seller_id, title, category, price_millimes, stock, status, selling_method)
values ('00000000-0000-0000-0000-00000000b1a1', '00000000-0000-0000-0000-00000000b101',
  'Sac', 'hwayej', 10000, 3, 'active', 'auction');
insert into public.lives (id, seller_id, title, category, status) values
  ('00000000-0000-0000-0000-00000000b1b1', '00000000-0000-0000-0000-00000000b101', 'Fripe', 'women', 'scheduled');

create function pg_temp.count(p_user text, p_kind text) returns bigint language sql as $$
  select count(*) from public.notifications where user_id = p_user::uuid and kind::text = p_kind
$$;

do $$
declare
  s text := '00000000-0000-0000-0000-00000000b101';
  b1 text := '00000000-0000-0000-0000-00000000b102';
  b2 text := '00000000-0000-0000-0000-00000000b103';
  l uuid := '00000000-0000-0000-0000-00000000b1b1';
  i uuid := '00000000-0000-0000-0000-00000000b1a1';
  a uuid := gen_random_uuid();
  o uuid := gen_random_uuid();
  ap uuid := gen_random_uuid();
begin
  update public.lives set status = 'live' where id = l;
  update public.lives set viewer_count = 3 where id = l;
  if pg_temp.count(b1, 'followed_live') <> 1 or pg_temp.count(b2, 'followed_live') <> 0 then
    raise exception 'followed_live';
  end if;

  -- Buy Now held, then a backup moved up.
  insert into public.purchases (id, live_id, item_id, buyer_id, seller_id, price_millimes, position, status)
    values (gen_random_uuid(), l, i, b1::uuid, s::uuid, 10000, 1, 'reserved');
  insert into public.purchases (id, live_id, item_id, buyer_id, seller_id, price_millimes, position, status)
    values (gen_random_uuid(), l, i, b2::uuid, s::uuid, 10000, 2, 'backup');
  if pg_temp.count(b1, 'purchase_confirmed') <> 1 or pg_temp.count(b2, 'purchase_confirmed') <> 0 then
    raise exception 'purchase';
  end if;
  update public.purchases set status = 'reserved' where buyer_id = b2::uuid;
  if pg_temp.count(b2, 'purchase_confirmed') <> 1 then raise exception 'moved up'; end if;

  -- B1 leads, B2 outbids, B2 wins.
  insert into public.auctions (id, live_id, item_id, seller_id, start_price_millimes,
    min_increment_millimes, mode, ends_at, highest_bid_millimes, highest_bidder_id)
    values (a, l, i, s::uuid, 10000, 1000, 'standard', now() + interval '1 minute', 10000, b1::uuid);
  update public.auctions set highest_bid_millimes = 11000, highest_bidder_id = b2::uuid where id = a;
  update public.auctions set status = 'sold' where id = a;
  if pg_temp.count(b1, 'outbid') <> 1 or pg_temp.count(b2, 'outbid') <> 0
    or pg_temp.count(b2, 'auction_won') <> 1 then
    raise exception 'auction';
  end if;

  -- Order history: the seller's step goes to the buyer, the buyer's to the seller.
  -- The Buy Now above opened B1's order.
  select id into o from public.orders where live_id = l and buyer_id = b1::uuid;
  if pg_temp.count(b1, 'order_update') <> 0 then raise exception 'open order told'; end if;
  insert into public.order_events (order_id, status, actor_id) values (o, 'confirmed', s::uuid);
  insert into public.order_events (order_id, status, actor_id) values (o, 'completed', b1::uuid);
  if pg_temp.count(b1, 'order_update') <> 1 or pg_temp.count(s, 'order_update') <> 1 then
    raise exception 'order_update';
  end if;
  if (select data->>'status' from public.notifications
      where user_id = b1::uuid and kind = 'order_update') <> 'confirmed' then
    raise exception 'order data';
  end if;

  -- Low stock: 3 -> 2 says nothing, 2 -> 1 tells the seller.
  update public.items set stock = 2 where id = i;
  update public.items set stock = 1 where id = i;
  if pg_temp.count(s, 'low_stock') <> 1 then raise exception 'low_stock'; end if;

  -- Seller application answered.
  perform public.submit_seller_application(ap, b2::uuid, 'Fripe B2', '+21698123456', 'tunis',
    'individual', null, null, b2 || '/f.jpg', b2 || '/b.jpg', null);
  perform public.review_seller_application(ap, false, 'Taswira mech wadh7a');
  if pg_temp.count(b2, 'application_reviewed') <> 1 then raise exception 'application'; end if;
end $$;

-- Each user reads and marks read only their own; prefs are their own.
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000b102', true);
do $$ begin
  if exists (select 1 from public.notifications where user_id <> '00000000-0000-0000-0000-00000000b102') then
    raise exception 'sees others';
  end if;
  update public.notifications set read_at = now();
  if exists (select 1 from public.notifications where read_at is null) then raise exception 'not read'; end if;
  begin
    update public.notifications set kind = 'outbid';
    raise exception 'changed kind';
  exception when insufficient_privilege then null;
  end;
  insert into public.notification_prefs (user_id, auctions) values ('00000000-0000-0000-0000-00000000b102', false);
  insert into public.device_tokens (fcm_token, user_id, platform)
    values ('token-0123456789', '00000000-0000-0000-0000-00000000b102', 'android');
end $$;
reset role;
do $$ begin
  if (select count(*) from public.notifications where read_at is not null) <>
     (select count(*) from public.notifications where user_id = '00000000-0000-0000-0000-00000000b102') then
    raise exception 'marked others read';
  end if;
end $$;
rollback;
