begin;
insert into auth.users (id) values ('00000000-0000-0000-0000-00000000e101');
insert into public.profiles (id, display_name, is_seller)
  values ('00000000-0000-0000-0000-00000000e101', 'Lina', true);
insert into public.items (id, seller_id, title, category, price_millimes, stock, status)
values
  ('00000000-0000-0000-0000-00000000e1a1', '00000000-0000-0000-0000-00000000e101', 'Draft', 'hwayej', 0, 1, 'draft'),
  ('00000000-0000-0000-0000-00000000e1a2', '00000000-0000-0000-0000-00000000e101', 'Robe', 'hwayej', 45000, 1, 'active');
do $$ declare c1 int; c2 int; begin
  select code into c1 from public.items where id = '00000000-0000-0000-0000-00000000e1a1';
  select code into c2 from public.items where id = '00000000-0000-0000-0000-00000000e1a2';
  if c1 = c2 then raise exception 'codes not unique'; end if;
end $$;
-- Active product with price 0 refused.
do $$ begin
  insert into public.items (seller_id, title, category, price_millimes, stock)
  values ('00000000-0000-0000-0000-00000000e101', 'X', 'hwayej', 0, 1);
  raise exception 'active product without price accepted';
exception when check_violation then null; end $$;
-- A live, a purchase, then delete refused.
insert into public.lives (id, seller_id, title, category, status)
  values ('00000000-0000-0000-0000-00000000e1b1', '00000000-0000-0000-0000-00000000e101', 'L', 'hwayej', 'live');
insert into auth.users (id) values ('00000000-0000-0000-0000-00000000e102');
insert into public.profiles (id, display_name) values ('00000000-0000-0000-0000-00000000e102', 'Buyer');
select public.buy_now(gen_random_uuid(), '00000000-0000-0000-0000-00000000e1b1',
  '00000000-0000-0000-0000-00000000e1a2', '00000000-0000-0000-0000-00000000e102');
do $$ begin
  delete from public.items where id = '00000000-0000-0000-0000-00000000e1a2';
  raise exception 'delete of a bought product accepted';
exception when raise_exception then
  if sqlerrm <> 'itemHasSales' then raise; end if;
end $$;
-- Buying a draft is refused.
do $$ begin
  perform public.buy_now(gen_random_uuid(), '00000000-0000-0000-0000-00000000e1b1',
    '00000000-0000-0000-0000-00000000e1a1', '00000000-0000-0000-0000-00000000e102');
  raise exception 'draft bought';
exception when raise_exception then
  if sqlerrm <> 'notForSale' then raise; end if;
end $$;
-- The draft can be deleted.
delete from public.items where id = '00000000-0000-0000-0000-00000000e1a1';
select 'inventory_test passed' as result;
rollback;
