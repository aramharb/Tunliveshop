-- P4-14: the product feed shows only products on sale, filtered by category
-- and governorate, newest first, page by page without repeats. A buyer's item
-- comes after the sellers', once its category is picked (ADR 0022).
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000f401'), ('00000000-0000-0000-0000-00000000f402'),
  ('00000000-0000-0000-0000-00000000f403');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000f401', 'Sfax shop', true),
  ('00000000-0000-0000-0000-00000000f402', 'No shop yet', true),
  ('00000000-0000-0000-0000-00000000f403', 'Buyer', false);
insert into public.shops (seller_id, name, governorate) values
  ('00000000-0000-0000-0000-00000000f401', 'A', 'sfax');
-- Dates in the future keep these rows ahead of any other test data.
insert into public.items
  (id, seller_id, title, category, price_millimes, stock, status, live_only, selling_method, photo_paths, created_at, governorate) values
  ('00000000-0000-0000-0000-00000000f4a1', '00000000-0000-0000-0000-00000000f401', 'Fixed', 'feedcat', 10000, 3, 'active', false, 'fixed_price', '{a.jpg,b.jpg,c.jpg,d.jpg,e.jpg,f.jpg,g.jpg}', now() + interval '1 day', null),
  ('00000000-0000-0000-0000-00000000f4a2', '00000000-0000-0000-0000-00000000f401', 'Auction', 'feedcat', 5000, 1, 'active', false, 'auction', '{}', now() + interval '2 days', null),
  ('00000000-0000-0000-0000-00000000f4a3', '00000000-0000-0000-0000-00000000f402', 'Other', 'feedother.sub', 7000, 1, 'active', false, 'fixed_price', '{}', now() + interval '3 days', null),
  ('00000000-0000-0000-0000-00000000f4b1', '00000000-0000-0000-0000-00000000f401', 'Draft', 'feedcat', 10000, 3, 'draft', false, 'fixed_price', '{}', now() + interval '4 days', null),
  ('00000000-0000-0000-0000-00000000f4b2', '00000000-0000-0000-0000-00000000f401', 'Inactive', 'feedcat', 10000, 3, 'inactive', false, 'fixed_price', '{}', now() + interval '4 days', null),
  ('00000000-0000-0000-0000-00000000f4b3', '00000000-0000-0000-0000-00000000f401', 'Sold out', 'feedcat', 10000, 0, 'active', false, 'fixed_price', '{}', now() + interval '4 days', null),
  ('00000000-0000-0000-0000-00000000f4b4', '00000000-0000-0000-0000-00000000f401', 'Live only', 'feedcat', 10000, 3, 'active', true, 'fixed_price', '{}', now() + interval '4 days', null),
  ('00000000-0000-0000-0000-00000000f4b5', '00000000-0000-0000-0000-00000000f403', 'Not a seller', 'feedcat', 10000, 3, 'active', false, 'fixed_price', '{}', now() + interval '4 days', 'sousse');
-- 45 products added at the same moment: only the id orders them.
insert into public.items (seller_id, title, category, price_millimes, stock, created_at)
select '00000000-0000-0000-0000-00000000f401', 'P' || n, 'feedpages', 1000, 1, now()
from generate_series(1, 45) n;

set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f403', true);
do $$
declare
  a1 uuid := '00000000-0000-0000-0000-00000000f4a1';
  a2 uuid := '00000000-0000-0000-0000-00000000f4a2';
  a3 uuid := '00000000-0000-0000-0000-00000000f4a3';
  b5 uuid := '00000000-0000-0000-0000-00000000f4b5';
  v_seen uuid[] := '{}';
  v_page uuid[];
  v_at timestamptz;
  v_id uuid;
  v_pages integer := 0;
begin
  if (select (array_agg(f.id order by f.n))[1:3]
      from public.product_feed() with ordinality
        as f(id, seller_id, title, price_millimes, selling_method, photo_paths, created_at, governorate,
          code, category, size, color, condition, description, from_buyer, n))
     <> array[a3, a2, a1] then
    raise exception 'newest first, only products on sale';
  end if;
  if array(select id from public.product_feed(p_category => 'feedcat')) <> array[a2, a1, b5] then
    raise exception 'category';
  end if;
  -- A group finds its subcategories, never the other way round.
  if array(select id from public.product_feed(p_category => 'feedother')) <> array[a3]
     or exists (select 1 from public.product_feed(p_category => 'feedcat.sub')) then
    raise exception 'subcategory';
  end if;
  if exists (select 1 from public.product_feed(p_governorate => 'sfax') where id = a3)
     or not exists (select 1 from public.product_feed(p_governorate => 'sfax') where id = a1)
     or exists (select 1 from public.product_feed(p_governorate => 'tunis') where id in (a1, a2, a3)) then
    raise exception 'governorate';
  end if;
  -- The app shows an auction's price as a starting price.
  if (select selling_method from public.product_feed(p_category => 'feedcat') where id = a1) <> 'fixed_price'
     or (select selling_method from public.product_feed(p_category => 'feedcat') where id = a2) <> 'auction' then
    raise exception 'selling method';
  end if;
  -- 7 photos: the first 5, in order. None: an empty list, not null.
  if (select photo_paths from public.product_feed(p_category => 'feedcat') where id = a1)
       is distinct from '{a.jpg,b.jpg,c.jpg,d.jpg,e.jpg}'::text[]
     or (select photo_paths from public.product_feed(p_category => 'feedcat') where id = a2)
       is distinct from '{}'::text[]
     or (select governorate from public.product_feed(p_category => 'feedcat') where id = a1) <> 'sfax' then
    raise exception 'card data';
  end if;
  -- Walk the pages the way the app does: 20 shown, the 21st means "more".
  loop
    select array_agg(id order by created_at desc, id desc) into v_page
    from public.product_feed(
      p_category => 'feedpages', p_before => v_at, p_before_id => v_id);
    v_pages := v_pages + 1;
    v_seen := v_seen || v_page[1:20];
    exit when cardinality(v_page) <= 20 or v_pages > 5;
    v_id := v_page[20];
    select created_at into v_at from public.items where id = v_id;
  end loop;
  if v_pages <> 3 or cardinality(v_seen) <> 45
     or (select count(distinct x) from unnest(v_seen) x) <> 45 then
    raise exception 'pages: % pages, % rows', v_pages, cardinality(v_seen);
  end if;
end $$;

-- A seller cannot push a product up by writing its date.
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f401', true);
insert into public.items (id, seller_id, title, category, price_millimes, stock, created_at)
values ('00000000-0000-0000-0000-00000000f4c1', '00000000-0000-0000-0000-00000000f401',
  'Pushed', 'feedcat', 1000, 1, now() + interval '1 year');
update public.items set created_at = now() + interval '1 year'
  where id = '00000000-0000-0000-0000-00000000f4a1';
do $$ begin
  if (select created_at from public.items where id = '00000000-0000-0000-0000-00000000f4c1') > now()
     or (select created_at from public.items where id = '00000000-0000-0000-0000-00000000f4a1') > now() + interval '2 days' then
    raise exception 'seller chose created_at';
  end if;
end $$;
reset role;

set local role anon;
do $$ begin
  perform public.product_feed();
  raise exception 'anon can read the feed';
exception when insufficient_privilege then null; end $$;
reset role;
rollback;
