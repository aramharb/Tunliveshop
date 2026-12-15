-- P3-01: follows count on the shop, bookmarks and saved searches stay private.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000c301'), ('00000000-0000-0000-0000-00000000c302'),
  ('00000000-0000-0000-0000-00000000c303');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000c301', 'Seller', true),
  ('00000000-0000-0000-0000-00000000c302', 'Buyer', false),
  ('00000000-0000-0000-0000-00000000c303', 'Other', false);
insert into public.shops (seller_id, name) values ('00000000-0000-0000-0000-00000000c301', 'Fripe');
insert into public.items (id, seller_id, title, category, price_millimes, stock)
  values ('00000000-0000-0000-0000-00000000c311', '00000000-0000-0000-0000-00000000c301',
    'Jacket', 'clothes', 20000, 2);

set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000c302', true);
do $$ begin
  insert into public.follows (follower_id, seller_id)
    values ('00000000-0000-0000-0000-00000000c302', '00000000-0000-0000-0000-00000000c301');
  begin
    insert into public.follows (follower_id, seller_id)
      values ('00000000-0000-0000-0000-00000000c302', '00000000-0000-0000-0000-00000000c303');
    raise exception 'followed a buyer';
  exception when sqlstate 'P0001' then
    if sqlerrm <> 'notFound' then raise; end if;
  end;
  insert into public.bookmarks (user_id, item_id)
    values ('00000000-0000-0000-0000-00000000c302', '00000000-0000-0000-0000-00000000c311');
  begin
    insert into public.bookmarks (user_id, item_id)
      values ('00000000-0000-0000-0000-00000000c302', '00000000-0000-0000-0000-00000000c311');
    raise exception 'bookmarked twice';
  exception when unique_violation then null;
  end;
  begin
    insert into public.bookmarks (user_id) values ('00000000-0000-0000-0000-00000000c302');
    raise exception 'empty bookmark';
  exception when check_violation then null;
  end;
  for i in 1..20 loop
    insert into public.saved_searches (user_id, name, filter)
      values ('00000000-0000-0000-0000-00000000c302', 'jackets ' || i, '{"query":"jacket"}');
  end loop;
  begin
    insert into public.saved_searches (user_id, name, filter)
      values ('00000000-0000-0000-0000-00000000c302', 'one more', '{}');
    raise exception '21st saved search';
  exception when sqlstate 'P0001' then
    if sqlerrm <> 'limitReached' then raise; end if;
  end;
end $$;
reset role;
do $$ begin
  if (select follower_count from public.shops where seller_id = '00000000-0000-0000-0000-00000000c301') <> 1 then
    raise exception 'follower count';
  end if;
end $$;

set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000c303', true);
do $$ begin
  if (select count(*) from public.bookmarks) + (select count(*) from public.saved_searches)
     + (select count(*) from public.follows) <> 0 then
    raise exception 'saw someone else''s follows, bookmarks or searches';
  end if;
end $$;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000c301', true);
do $$ begin
  update public.shops set follower_count = 99, name = 'Fripe 2';
  if (select follower_count from public.shops) <> 1 then raise exception 'seller set the count'; end if;
end $$;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000c302', true);
do $$ begin
  delete from public.follows where follower_id = '00000000-0000-0000-0000-00000000c302';
end $$;
reset role;
do $$ begin
  if (select follower_count from public.shops where seller_id = '00000000-0000-0000-0000-00000000c301') <> 0 then
    raise exception 'unfollow did not count';
  end if;
end $$;
rollback;
