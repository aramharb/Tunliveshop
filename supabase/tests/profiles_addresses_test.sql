-- Run after the migrations on a local Postgres (see supabase/README.md).
begin;
insert into auth.users (id) values ('00000000-0000-0000-0000-00000000a901');
insert into public.profiles (id, display_name)
  values ('00000000-0000-0000-0000-00000000a901', 'Mariem');

-- Bad username refused.
do $$ begin
  update public.profiles set username = 'A b' where display_name = 'Mariem';
  raise exception 'bad username accepted';
exception when check_violation then null; end $$;

insert into public.addresses (id, user_id, recipient_name, phone, governorate, delegation, street)
values
  ('00000000-0000-0000-0000-00000000a9d1', '00000000-0000-0000-0000-00000000a901', 'Mariem', '+21698765432', 'monastir', 'Monastir', 'Rue 1');
insert into public.addresses (id, user_id, recipient_name, phone, governorate, delegation, street, created_at)
values
  ('00000000-0000-0000-0000-00000000a9d2', '00000000-0000-0000-0000-00000000a901', 'Mariem', '+21622123456', 'sfax', 'Sfax Ville', 'Rue 2', now() + interval '1 second');

do $$ declare d uuid; begin
  select id into d from public.addresses where is_default;
  if d <> '00000000-0000-0000-0000-00000000a9d1' then raise exception 'first address should be default'; end if;
end $$;

update public.addresses set is_default = true where id = '00000000-0000-0000-0000-00000000a9d2';
do $$ declare n int; d uuid; begin
  select count(*), max(id::text)::uuid into n, d from public.addresses where is_default;
  if n <> 1 or d <> '00000000-0000-0000-0000-00000000a9d2' then raise exception 'default not moved'; end if;
end $$;

delete from public.addresses where id = '00000000-0000-0000-0000-00000000a9d2';
do $$ declare d uuid; begin
  select id into d from public.addresses where is_default;
  if d is distinct from '00000000-0000-0000-0000-00000000a9d1' then raise exception 'default not promoted'; end if;
end $$;

-- Bad phone refused.
do $$ begin
  insert into public.addresses (user_id, recipient_name, phone, governorate, delegation, street)
  values ('00000000-0000-0000-0000-00000000a901', 'X', '+21612345678', 'tunis', 'Bab Bhar', 'Rue');
  raise exception 'bad phone accepted';
exception when check_violation then null; end $$;

select 'profiles_addresses_test passed' as result;
rollback;
