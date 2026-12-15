-- P2-07: a seller keeps their own expenses; nobody else sees or adds them.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000a701'), ('00000000-0000-0000-0000-00000000a702');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000a701', 'Seller', true),
  ('00000000-0000-0000-0000-00000000a702', 'Buyer', false);

set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000a701', true);
do $$ begin
  insert into public.seller_expenses (seller_id, category, amount_millimes, note)
    values ('00000000-0000-0000-0000-00000000a701', 'delivery', 7000, 'Aramex');
  begin
    insert into public.seller_expenses (seller_id, category, amount_millimes)
      values ('00000000-0000-0000-0000-00000000a701', 'other', 0);
    raise exception 'zero expense accepted';
  exception when check_violation then null;
  end;
  if (select count(*) from public.seller_expenses) <> 1 then raise exception 'seller expense'; end if;
end $$;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000a702', true);
do $$ begin
  if (select count(*) from public.seller_expenses) <> 0 then raise exception 'buyer sees expenses'; end if;
  begin
    insert into public.seller_expenses (seller_id, category, amount_millimes)
      values ('00000000-0000-0000-0000-00000000a702', 'other', 100);
    raise exception 'buyer added an expense';
  exception when insufficient_privilege then null;
  end;
end $$;
reset role;
rollback;
