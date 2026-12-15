-- P2-06: cancellation requests, problem reports, returns, disputes, refunds.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000f001'), ('00000000-0000-0000-0000-00000000f002'),
  ('00000000-0000-0000-0000-00000000f003');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000f001', 'Seller', true),
  ('00000000-0000-0000-0000-00000000f002', 'B1', false),
  ('00000000-0000-0000-0000-00000000f003', 'B2', false);
insert into public.shops (seller_id, name) values ('00000000-0000-0000-0000-00000000f001', 'Fripe');
insert into public.addresses (id, user_id, recipient_name, phone, governorate, delegation, street)
values ('00000000-0000-0000-0000-00000000f0d1', '00000000-0000-0000-0000-00000000f002', 'Yassine', '+21622123456', 'ariana', 'Ariana Ville', 'Nahj 12');
insert into public.items (id, seller_id, title, category, price_millimes, stock, status, selling_method, code)
values
  ('00000000-0000-0000-0000-00000000f0a1', '00000000-0000-0000-0000-00000000f001', 'A', 'hwayej', 30000, 5, 'active', 'fixed_price', null),
  ('00000000-0000-0000-0000-00000000f0a2', '00000000-0000-0000-0000-00000000f001', 'B', 'hwayej', 10000, 5, 'active', 'fixed_price', null);
insert into public.lives (id, seller_id, title, category, status) values
  ('00000000-0000-0000-0000-00000000f0b1', '00000000-0000-0000-0000-00000000f001', 'L1', 'hwayej', 'live');

create function pg_temp.expect_rule(p_sql text, p_code text) returns void language plpgsql as $$
begin
  execute p_sql;
  raise exception 'expected % from %', p_code, p_sql;
exception when sqlstate 'P0001' then
  if sqlerrm <> p_code then raise exception 'expected % got % from %', p_code, sqlerrm, p_sql; end if;
end $$;

do $$
declare
  s uuid := '00000000-0000-0000-0000-00000000f001';
  b1 uuid := '00000000-0000-0000-0000-00000000f002';
  b2 uuid := '00000000-0000-0000-0000-00000000f003';
  l uuid := '00000000-0000-0000-0000-00000000f0b1';
  pa uuid := gen_random_uuid();
  pb uuid := gen_random_uuid();
  o uuid;
  r1 uuid := gen_random_uuid();
  r2 uuid := gen_random_uuid();
  r3 uuid := gen_random_uuid();
  r4 uuid := gen_random_uuid();
  v public.order_requests;
begin
  perform public.buy_now(pa, l, '00000000-0000-0000-0000-00000000f0a1', b1);
  perform public.buy_now(pb, l, '00000000-0000-0000-0000-00000000f0a2', b1);
  select id into o from public.orders where buyer_id = b1;
  perform public.checkout_order(o, b1, '00000000-0000-0000-0000-00000000f0d1');

  -- Wrong person, wrong reason, a report before delivery.
  perform pg_temp.expect_rule(format(
    'select public.open_order_request(%L, %L, %L, ''cancel_line'', ''mistake'', %L, ''Ghalta'', ''{}'', false)',
    r1, o, b2, pa), 'notFound');
  perform pg_temp.expect_rule(format(
    'select public.open_order_request(%L, %L, %L, ''cancel_line'', ''damaged'', %L, ''Ghalta'', ''{}'', false)',
    r1, o, b1, pa), 'invalidReason');
  perform pg_temp.expect_rule(format(
    'select public.open_order_request(%L, %L, %L, ''report'', ''damaged'', null, ''Mkasra'', ''{}'', true)',
    r1, o, b1), 'wrongOrderStatus');

  -- One product out: the seller accepts, the line is cancelled.
  v := public.open_order_request(r1, o, b1, 'cancel_line', 'mistake', pa, 'Ghalta fel mesure', '{}', false);
  if v.status <> 'pending' or v.seller_id <> s then raise exception 'open: %', v; end if;
  -- Retry returns the same request; a second one is refused.
  if (public.open_order_request(r1, o, b1, 'cancel_line', 'mistake', pa, 'x', '{}', false)).id <> r1 then
    raise exception 'not idempotent';
  end if;
  perform pg_temp.expect_rule(format(
    'select public.open_order_request(%L, %L, %L, ''cancel_order'', ''changed_mind'', null, ''Ma n7ebch'', ''{}'', false)',
    r2, o, b1), 'requestOpen');
  perform pg_temp.expect_rule(format('select public.answer_order_request(%L, %L, false, ''x'')', r1, s), 'invalidReason');
  perform pg_temp.expect_rule(format('select public.answer_order_request(%L, %L, true, null)', r1, b1), 'notOwner');
  v := public.answer_order_request(r1, s, true, null);
  if v.status <> 'resolved' then raise exception 'line answer: %', v.status; end if;
  if (select status from public.purchases where id = pa) <> 'released' then raise exception 'line not cancelled'; end if;
  if (select item_count from public.order_summaries where id = o) <> 1 then raise exception 'count'; end if;

  -- Cancel the whole order: refused, then the buyer escalates.
  perform public.checkout_order(o, b1, '00000000-0000-0000-0000-00000000f0d1');
  perform public.open_order_request(r2, o, b1, 'cancel_order', 'changed_mind', null, 'Ma n7ebch', '{}', false);
  perform pg_temp.expect_rule(format('select public.escalate_order_request(%L, %L)', r2, b1), 'wrongOrderStatus');
  perform public.answer_order_request(r2, s, false, 'Deja t7adhret');
  perform public.escalate_order_request(r2, b1);
  if (select status from public.order_requests where id = r2) <> 'disputed' then raise exception 'dispute'; end if;
  -- The order is not cancelled; the owner settles the dispute by hand.
  update public.order_requests set status = 'resolved' where id = r2;

  -- Deliver, then a damaged-product report with a return and a refund.
  perform public.confirm_order(o, s);
  perform public.advance_order(o, s, 'preparing');
  perform public.advance_order(o, s, 'ready');
  perform public.advance_order(o, s, 'shipped');
  perform public.advance_order(o, s, 'delivered', null, 17000, 'courier');
  perform pg_temp.expect_rule(format(
    'select public.open_order_request(%L, %L, %L, ''report'', ''damaged'', null, ''Mkasra'', %L, true)',
    r3, o, b1, array['1','2','3','4','5','6']), 'invalidRequest');
  v := public.open_order_request(r3, o, b1, 'report', 'damaged', pb, 'Mkasra fel jnab', array['p1.jpg'], true);
  if not v.wants_return or v.photo_urls <> array['p1.jpg'] then raise exception 'report: %', v; end if;
  perform public.withdraw_order_request(r3, b1);
  v := public.open_order_request(r4, o, b1, 'report', 'damaged', pb, 'Mkasra fel jnab', array['p1.jpg'], true);
  v := public.answer_order_request(r4, s, true, 'Sorry, rajja3ha');
  if v.status <> 'accepted' then raise exception 'report answer: %', v.status; end if;
  if (select status from public.orders where id = o) <> 'returning' then raise exception 'not returning'; end if;
  if (select status from public.order_events where order_id = o order by id desc limit 1) <> 'returning' then
    raise exception 'return not in history';
  end if;
  perform pg_temp.expect_rule(format('select public.resolve_order_request(%L, %L, 999999, null)', r4, s), 'invalidRequest');
  perform public.resolve_order_request(r4, s, 10000, 'Rajja3tlou el flous cash');
  select * into v from public.order_requests where id = r4;
  if v.status <> 'resolved' or v.refund_millimes <> 10000 then raise exception 'resolve: %', v; end if;

  -- The return window closes.
  update public.shops set return_window_days = 0 where seller_id = s;
  update public.orders set status = 'completed' where id = o;
  perform pg_temp.expect_rule(format(
    'select public.open_order_request(%L, %L, %L, ''report'', ''missing'', null, ''Na9es'', ''{}'', false)',
    gen_random_uuid(), o, b1), 'returnWindowClosed');

  insert into public.order_request_messages (request_id, author_id, body) values (r4, b1, 'Merci');
end $$;

-- Only the two sides read a request and its messages; nobody writes a request directly.
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f003', true);
do $$ begin
  if (select count(*) from public.order_requests) <> 0 then raise exception 'b2 sees requests'; end if;
  if (select count(*) from public.order_request_messages) <> 0 then raise exception 'b2 sees messages'; end if;
end $$;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f001', true);
do $$
declare r uuid;
begin
  if (select count(*) from public.order_requests) <> 4 then raise exception 'seller requests'; end if;
  select request_id into r from public.order_request_messages limit 1;
  insert into public.order_request_messages (request_id, author_id, body)
    values (r, '00000000-0000-0000-0000-00000000f001', 'Bsahtek');
  begin
    update public.order_requests set status = 'resolved';
    raise exception 'seller updated a request directly';
  exception when insufficient_privilege then null;
  end;
end $$;
reset role;
rollback;
