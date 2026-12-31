-- A new account creates its own profile, but never as a seller.
\set ON_ERROR_STOP on
begin;
insert into auth.users (id) values
  ('c0000000-0000-0000-0000-000000000001'), ('c0000000-0000-0000-0000-000000000002');
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"c0000000-0000-0000-0000-000000000001"}', true);
select set_config('request.jwt.claim.sub', 'c0000000-0000-0000-0000-000000000001', true);
do $$
begin
  if auth.uid() is distinct from 'c0000000-0000-0000-0000-000000000001'::uuid then
    raise exception 'test is not signed in';
  end if;
  begin
    insert into public.profiles (id, display_name, is_seller) values (auth.uid(), 'Voleur', true);
    raise exception 'a new account made itself a seller';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.profiles (id, display_name)
    values ('c0000000-0000-0000-0000-000000000002', 'Autre');
    raise exception 'wrote the profile of someone else';
  exception when insufficient_privilege then null;
  end;
  insert into public.profiles (id, display_name, username) values (auth.uid(), 'Mariem', 'mariem_x');
  if public.is_seller(auth.uid()) then raise exception 'new profile is a seller'; end if;
  begin
    update public.profiles set is_seller = true where id = auth.uid();
    raise exception 'an account made itself a seller by update';
  exception when insufficient_privilege then null;
  end;
end $$;
rollback;
select 'profile_insert_test passed' as result;
