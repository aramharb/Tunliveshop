-- Scope 18.6: product tags, group and leaf filters, words matched by text,
-- tag or name, search_products, and recommendations by category group.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000f601'), ('00000000-0000-0000-0000-00000000f602'),
  ('00000000-0000-0000-0000-00000000f603');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000f601', 'Lina', true),
  ('00000000-0000-0000-0000-00000000f602', 'Sami', true),
  ('00000000-0000-0000-0000-00000000f603', 'Buyer', false);
insert into public.shops (seller_id, name, governorate) values
  ('00000000-0000-0000-0000-00000000f601', 'A', 'sfax'),
  ('00000000-0000-0000-0000-00000000f602', 'B', 'tunis');
insert into public.items (id, seller_id, title, description, category, price_millimes, stock, status, live_only, tags) values
  ('00000000-0000-0000-0000-00000000f6a1', '00000000-0000-0000-0000-00000000f601', 'Robe a7mar', 'zzfamma jib', 'hwayej.robe', 10000, 3, 'active', false, '{coton,sif}'),
  ('00000000-0000-0000-0000-00000000f6a2', '00000000-0000-0000-0000-00000000f601', 'Article deux', null, 'hwayej.mrawel', 20000, 3, 'active', false, '{souf,3ers}'),
  ('00000000-0000-0000-0000-00000000f6a3', '00000000-0000-0000-0000-00000000f601', 'Article trois', null, 'hwayej', 30000, 3, 'active', false, '{}'),
  ('00000000-0000-0000-0000-00000000f6a4', '00000000-0000-0000-0000-00000000f602', 'Zzkoura', null, 'sport.foot', 30000, 3, 'active', false, '{}'),
  ('00000000-0000-0000-0000-00000000f6b1', '00000000-0000-0000-0000-00000000f601', 'Zzhidden draft', null, 'dar', 1000, 3, 'draft', false, '{}'),
  ('00000000-0000-0000-0000-00000000f6b2', '00000000-0000-0000-0000-00000000f601', 'Zzhidden inactive', null, 'dar', 1000, 3, 'inactive', false, '{}'),
  ('00000000-0000-0000-0000-00000000f6b3', '00000000-0000-0000-0000-00000000f601', 'Zzhidden sold out', null, 'dar', 1000, 0, 'active', false, '{}'),
  ('00000000-0000-0000-0000-00000000f6b4', '00000000-0000-0000-0000-00000000f601', 'Zzhidden live only', null, 'dar', 1000, 3, 'active', true, '{}');
insert into public.lives (id, seller_id, title, category, status, tags) values
  ('00000000-0000-0000-0000-00000000f6c1', '00000000-0000-0000-0000-00000000f601', 'Live A', 'accessoires', 'live', '{3id}'),
  ('00000000-0000-0000-0000-00000000f6c2', '00000000-0000-0000-0000-00000000f602', 'Live B', 'hwayej.jupe', 'live', '{}');

-- Tags: trimmed, lower case, no #, no duplicates, order kept, 10 at most.
do $$
declare t text[]; i uuid := '00000000-0000-0000-0000-00000000f6a3';
begin
  update public.items set tags = array[' #Sif ', 'sif', '#', '', 'COTON', null] where id = i;
  select tags into t from public.items where id = i;
  if t <> '{sif,coton}' then raise exception 'normalise %', t; end if;
  update public.items set tags = array(select 'tag' || n from generate_series(1, 12) n) where id = i;
  select tags into t from public.items where id = i;
  if cardinality(t) <> 10 or t[10] <> 'tag10' then raise exception 'limit %', t; end if;
  update public.items set tags = '{}' where id = i;
end $$;

do $$ begin
  if not public.matches_category('hwayej.robe', 'hwayej') or not public.matches_category('hwayej', 'hwayej')
     or public.matches_category('hwayejx', 'hwayej') or public.matches_category('hwayej', 'hwayej.robe')
     or public.matches_category('hwayej.robe', 'hwayej.rob') then
    raise exception 'matches_category';
  end if;
end $$;

set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f603', true);

-- Products. Other test data may exist, so only this file's rows count.
create function pg_temp.found(variadic p_ids text[]) returns uuid[] language sql as $$
  select coalesce(array_agg(('00000000-0000-0000-0000-00000000' || x)::uuid order by x), '{}') from unnest(p_ids) x;
$$;
do $$
declare
  s uuid := '00000000-0000-0000-0000-00000000f601';
  got uuid[];
  lbl jsonb := '{"trousers": {"categories": ["hwayej.mrawel"], "tags": []}, "wedding": {"categories": [], "tags": ["3ers"]}}';
begin
  select array_agg(id order by id) into got from public.search_products(p_seller_id => s);
  if got <> pg_temp.found('f6a1', 'f6a2', 'f6a3') then raise exception 'on sale only %', got; end if;
  if exists (select 1 from public.search_products('zzhidden')) then raise exception 'hidden products'; end if;

  select array_agg(id order by id) into got from public.search_products(p_seller_id => s, p_category => 'hwayej');
  if got <> pg_temp.found('f6a1', 'f6a2', 'f6a3') then raise exception 'group %', got; end if;
  select array_agg(id order by id) into got from public.search_products(p_seller_id => s, p_category => 'hwayej.robe');
  if got <> pg_temp.found('f6a1') then raise exception 'leaf %', got; end if;

  -- OR inside a tag group, AND between groups.
  select array_agg(id order by id) into got from public.search_products(p_seller_id => s, p_tags => '[["coton","souf"]]');
  if got <> pg_temp.found('f6a1', 'f6a2') then raise exception 'tag or %', got; end if;
  select array_agg(id order by id) into got from public.search_products(p_seller_id => s, p_tags => '[["coton","souf"],["sif"]]');
  if got <> pg_temp.found('f6a1') then raise exception 'tag and %', got; end if;

  -- Words: description, tag (normalised), any order, names sent by the app.
  select array_agg(id) into got from public.search_products('zzfamma');
  if got <> pg_temp.found('f6a1') then raise exception 'description %', got; end if;
  select array_agg(id) into got from public.search_products('3ers', p_seller_id => s);
  if got <> pg_temp.found('f6a2') then raise exception 'tag text %', got; end if;
  select array_agg(id) into got from public.search_products('ahmar robe', p_seller_id => s);
  if got <> pg_temp.found('f6a1') then raise exception 'two words %', got; end if;
  if exists (select 1 from public.search_products('robe deux', p_seller_id => s)) then
    raise exception 'words across products';
  end if;
  select array_agg(id) into got from public.search_products('Trousers', p_seller_id => s, p_labels => lbl);
  if got <> pg_temp.found('f6a2') then raise exception 'category name %', got; end if;
  select array_agg(id) into got from public.search_products('trousers wedding', p_seller_id => s, p_labels => lbl);
  if got <> pg_temp.found('f6a2') then raise exception 'two names %', got; end if;
  if exists (select 1 from public.search_products('%', p_seller_id => s)) then raise exception 'wildcard'; end if;

  -- Shop and price filters.
  if exists (select 1 from public.search_products(p_seller_id => s, p_governorate => 'tunis')) then
    raise exception 'governorate';
  end if;
  select array_agg(id) into got from public.search_products(p_seller_id => s, p_min_price => 15000, p_max_price => 25000);
  if got <> pg_temp.found('f6a2') then raise exception 'price %', got; end if;
  if exists (select 1 from public.search_products(p_seller_id => s, p_format => 'auction')) then
    raise exception 'format';
  end if;
end $$;

-- Lives.
do $$
declare
  a uuid := '00000000-0000-0000-0000-00000000f6c1'; b uuid := '00000000-0000-0000-0000-00000000f6c2';
begin
  -- A shows a hwayej product; B is one itself.
  if (select count(*) from public.search_lives(p_category => 'hwayej') where id in (a, b)) <> 2 then
    raise exception 'live group';
  end if;
  if array(select id from public.search_lives(p_category => 'hwayej.robe') where id in (a, b)) <> array[a] then
    raise exception 'live leaf';
  end if;
  -- Its drafts and hidden products do not count.
  if array(select id from public.search_lives('zzhidden draft') where id in (a, b)) <> '{}'
     or array(select id from public.search_lives('zzhidden inactive') where id in (a, b)) <> '{}' then
    raise exception 'live hidden product';
  end if;
  if array(select id from public.search_lives('3id') where id in (a, b)) <> array[a] then
    raise exception 'live tag text';
  end if;
  if array(select id from public.search_lives(p_tags => '[["coton"],["sif"]]') where id in (a, b)) <> array[a] then
    raise exception 'live product tags';
  end if;
  if array(select id from public.search_lives(p_tags => '[["coton"],["souf"]]') where id in (a, b)) <> '{}' then
    raise exception 'live tags across products';
  end if;
  -- Words: seller and live texts together, or one product.
  if array(select id from public.search_lives('lina live') where id in (a, b)) <> array[a] then
    raise exception 'live and seller words';
  end if;
  if array(select id from public.search_lives('robe deux') where id in (a, b)) <> '{}' then
    raise exception 'live words across products';
  end if;
end $$;
reset role;

-- A live with its own list shows only those products.
insert into public.live_items (live_id, item_id) values
  ('00000000-0000-0000-0000-00000000f6c1', '00000000-0000-0000-0000-00000000f6a2');
do $$ begin
  if exists (select 1 from public.search_lives(p_category => 'hwayej.robe')
             where id = '00000000-0000-0000-0000-00000000f6c1') then
    raise exception 'own list';
  end if;
end $$;

-- Pages of 20, with a 21st row when there is more.
insert into public.items (seller_id, title, category, price_millimes, stock)
  select '00000000-0000-0000-0000-00000000f602', 'Zzpage ' || n, 'dar', 1000, 1 from generate_series(1, 25) n;
do $$ begin
  if (select count(*) from public.search_products('zzpage')) <> 21
     or (select count(*) from public.search_products('zzpage', p_page => 2)) <> 5 then
    raise exception 'paging';
  end if;
end $$;

-- Buying a dress brings other clothes lives.
insert into public.purchases (id, live_id, item_id, buyer_id, seller_id, price_millimes, position, status) values
  (gen_random_uuid(), '00000000-0000-0000-0000-00000000f6c1', '00000000-0000-0000-0000-00000000f6a1',
   '00000000-0000-0000-0000-00000000f603', '00000000-0000-0000-0000-00000000f601', 10000, 1, 'reserved');
set local role authenticated;
do $$ begin
  if (select reason from public.recommended_lives(50)
      where live_id = '00000000-0000-0000-0000-00000000f6c2') is distinct from 'interest' then
    raise exception 'recommended by group';
  end if;
end $$;
reset role;
rollback;
