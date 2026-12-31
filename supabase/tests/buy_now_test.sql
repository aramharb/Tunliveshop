-- Buy Now rules (FE-31, FE-32) on a local Postgres 16. See supabase/README.md.
\set ON_ERROR_STOP on
insert into auth.users values ('00000000-0000-0000-0000-0000000000a1'),('00000000-0000-0000-0000-0000000000b1'),('00000000-0000-0000-0000-0000000000b2'),('00000000-0000-0000-0000-0000000000b3'),('00000000-0000-0000-0000-0000000000b4');
insert into public.profiles (id, display_name, is_seller) select id, 'u', id = '00000000-0000-0000-0000-0000000000a1' from auth.users;
insert into public.items (id, seller_id, title, category, price_millimes, stock, status) values
 ('10000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-0000000000a1','Jacket','hwayej',15000,1,'active'),
 ('10000000-0000-0000-0000-000000000002','00000000-0000-0000-0000-0000000000a1','Free','hwayej',0,1,'draft');
select code from public.items order by code;
update public.items set code = 99 where code = 1;
select code from public.items order by code;
insert into public.lives (id, seller_id, title, category, status) values ('20000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-0000000000a1','L','hwayej','live');
select public.pin_item('20000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-0000000000a1');
do $$ begin
  perform public.pin_item('20000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000002','00000000-0000-0000-0000-0000000000a1');
  raise exception 'should have failed';
exception when sqlstate 'P0001' then raise notice 'pin refused: %', sqlerrm; end $$;
select status, position from public.buy_now('30000000-0000-0000-0000-000000000001','20000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-0000000000b1');
select status, position from public.buy_now('30000000-0000-0000-0000-000000000001','20000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-0000000000b1');
select status, position from public.buy_now('30000000-0000-0000-0000-000000000002','20000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-0000000000b2');
select status, position from public.buy_now('30000000-0000-0000-0000-000000000003','20000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-0000000000b3');
do $$ begin
  perform public.buy_now('30000000-0000-0000-0000-000000000004','20000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-0000000000b4');
  raise exception 'should have failed';
exception when sqlstate 'P0001' then raise notice 'fourth: %', sqlerrm; end $$;
select stock from public.items where code = 1;
select public.pass_to_next('30000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-0000000000a1');
select position, status from public.purchases order by position;
select public.pass_to_next('30000000-0000-0000-0000-000000000002','00000000-0000-0000-0000-0000000000a1');
select public.pass_to_next('30000000-0000-0000-0000-000000000003','00000000-0000-0000-0000-0000000000a1');
select stock from public.items where code = 1;
-- These rows are committed: off sale, so they stay out of the later tests' lists.
update public.profiles set is_seller = false where id = '00000000-0000-0000-0000-0000000000a1';
