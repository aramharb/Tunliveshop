-- P3-02: discovery filters by governorate, rating and format; home lists.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000e201'), ('00000000-0000-0000-0000-00000000e202'),
  ('00000000-0000-0000-0000-00000000e203');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000e201', 'Sfax shop', true),
  ('00000000-0000-0000-0000-00000000e202', 'Tunis shop', true),
  ('00000000-0000-0000-0000-00000000e203', 'Buyer', false);
insert into public.shops (seller_id, name, governorate, created_at) values
  ('00000000-0000-0000-0000-00000000e201', 'A', 'sfax', now() - interval '60 days'),
  ('00000000-0000-0000-0000-00000000e202', 'B', 'tunis', now());
insert into public.items (id, seller_id, title, category, price_millimes, stock, status, selling_method) values
  ('00000000-0000-0000-0000-00000000e2a1', '00000000-0000-0000-0000-00000000e201', 'Sac', 'hwayej', 10000, 3, 'active', 'auction'),
  ('00000000-0000-0000-0000-00000000e2a2', '00000000-0000-0000-0000-00000000e202', 'Jacket', 'hwayej', 20000, 3, 'active', 'fixed_price');
insert into public.lives (id, seller_id, title, category, status) values
  ('00000000-0000-0000-0000-00000000e2b1', '00000000-0000-0000-0000-00000000e201', 'Live A', 'women', 'live'),
  ('00000000-0000-0000-0000-00000000e2b2', '00000000-0000-0000-0000-00000000e202', 'Live B', 'women', 'live');
insert into public.purchases (id, live_id, item_id, buyer_id, seller_id, price_millimes, position, status)
values (gen_random_uuid(), '00000000-0000-0000-0000-00000000e2b2', '00000000-0000-0000-0000-00000000e2a2',
  '00000000-0000-0000-0000-00000000e203', '00000000-0000-0000-0000-00000000e202', 20000, 1, 'reserved');
insert into public.follows (follower_id, seller_id) values
  ('00000000-0000-0000-0000-00000000e203', '00000000-0000-0000-0000-00000000e201');
-- The counter trigger keeps rating_avg in step with reviews; set it by hand here.
alter table public.shops disable trigger shops_keep_counters;
update public.shops set rating_avg = 4.5, rating_count = 2 where seller_id = '00000000-0000-0000-0000-00000000e201';
alter table public.shops enable trigger shops_keep_counters;

do $$
declare a uuid := '00000000-0000-0000-0000-00000000e2b1'; b uuid := '00000000-0000-0000-0000-00000000e2b2';
begin
  -- Other test data may exist, so only look at the two lives made here.
  if array(select id from public.search_lives(p_governorate => 'sfax') where id in (a, b)) <> array[a] then
    raise exception 'governorate';
  end if;
  if array(select id from public.search_lives(p_format => 'fixed_price') where id in (a, b)) <> array[b] then
    raise exception 'format fixed';
  end if;
  if array(select id from public.search_lives(p_format => 'auction') where id in (a, b)) <> array[a] then
    raise exception 'format auction';
  end if;
  if array(select id from public.search_lives(p_min_rating => 4) where id in (a, b)) <> array[a] then
    raise exception 'rating';
  end if;
  if (select count(*) from public.search_lives() where id in (a, b)) <> 2 then raise exception 'no filter'; end if;
end $$;

set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000e203', true);
do $$
declare a uuid := '00000000-0000-0000-0000-00000000e201'; b uuid := '00000000-0000-0000-0000-00000000e202';
  pa bigint; pb bigint;
begin
  select n into pa from public.home_sellers('popular', 30) with ordinality as t(seller_id, score, n) where t.seller_id = a;
  select n into pb from public.home_sellers('popular', 30) with ordinality as t(seller_id, score, n) where t.seller_id = b;
  if pa is null or (pb is not null and pb < pa) then raise exception 'popular'; end if;
  if not exists (select 1 from public.home_sellers('trending', 30) where seller_id = b)
     or exists (select 1 from public.home_sellers('trending', 30) where seller_id = a) then
    raise exception 'trending';
  end if;
  if not exists (select 1 from public.home_sellers('new', 30) where seller_id = b)
     or exists (select 1 from public.home_sellers('new', 30) where seller_id = a) then
    raise exception 'new';
  end if;
  if exists (select 1 from public.home_sellers('other')) then raise exception 'unknown kind'; end if;
end $$;
reset role;
rollback;
