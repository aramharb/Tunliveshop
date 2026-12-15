-- P2-05: each person marks their own orders as seen, nobody else's.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000e001'), ('00000000-0000-0000-0000-00000000e002'),
  ('00000000-0000-0000-0000-00000000e003');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000e001', 'Seller', true),
  ('00000000-0000-0000-0000-00000000e002', 'B1', false),
  ('00000000-0000-0000-0000-00000000e003', 'B2', false);
insert into public.items (id, seller_id, title, category, price_millimes, stock, status, selling_method, code)
values ('00000000-0000-0000-0000-00000000e0a1', '00000000-0000-0000-0000-00000000e001', 'A', 'hwayej', 30000, 1, 'active', 'fixed_price', null);
insert into public.lives (id, seller_id, title, category, status) values
  ('00000000-0000-0000-0000-00000000e0b1', '00000000-0000-0000-0000-00000000e001', 'L1', 'hwayej', 'live');
select public.buy_now(gen_random_uuid(), '00000000-0000-0000-0000-00000000e0b1',
  '00000000-0000-0000-0000-00000000e0a1', '00000000-0000-0000-0000-00000000e002');

set local role authenticated;
-- The buyer marks the order seen, then again (upsert).
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000e002', true);
do $$ begin
  insert into public.order_reads (order_id, user_id)
    select id, '00000000-0000-0000-0000-00000000e002' from public.orders
  on conflict (order_id, user_id) do update set seen_at = now();
  insert into public.order_reads (order_id, user_id)
    select id, '00000000-0000-0000-0000-00000000e002' from public.orders
  on conflict (order_id, user_id) do update set seen_at = now();
  if (select count(*) from public.order_reads) <> 1 then raise exception 'buyer mark missing'; end if;
end $$;
-- Another buyer can't mark it nor see the buyer's mark.
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000e003', true);
do $$ begin
  if (select count(*) from public.order_reads) <> 0 then raise exception 'b2 sees b1 mark'; end if;
  begin
    insert into public.order_reads (order_id, user_id)
    insert into public.order_reads (order_id, user_id)
      values ((select id from public.orders limit 1), '00000000-0000-0000-0000-00000000e003');
    raise exception 'b2 marked an order not theirs';
  exception when insufficient_privilege or foreign_key_violation or not_null_violation then null;
  end;
end $$;
-- The seller keeps a mark of their own.
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000e001', true);
do $$ begin
  insert into public.order_reads (order_id, user_id)
    select id, '00000000-0000-0000-0000-00000000e001' from public.orders;
  if (select count(*) from public.order_reads) <> 1 then raise exception 'seller mark'; end if;
end $$;
reset role;
do $$ begin
  if (select count(*) from public.order_reads) <> 2 then raise exception 'two marks expected'; end if;
end $$;
rollback;
