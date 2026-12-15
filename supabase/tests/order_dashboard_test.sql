-- P2-02: partial cancellation and private seller notes.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000d001'), ('00000000-0000-0000-0000-00000000d002'),
  ('00000000-0000-0000-0000-00000000d003');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000d001', 'Seller', true),
  ('00000000-0000-0000-0000-00000000d002', 'B1', false),
  ('00000000-0000-0000-0000-00000000d003', 'B2', false);
insert into public.addresses (id, user_id, recipient_name, phone, governorate, delegation, street)
values ('00000000-0000-0000-0000-00000000d0d1', '00000000-0000-0000-0000-00000000d002', 'Yassine', '+21622123456', 'ariana', 'Ariana Ville', 'Nahj 12');
insert into public.items (id, seller_id, title, category, price_millimes, stock, status, selling_method, code)
values
  ('00000000-0000-0000-0000-00000000d0a1', '00000000-0000-0000-0000-00000000d001', 'A', 'hwayej', 30000, 1, 'active', 'fixed_price', null),
  ('00000000-0000-0000-0000-00000000d0a2', '00000000-0000-0000-0000-00000000d001', 'B', 'hwayej', 10000, 3, 'active', 'fixed_price', null);
insert into public.lives (id, seller_id, title, category, status) values
  ('00000000-0000-0000-0000-00000000d0b1', '00000000-0000-0000-0000-00000000d001', 'L1', 'hwayej', 'live');

create function pg_temp.expect_rule(p_sql text, p_code text) returns void language plpgsql as $$
begin
  execute p_sql;
  raise exception 'expected % from %', p_code, p_sql;
exception when sqlstate 'P0001' then
  if sqlerrm <> p_code then raise exception 'expected % got % from %', p_code, sqlerrm, p_sql; end if;
end $$;

do $$
declare
  s uuid := '00000000-0000-0000-0000-00000000d001';
  b1 uuid := '00000000-0000-0000-0000-00000000d002';
  b2 uuid := '00000000-0000-0000-0000-00000000d003';
  l uuid := '00000000-0000-0000-0000-00000000d0b1';
  a1 uuid := '00000000-0000-0000-0000-00000000d0a1';
  a2 uuid := '00000000-0000-0000-0000-00000000d0a2';
  pa uuid := gen_random_uuid();
  pb uuid := gen_random_uuid();
  o uuid;
  o2 uuid;
  v public.order_summaries;
begin
  perform public.buy_now(pa, l, a1, b1); -- last unit of A
  perform public.buy_now(gen_random_uuid(), l, a1, b2); -- b2 waits for A
  perform public.buy_now(pb, l, a2, b1);
  select id into o from public.orders where buyer_id = b1;
  perform public.checkout_order(o, b1, '00000000-0000-0000-0000-00000000d0d1');

  perform pg_temp.expect_rule(format('select public.cancel_order_line(%L, %L, %L, %L)', o, pa, b1, 'nope'), 'notOwner');
  perform pg_temp.expect_rule(format('select public.cancel_order_line(%L, %L, %L, %L)', o, pa, s, 'x'), 'invalidReason');
  perform public.cancel_order_line(o, pa, s, 'Fih 3ib');
  select * into v from public.order_summaries where id = o;
  -- One line left; the sent order goes back to the buyer for the new amount.
  if v.item_count <> 1 or v.subtotal_millimes <> 10000 or v.status <> 'open' then
    raise exception 'after line cancel: % % %', v.item_count, v.subtotal_millimes, v.status;
  end if;
  -- A went to b2.
  select id into o2 from public.orders where buyer_id = b2;
  if (select subtotal_millimes from public.order_summaries where id = o2) <> 30000 then
    raise exception 'next buyer did not get A';
  end if;
  if (select note from public.order_events where order_id = o order by id desc limit 1)
     <> format('#%s: Fih 3ib', (select code from public.items where id = a1)) then
    raise exception 'line cancel not in history';
  end if;
  perform pg_temp.expect_rule(format('select public.cancel_order_line(%L, %L, %L, %L)', o, pb, s, 'Fih 3ib'), 'lastLine');

  insert into public.order_notes (order_id, seller_id, note) values (o, s, 'Lef bel carton');
end $$;

-- Only the seller sees or writes the note; the buyer reads the order, not the note.
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000d002', true);
do $$ begin
  if (select count(*) from public.order_notes) <> 0 then raise exception 'buyer sees the note'; end if;
  if (select count(*) from public.orders) = 0 then raise exception 'buyer lost the order'; end if;
  begin
    insert into public.order_notes (order_id, seller_id, note)
      select id, '00000000-0000-0000-0000-00000000d002', 'hack' from public.orders limit 1;
    raise exception 'buyer wrote a note';
  exception when insufficient_privilege then null;
  end;
end $$;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000d001', true);
do $$ begin
  if (select note from public.order_notes) <> 'Lef bel carton' then raise exception 'seller lost the note'; end if;
  update public.order_notes set note = 'Lef bel papier';
end $$;
reset role;
rollback;
