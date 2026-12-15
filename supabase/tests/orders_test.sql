-- P1-10: 2 purchases + 1 auction win make one order with the right subtotal.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000d001'), ('00000000-0000-0000-0000-00000000d002'),
  ('00000000-0000-0000-0000-00000000d003');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000d001', 'Seller', true),
  ('00000000-0000-0000-0000-00000000d002', 'B1', false),
  ('00000000-0000-0000-0000-00000000d003', 'B2', false);
insert into public.items (id, seller_id, title, category, price_millimes, stock, status, selling_method)
values
  ('00000000-0000-0000-0000-00000000d0a1', '00000000-0000-0000-0000-00000000d001', 'Jupe', 'hwayej', 15000, 3, 'active', 'fixed_price'),
  ('00000000-0000-0000-0000-00000000d0a2', '00000000-0000-0000-0000-00000000d001', 'Sac', 'hwayej', 25000, 1, 'active', 'fixed_price'),
  ('00000000-0000-0000-0000-00000000d0a3', '00000000-0000-0000-0000-00000000d001', 'Montre', 'tech', 20000, 1, 'active', 'auction');
insert into public.lives (id, seller_id, title, category, status)
  values ('00000000-0000-0000-0000-00000000d0b1', '00000000-0000-0000-0000-00000000d001', 'L', 'hwayej', 'live');

do $$
declare
  l uuid := '00000000-0000-0000-0000-00000000d0b1';
  b1 uuid := '00000000-0000-0000-0000-00000000d002';
  b2 uuid := '00000000-0000-0000-0000-00000000d003';
  a uuid;
  o public.order_summaries;
begin
  perform public.buy_now(gen_random_uuid(), l, '00000000-0000-0000-0000-00000000d0a1', b1);
  perform public.buy_now(gen_random_uuid(), l, '00000000-0000-0000-0000-00000000d0a2', b1);
  -- b2 waits in line for the bag: a backup is not in any order.
  perform public.buy_now('00000000-0000-0000-0000-00000000d0c9', l, '00000000-0000-0000-0000-00000000d0a2', b2);
  if exists (select 1 from public.orders where live_id = l and buyer_id = b2) then
    raise exception 'backup made an order';
  end if;

  select id into a from public.start_auction(l, '00000000-0000-0000-0000-00000000d0a3',
    '00000000-0000-0000-0000-00000000d001', 20000, 1000, 30, 'standard');
  perform public.place_bid(gen_random_uuid(), a, b1, 21000);
  update public.auctions set started_at = now() - interval '1 minute',
    ends_at = now() - interval '1 second' where id = a;
  perform public.close_auction(a);

  if (select count(*) from public.orders where live_id = l and buyer_id = b1) <> 1 then
    raise exception 'not one order';
  end if;
  select * into o from public.order_summaries where live_id = l and buyer_id = b1;
  if o.item_count <> 3 or o.subtotal_millimes <> 15000 + 25000 + 21000 then
    raise exception 'wrong order: % items, % millimes', o.item_count, o.subtotal_millimes;
  end if;
  if o.number < 10001 or o.status <> 'open' then raise exception 'bad number or status'; end if;

  -- Passing the bag to b2 moves that line into b2's own order.
  perform public.pass_to_next(
    (select id from public.purchases where live_id = l and buyer_id = b1
       and item_id = '00000000-0000-0000-0000-00000000d0a2'),
    '00000000-0000-0000-0000-00000000d001');
  select * into o from public.order_summaries where live_id = l and buyer_id = b1;
  if o.item_count <> 2 or o.subtotal_millimes <> 36000 then
    raise exception 'line not removed: %', o.subtotal_millimes;
  end if;
  select * into o from public.order_summaries where live_id = l and buyer_id = b2;
  if o.item_count <> 1 or o.subtotal_millimes <> 25000 then
    raise exception 'line not moved';
  end if;
end $$;

-- Only the buyer and the seller see an order. (Supabase grants table reads
-- to authenticated by default; RLS does the filtering.)
grant select on public.orders, public.purchases to authenticated;
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-00000000d003';
do $$ begin
  if (select count(*) from public.order_summaries) <> 1 then raise exception 'b2 sees other orders'; end if;
end $$;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-00000000d001';
do $$ begin
  if (select count(*) from public.order_summaries
      where live_id = '00000000-0000-0000-0000-00000000d0b1') <> 2 then
    raise exception 'seller does not see both orders';
  end if;
end $$;
rollback;
\echo orders ok
