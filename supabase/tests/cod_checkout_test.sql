-- P1-11: order total = subtotal + delivery fee; confirm sends it to the seller.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000e001'), ('00000000-0000-0000-0000-00000000e002'),
  ('00000000-0000-0000-0000-00000000e003');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000e001', 'Seller', true),
  ('00000000-0000-0000-0000-00000000e002', 'B1', false),
  ('00000000-0000-0000-0000-00000000e003', 'B2', false);
insert into public.shops (seller_id, name, default_delivery_fee_millimes)
  values ('00000000-0000-0000-0000-00000000e001', 'Boutique', 8000);
insert into public.shop_delivery_fees (seller_id, governorate, fee_millimes)
  values ('00000000-0000-0000-0000-00000000e001', 'sfax', 5000);
insert into public.addresses (id, user_id, recipient_name, phone, governorate, delegation, street)
values
  ('00000000-0000-0000-0000-00000000e0d1', '00000000-0000-0000-0000-00000000e002', 'Yassine', '+21622123456', 'ariana', 'Ariana Ville', 'Nahj el Yasmine 12'),
  ('00000000-0000-0000-0000-00000000e0d2', '00000000-0000-0000-0000-00000000e002', 'Yassine', '+21622123456', 'sfax', 'Sfax Ville', 'Route Gremda'),
  ('00000000-0000-0000-0000-00000000e0d3', '00000000-0000-0000-0000-00000000e003', 'Mariem', '+21622654321', 'sousse', 'Sousse Ville', 'Nahj 1');
insert into public.items (id, seller_id, title, category, price_millimes, stock, status, selling_method)
values
  ('00000000-0000-0000-0000-00000000e0a1', '00000000-0000-0000-0000-00000000e001', 'Jupe', 'hwayej', 15000, 5, 'active', 'fixed_price'),
  ('00000000-0000-0000-0000-00000000e0a2', '00000000-0000-0000-0000-00000000e001', 'Sac', 'hwayej', 25000, 5, 'active', 'fixed_price');
insert into public.lives (id, seller_id, title, category, status)
  values ('00000000-0000-0000-0000-00000000e0b1', '00000000-0000-0000-0000-00000000e001', 'L', 'hwayej', 'live');

do $$
declare
  l uuid := '00000000-0000-0000-0000-00000000e0b1';
  b1 uuid := '00000000-0000-0000-0000-00000000e002';
  b2 uuid := '00000000-0000-0000-0000-00000000e003';
  o uuid;
  s public.order_summaries;
begin
  perform public.buy_now(gen_random_uuid(), l, '00000000-0000-0000-0000-00000000e0a1', b1);
  select id into o from public.orders where live_id = l and buyer_id = b1;

  -- Someone else's order, or someone else's address: refused.
  begin
    perform public.checkout_order(o, b2, '00000000-0000-0000-0000-00000000e0d3');
    raise exception 'other buyer checked out';
  exception when raise_exception then if sqlerrm <> 'notFound' then raise; end if;
  end;
  begin
    perform public.checkout_order(o, b1, '00000000-0000-0000-0000-00000000e0d3');
    raise exception 'other address used';
  exception when raise_exception then if sqlerrm <> 'notFound' then raise; end if;
  end;

  s := public.checkout_order(o, b1, '00000000-0000-0000-0000-00000000e0d1');
  if s.status <> 'awaiting_seller' or s.delivery_fee_millimes <> 8000
     or s.total_millimes <> 15000 + 8000 or s.recipient_name <> 'Yassine'
     or s.governorate <> 'ariana' then
    raise exception 'bad checkout: % % %', s.status, s.delivery_fee_millimes, s.total_millimes;
  end if;
  begin
    perform public.checkout_order(o, b1, '00000000-0000-0000-0000-00000000e0d1');
    raise exception 'sent twice';
  exception when raise_exception then if sqlerrm <> 'orderNotOpen' then raise; end if;
  end;

  -- A product bought after checkout reopens the order; the Sfax fee applies.
  perform public.buy_now(gen_random_uuid(), l, '00000000-0000-0000-0000-00000000e0a2', b1);
  if (select status from public.orders where id = o) <> 'open' then
    raise exception 'not reopened';
  end if;
  s := public.checkout_order(o, b1, '00000000-0000-0000-0000-00000000e0d2');
  if s.total_millimes <> 15000 + 25000 + 5000 or s.confirmed_subtotal_millimes <> 40000 then
    raise exception 'bad second checkout: %', s.total_millimes;
  end if;

  -- An open order cannot hold half the checkout fields.
  begin
    update public.orders set status = 'awaiting_seller', street = null where id = o;
    raise exception 'incomplete order accepted';
  exception when check_violation then null;
  end;
end $$;
rollback;
\echo cod_checkout ok
