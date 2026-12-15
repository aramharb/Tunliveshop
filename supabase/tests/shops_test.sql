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
select 'shops_test passed' as result;
rollback;
