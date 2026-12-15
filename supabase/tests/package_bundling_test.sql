-- P4-05: orders of one seller from several lives join one package.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000f401'), ('00000000-0000-0000-0000-00000000f402');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000f401', 'Seller', true),
  ('00000000-0000-0000-0000-00000000f402', 'Mariem', false);
insert into public.shops (seller_id, name, default_delivery_fee_millimes)
  values ('00000000-0000-0000-0000-00000000f401', 'Boutique', 8000);
insert into public.shop_delivery_fees (seller_id, governorate, fee_millimes)
  values ('00000000-0000-0000-0000-00000000f401', 'sfax', 5000);
insert into public.addresses (id, user_id, recipient_name, phone, governorate, delegation, street)
values
  ('00000000-0000-0000-0000-00000000f4d1', '00000000-0000-0000-0000-00000000f402', 'Mariem', '+21622123456', 'ariana', 'Ariana Ville', 'Nahj el Yasmine 12'),
  ('00000000-0000-0000-0000-00000000f4d2', '00000000-0000-0000-0000-00000000f402', 'Mariem B', '+21622123456', 'ariana', 'ariana ville ', ' nahj el yasmine 12'),
  ('00000000-0000-0000-0000-00000000f4d3', '00000000-0000-0000-0000-00000000f402', 'Mariem', '+21622123456', 'sfax', 'Sfax Ville', 'Route Gremda');
insert into public.items (id, seller_id, title, category, price_millimes, stock, status, selling_method)
select ('00000000-0000-0000-0000-00000000f4a' || n)::uuid, '00000000-0000-0000-0000-00000000f401',
  'Item ' || n, 'hwayej', 10000 * n, 5, 'active', 'fixed_price'
from generate_series(1, 4) n;
insert into public.lives (id, seller_id, title, category, status)
select ('00000000-0000-0000-0000-00000000f4b' || n)::uuid, '00000000-0000-0000-0000-00000000f401',
  'Live ' || n, 'hwayej', 'live'
from generate_series(1, 4) n;

do $$
declare
  s uuid := '00000000-0000-0000-0000-00000000f401';
  b uuid := '00000000-0000-0000-0000-00000000f402';
  o1 uuid; o2 uuid; o3 uuid; o4 uuid;
  r public.order_summaries;
  x public.orders;
begin
  perform public.buy_now(gen_random_uuid(), '00000000-0000-0000-0000-00000000f4b1', '00000000-0000-0000-0000-00000000f4a1', b);
  perform public.buy_now(gen_random_uuid(), '00000000-0000-0000-0000-00000000f4b2', '00000000-0000-0000-0000-00000000f4a2', b);
  perform public.buy_now(gen_random_uuid(), '00000000-0000-0000-0000-00000000f4b3', '00000000-0000-0000-0000-00000000f4a3', b);
  perform public.buy_now(gen_random_uuid(), '00000000-0000-0000-0000-00000000f4b4', '00000000-0000-0000-0000-00000000f4a4', b);
  select id into o1 from public.orders where live_id = '00000000-0000-0000-0000-00000000f4b1';
  select id into o2 from public.orders where live_id = '00000000-0000-0000-0000-00000000f4b2';
  select id into o3 from public.orders where live_id = '00000000-0000-0000-0000-00000000f4b3';
  select id into o4 from public.orders where live_id = '00000000-0000-0000-0000-00000000f4b4';

  r := public.checkout_order(o1, b, '00000000-0000-0000-0000-00000000f4d1');
  if r.delivery_fee_millimes <> 8000 then raise exception 'lead pays: %', r.delivery_fee_millimes; end if;

  -- Same address, written differently: joins the package, no delivery fee.
  r := public.checkout_order(o2, b, '00000000-0000-0000-0000-00000000f4d2');
  select * into x from public.orders where id = o2;
  if x.package_lead_id <> o1 or r.delivery_fee_millimes <> 0 or r.total_millimes <> 20000 then
    raise exception 'joined: % % %', x.package_lead_id, r.delivery_fee_millimes, r.total_millimes;
  end if;

  -- Another address: its own package.
  r := public.checkout_order(o3, b, '00000000-0000-0000-0000-00000000f4d3');
  select * into x from public.orders where id = o3;
  if x.package_lead_id is not null or r.delivery_fee_millimes <> 5000 then
    raise exception 'other address: %', x;
  end if;

  -- The lead's shipment goes to the whole package.
  perform public.confirm_order(o1, s);
  perform public.set_shipment(o1, s, 'Aramex', 'TN1', 1);
  select * into x from public.orders where id = o2;
  if x.carrier <> 'Aramex' or x.tracking_number <> 'TN1' then raise exception 'shipment copied: %', x; end if;

  r := public.checkout_order(o4, b, '00000000-0000-0000-0000-00000000f4d1');
  select * into x from public.orders where id = o4;
  if x.package_lead_id <> o1 or x.tracking_number <> 'TN1' then raise exception 'joins confirmed lead: %', x; end if;

  -- The lead is cancelled before it leaves: the oldest joined order leads
  -- and pays the fee; the others follow it.
  update public.orders set status = 'cancelled', cancel_reason = 'test', closed_at = now() where id = o1;
  select * into x from public.orders where id = o2;
  if x.package_lead_id is not null or x.delivery_fee_millimes <> 8000 then
    raise exception 'promoted: %', x;
  end if;
  if (select package_lead_id from public.orders where id = o4) <> o2 then raise exception 'follows new lead'; end if;
  if (select package_lead_id from public.orders where id = o1) is not null then raise exception 'cancelled leaves'; end if;
end;
$$;
rollback;
