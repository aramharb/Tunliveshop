-- P1-12: an expired reservation returns stock and passes to the next buyer in
-- line; the seller confirms or cancels with a reason.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000f001'), ('00000000-0000-0000-0000-00000000f002'),
  ('00000000-0000-0000-0000-00000000f003');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000f001', 'Seller', true),
  ('00000000-0000-0000-0000-00000000f002', 'B1', false),
  ('00000000-0000-0000-0000-00000000f003', 'B2', false);
insert into public.addresses (id, user_id, recipient_name, phone, governorate, delegation, street)
values ('00000000-0000-0000-0000-00000000f0d1', '00000000-0000-0000-0000-00000000f002', 'Yassine', '+21622123456', 'ariana', 'Ariana Ville', 'Nahj 12');
insert into public.items (id, seller_id, title, category, price_millimes, stock, status, selling_method)
values
  ('00000000-0000-0000-0000-00000000f0a1', '00000000-0000-0000-0000-00000000f001', 'Last one', 'hwayej', 30000, 1, 'active', 'fixed_price'),
  ('00000000-0000-0000-0000-00000000f0a2', '00000000-0000-0000-0000-00000000f001', 'Many', 'hwayej', 10000, 4, 'active', 'fixed_price');
insert into public.lives (id, seller_id, title, category, status)
  values ('00000000-0000-0000-0000-00000000f0b1', '00000000-0000-0000-0000-00000000f001', 'L', 'hwayej', 'live');

do $$
declare
  l uuid := '00000000-0000-0000-0000-00000000f0b1';
  s uuid := '00000000-0000-0000-0000-00000000f001';
  b1 uuid := '00000000-0000-0000-0000-00000000f002';
  b2 uuid := '00000000-0000-0000-0000-00000000f003';
  a1 uuid := '00000000-0000-0000-0000-00000000f0a1';
  a2 uuid := '00000000-0000-0000-0000-00000000f0a2';
  o1 uuid;
  o2 uuid;
  v public.order_summaries;
begin
  perform public.buy_now(gen_random_uuid(), l, a1, b1); -- last unit
  perform public.buy_now(gen_random_uuid(), l, a1, b2); -- backup
  perform public.buy_now(gen_random_uuid(), l, a2, b1); -- stock 4 -> 3
  select id into o1 from public.orders where live_id = l and buyer_id = b1;

  -- Nothing expires while the live is on.
  if public.expire_orders() <> 0 then raise exception 'expired during live'; end if;
  -- The live ended 25 h ago; the window is 24 h.
  update public.lives set status = 'ended', ended_at = now() - interval '25 hours' where id = l;
  update public.orders set created_at = now() - interval '26 hours' where id = o1;
  if public.expire_orders() <> 1 then raise exception 'not expired'; end if;

  select * into v from public.order_summaries where id = o1;
  if v.status <> 'expired' or v.closed_at is null or v.item_count <> 2 then
    raise exception 'bad expired order: % %', v.status, v.item_count;
  end if;
  if (select stock from public.items where id = a2) <> 4 then raise exception 'stock not back'; end if;
  if (select stock from public.items where id = a1) <> 0 then raise exception 'last unit returned'; end if;
  -- b2 got the last unit, in a new order with a full window of its own.
  select id into o2 from public.orders where live_id = l and buyer_id = b2;
  select * into v from public.order_summaries where id = o2;
  if v.status <> 'open' or v.subtotal_millimes <> 30000 or v.confirm_by < now() + interval '23 hours' then
    raise exception 'next buyer not served: % %', v.status, v.confirm_by;
  end if;
  if public.expire_orders() <> 0 then raise exception 'next buyer expired at once'; end if;

  -- Confirm only an order the buyer sent; only its seller.
  begin
    perform public.confirm_order(o2, s);
    raise exception 'confirmed an open order';
  exception when raise_exception then if sqlerrm <> 'wrongOrderStatus' then raise; end if;
  end;
  -- b1 buys again after the expiry: a new order; send it and confirm it.
  update public.lives set status = 'live', ended_at = null where id = l;
  perform public.buy_now(gen_random_uuid(), l, a2, b1);
  select id into o1 from public.orders where live_id = l and buyer_id = b1 and status = 'open';
  perform public.checkout_order(o1, b1, '00000000-0000-0000-0000-00000000f0d1');
  begin
    perform public.confirm_order(o1, b2);
    raise exception 'other user confirmed';
  exception when raise_exception then if sqlerrm <> 'notOwner' then raise; end if;
  end;
  perform public.confirm_order(o1, s);
  if (select status from public.orders where id = o1) <> 'confirmed' then raise exception 'not confirmed'; end if;
  if (select count(*) from public.orders where live_id = l and buyer_id = b1) <> 2 then
    raise exception 'history lost';
  end if;

  -- Cancel needs a reason; the product goes back to stock.
  begin
    perform public.cancel_order(o1, s, ' x ');
    raise exception 'empty reason accepted';
  exception when raise_exception then if sqlerrm <> 'invalidReason' then raise; end if;
  end;
  perform public.cancel_order(o1, s, ' Ma jawbech ');
  select * into v from public.order_summaries where id = o1;
  if v.status <> 'cancelled' or v.cancel_reason <> 'Ma jawbech' or v.item_count <> 1 then
    raise exception 'bad cancel';
  end if;
  if (select stock from public.items where id = a2) <> 4 then raise exception 'stock not back after cancel'; end if;
  begin
    perform public.cancel_order(o1, s, 'again');
    raise exception 'cancelled twice';
  exception when raise_exception then if sqlerrm <> 'wrongOrderStatus' then raise; end if;
  end;
end $$;
rollback;
\echo order_lifecycle ok
