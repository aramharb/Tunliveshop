begin;
insert into auth.users (id) values ('00000000-0000-0000-0000-00000000c501');
insert into public.profiles (id, display_name, is_seller)
  values ('00000000-0000-0000-0000-00000000c501', 'Lina', true);
insert into public.shops (seller_id, name, default_delivery_fee_millimes)
  values ('00000000-0000-0000-0000-00000000c501', 'Lina Fripe', 8000);
insert into public.shop_delivery_fees values
  ('00000000-0000-0000-0000-00000000c501', 'tunis', 5500);
do $$ begin
  if public.delivery_fee_for('00000000-0000-0000-0000-00000000c501', 'tunis') <> 5500
     or public.delivery_fee_for('00000000-0000-0000-0000-00000000c501', 'sfax') <> 8000 then
    raise exception 'wrong delivery fee';
  end if;
end $$;
do $$ begin
  insert into public.shop_delivery_fees values
    ('00000000-0000-0000-0000-00000000c501', 'sfax', 150000);
  raise exception 'fee above limit accepted';
exception when check_violation then null; end $$;
-- New or used: empty by default, one or both values, nothing else.
do $$
declare s constant uuid := '00000000-0000-0000-0000-00000000c501';
begin
  if (select conditions from public.shops where seller_id = s) <> '{}' then
    raise exception 'conditions should start empty';
  end if;
  update public.shops set conditions = '{second_hand}' where seller_id = s;
  update public.shops set conditions = '{brand_new,second_hand}' where seller_id = s;
end $$;
do $$ begin
  update public.shops set conditions = '{broken}';
  raise exception 'unknown condition accepted';
exception when invalid_text_representation then null; end $$;
do $$ begin
  update public.shops set conditions = '{NULL}';
  raise exception 'null condition accepted';
exception when check_violation then null; end $$;
select 'shops_test passed' as result;
rollback;
