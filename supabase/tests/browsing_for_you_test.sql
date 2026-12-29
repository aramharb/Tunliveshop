-- P4-20: each buyer's history and "Lik inti" picked from it.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000f401'), ('00000000-0000-0000-0000-00000000f402'),
  ('00000000-0000-0000-0000-00000000f403'), ('00000000-0000-0000-0000-00000000f404');
insert into public.profiles (id, display_name, is_seller, created_at) values
  ('00000000-0000-0000-0000-00000000f401', 'Shoe seller', true, now() - interval '60 days'),
  ('00000000-0000-0000-0000-00000000f402', 'Tech seller', true, now() - interval '60 days'),
  ('00000000-0000-0000-0000-00000000f403', 'Buyer', false, now() - interval '60 days'),
  ('00000000-0000-0000-0000-00000000f404', 'New buyer', false, now() - interval '60 days');
insert into public.shops (seller_id, name, categories, created_at) values
  ('00000000-0000-0000-0000-00000000f401', 'A', '{sbabet}', now() - interval '60 days'),
  ('00000000-0000-0000-0000-00000000f402', 'B', '{electronique}', now() - interval '60 days');
insert into public.items (id, seller_id, title, category, price_millimes, stock, status, size, created_at) values
  ('00000000-0000-0000-0000-00000000f4a1', '00000000-0000-0000-0000-00000000f401', 'Sandale 7amra', 'sbabet.sandale', 30000, 2, 'active', '40', now() - interval '20 days'),
  ('00000000-0000-0000-0000-00000000f4a2', '00000000-0000-0000-0000-00000000f401', 'Botte kahla', 'sbabet.botte', 35000, 2, 'active', '40', now() - interval '20 days'),
  ('00000000-0000-0000-0000-00000000f4a3', '00000000-0000-0000-0000-00000000f401', 'Sandale bidha', 'sbabet.sandale', 28000, 0, 'active', '40', now() - interval '20 days'),
  ('00000000-0000-0000-0000-00000000f4b1', '00000000-0000-0000-0000-00000000f402', 'Telephone', 'electronique.telephone', 500000, 2, 'active', null, now() - interval '1 day'),
  ('00000000-0000-0000-0000-00000000f4b2', '00000000-0000-0000-0000-00000000f402', 'Casque', 'electronique.casque', 40000, 2, 'active', null, now() - interval '20 days');
insert into public.lives (id, seller_id, title, category, status, viewer_count) values
  ('00000000-0000-0000-0000-00000000f4c1', '00000000-0000-0000-0000-00000000f401', 'Shoes live', 'sbabet', 'live', 0),
  ('00000000-0000-0000-0000-00000000f4c2', '00000000-0000-0000-0000-00000000f402', 'Tech live', 'electronique', 'live', 0);

set local role authenticated;

-- Nobody signed in: refused.
select set_config('request.jwt.claim.sub', '', true);
do $$
begin
  perform public.record_browse('search', p_query => 'sandale');
  raise exception 'recorded without a user';
exception when sqlstate 'P0001' then
  if sqlerrm <> 'notOwner' then raise; end if;
end $$;

-- A new buyer with no history still gets products: the newest of good shops.
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f404', true);
do $$
declare first uuid; n integer;
begin
  select count(*) into n from public.for_you_products(20);
  if n <> 4 then raise exception 'new buyer count %', n; end if;
  select id into first from public.for_you_products(20) limit 1;
  if first <> '00000000-0000-0000-0000-00000000f4b1' then raise exception 'new buyer first %', first; end if;
end $$;

-- The buyer opens the red sandal twice and searches for sandals.
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f403', true);
do $$
declare v record; n integer;
begin
  perform public.record_browse('product', p_item => '00000000-0000-0000-0000-00000000f4a1');
  perform public.record_browse('product', p_item => '00000000-0000-0000-0000-00000000f4a1');
  perform public.record_browse('search', p_query => 'Sandale  7AMRA', p_category => 'sbabet.sandale');
  perform public.record_browse('search', p_query => '   ', p_category => 'Not a category!');
  perform public.record_browse('product', p_item => gen_random_uuid());
  perform public.record_browse('shop', p_seller => '00000000-0000-0000-0000-00000000f404');
  select count(*) into n from public.browsing_events;
  if n <> 2 then raise exception 'rows %', n; end if;
  -- The details come from the product itself.
  select * into v from public.browsing_events where kind = 'product';
  if (v.seller_id, v.category, v.size, v.price_millimes)
      is distinct from ('00000000-0000-0000-0000-00000000f401'::uuid, 'sbabet.sandale', '40', 30000) then
    raise exception 'product row %', v;
  end if;
  select * into v from public.browsing_events where kind = 'search';
  if v.query <> public.normalize_arabizi('Sandale  7AMRA') then raise exception 'query %', v.query; end if;
end $$;

-- Shoes come first; the sandal opened today and the sold-out sandal are not
-- shown.
do $$
declare ids uuid[];
begin
  select array_agg(id order by score desc, created_at desc, id desc) into ids from public.for_you_products(20);
  if ids <> array['00000000-0000-0000-0000-00000000f4a2', '00000000-0000-0000-0000-00000000f4b1',
                  '00000000-0000-0000-0000-00000000f4b2']::uuid[] then
    raise exception 'order %', ids;
  end if;
end $$;

-- Two days later the sandal is back, first.
reset role;
update public.browsing_events set at = at - interval '2 days';
set local role authenticated;
do $$
declare ids uuid[];
begin
  select array_agg(id order by score desc, created_at desc, id desc) into ids from public.for_you_products(20);
  if ids[1] <> '00000000-0000-0000-0000-00000000f4a1' then raise exception 'sandal back %', ids; end if;
end $$;
reset role;
update public.browsing_events set at = at + interval '2 days';
set local role authenticated;

-- The shoes live is picked as an interest.
do $$
declare r text;
begin
  select reason into r from public.recommended_lives(50)
  where live_id = '00000000-0000-0000-0000-00000000f4c1';
  if r <> 'interest' then raise exception 'live reason %', r; end if;
  select reason into r from public.recommended_lives(50)
  where live_id = '00000000-0000-0000-0000-00000000f4c2';
  if r <> 'popular' then raise exception 'tech live reason %', r; end if;
end $$;

-- A buyer cannot write rows by hand, nor read someone else's.
do $$
begin
  insert into public.browsing_events (user_id, kind) values
    ('00000000-0000-0000-0000-00000000f404', 'search');
  raise exception 'direct insert';
exception when insufficient_privilege then null;
end $$;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f404', true);
do $$
begin
  if exists (select 1 from public.browsing_events) then raise exception 'read another history'; end if;
  perform public.clear_browsing_history();
end $$;

-- A seller's own products and shop are not kept.
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f401', true);
do $$
begin
  perform public.record_browse('product', p_item => '00000000-0000-0000-0000-00000000f4a1');
  perform public.record_browse('shop', p_seller => '00000000-0000-0000-0000-00000000f401');
  perform public.record_browse('live', p_live => '00000000-0000-0000-0000-00000000f4c1');
  if exists (select 1 from public.browsing_events) then raise exception 'own steps kept'; end if;
  if exists (select 1 from public.for_you_products(50) where seller_id = '00000000-0000-0000-0000-00000000f401') then
    raise exception 'own products shown';
  end if;
end $$;

-- Clearing removes all of the buyer's history and nobody else's.
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f403', true);
do $$
begin
  perform public.clear_browsing_history();
  if exists (select 1 from public.browsing_events) then raise exception 'not cleared'; end if;
end $$;
reset role;

-- Old steps and the steps over 300 are deleted on the next write.
do $$
declare n integer;
begin
  insert into public.browsing_events (user_id, kind, query, at)
  select '00000000-0000-0000-0000-00000000f403', 'search', 'old', now() - interval '100 days';
  insert into public.browsing_events (user_id, kind, query, at)
  select '00000000-0000-0000-0000-00000000f403', 'search', 'q' || g, now() - (g || ' minutes')::interval
  from generate_series(1, 305) g;
  perform set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000f403', true);
  perform public.record_browse('search', p_query => 'jdid');
  select count(*) into n from public.browsing_events where user_id = '00000000-0000-0000-0000-00000000f403';
  if n <> 300 then raise exception 'kept %', n; end if;
  if exists (select 1 from public.browsing_events where query = 'old') then raise exception 'old kept'; end if;
end $$;

-- Helpers are not callable from the app.
set local role authenticated;
do $$
begin
  perform * from public.interest_signals('00000000-0000-0000-0000-00000000f403');
  raise exception 'interest_signals callable';
exception when insufficient_privilege then null;
end $$;
reset role;
set local role anon;
do $$
begin
  perform public.record_browse('search', p_query => 'x');
  raise exception 'anon recorded';
exception when insufficient_privilege then null;
end $$;
reset role;
rollback;
