-- P3-11: the seller reads their followers and the shares of their lives.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000fb01'), ('00000000-0000-0000-0000-00000000fb02'),
  ('00000000-0000-0000-0000-00000000fb03');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000fb01', 'Seller', true),
  ('00000000-0000-0000-0000-00000000fb02', 'Buyer', false),
  ('00000000-0000-0000-0000-00000000fb03', 'Other', true);
insert into public.shops (seller_id, name) values
  ('00000000-0000-0000-0000-00000000fb01', 'Fripe'), ('00000000-0000-0000-0000-00000000fb03', 'Okhra');
insert into public.lives (id, seller_id, title, category, status) values
  ('00000000-0000-0000-0000-00000000fbb1', '00000000-0000-0000-0000-00000000fb01', 'L1', 'women', 'live');
insert into public.follows (follower_id, seller_id) values
  ('00000000-0000-0000-0000-00000000fb02', '00000000-0000-0000-0000-00000000fb01'),
  ('00000000-0000-0000-0000-00000000fb02', '00000000-0000-0000-0000-00000000fb03');

set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000fb02', true);
insert into public.live_shares (live_id, user_id)
values ('00000000-0000-0000-0000-00000000fbb1', '00000000-0000-0000-0000-00000000fb02');
do $$
begin
  begin
    insert into public.live_shares (live_id, user_id)
    values ('00000000-0000-0000-0000-00000000fbb1', '00000000-0000-0000-0000-00000000fb03');
    raise exception 'shared for someone else';
  exception when insufficient_privilege then null;
  end;
end $$;

select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000fb01', true);
do $$
begin
  if (select count(*) from public.follows) <> 1 then raise exception 'own followers only'; end if;
  if (select count(*) from public.live_shares) <> 1 then raise exception 'live shares'; end if;
end $$;

select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000fb03', true);
do $$
begin
  if exists (select 1 from public.live_shares) then raise exception 'other seller sees shares'; end if;
  if (select count(*) from public.follows) <> 1 then raise exception 'other seller followers'; end if;
end $$;
reset role;
rollback;
\echo live stats ok
