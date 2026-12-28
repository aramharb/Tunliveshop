-- P4-16: the product feed of one seller, for their shop page: the same
-- products as the feed, page by page, and nobody else's.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000fa01'), ('00000000-0000-0000-0000-00000000fa02'),
  ('00000000-0000-0000-0000-00000000fa03');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000fa01', 'Thirty', true),
  ('00000000-0000-0000-0000-00000000fa02', 'Other', true),
  ('00000000-0000-0000-0000-00000000fa03', 'Buyer', false);
insert into public.items
  (id, seller_id, title, category, price_millimes, stock, status, live_only, selling_method) values
  ('00000000-0000-0000-0000-00000000fab1', '00000000-0000-0000-0000-00000000fa01', 'Draft', 'shopcat', 1000, 1, 'draft', false, 'fixed_price'),
  ('00000000-0000-0000-0000-00000000fab2', '00000000-0000-0000-0000-00000000fa01', 'Inactive', 'shopcat', 1000, 1, 'inactive', false, 'fixed_price'),
  ('00000000-0000-0000-0000-00000000fab3', '00000000-0000-0000-0000-00000000fa01', 'Sold out', 'shopcat', 1000, 0, 'active', false, 'fixed_price'),
  ('00000000-0000-0000-0000-00000000fab4', '00000000-0000-0000-0000-00000000fa01', 'Live only', 'shopcat', 1000, 1, 'active', true, 'fixed_price'),
  ('00000000-0000-0000-0000-00000000fab5', '00000000-0000-0000-0000-00000000fa01', 'Auction', 'shopauction', 1000, 1, 'active', false, 'auction'),
  ('00000000-0000-0000-0000-00000000fab6', '00000000-0000-0000-0000-00000000fa02', 'Theirs', 'shopcat', 1000, 1, 'active', false, 'fixed_price');
insert into public.items (seller_id, title, category, price_millimes, stock)
select '00000000-0000-0000-0000-00000000fa01', 'P' || n, 'shopcat', 1000, 1
from generate_series(1, 29) n;

-- One function only, so a call without p_seller is not ambiguous.
do $$ begin
  if (select count(*) from pg_proc
      where proname = 'product_feed' and pronamespace = 'public'::regnamespace) <> 1 then
    raise exception 'old signature still there';
  end if;
end $$;

set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000fa03', true);
do $$
declare
  s1 uuid := '00000000-0000-0000-0000-00000000fa01';
  s2 uuid := '00000000-0000-0000-0000-00000000fa02';
  v_page uuid[];
  v_seen uuid[] := '{}';
  v_at timestamptz;
  v_id uuid;
begin
  select array_agg(id order by created_at desc, id desc) into v_page
  from public.product_feed(p_seller => s1);
  if cardinality(v_page) <> 21 then
    raise exception 'first page: %', cardinality(v_page);
  end if;
  v_seen := v_page[1:20];
  v_id := v_page[20];
  select created_at into v_at from public.items where id = v_id;
  select array_agg(id order by created_at desc, id desc) into v_page
  from public.product_feed(p_seller => s1, p_before => v_at, p_before_id => v_id);
  v_seen := v_seen || v_page;
  -- 29 fixed-price products and the auction.
  if cardinality(v_page) <> 10
     or (select count(distinct x) from unnest(v_seen) x) <> 30
     or exists (select 1 from public.items i
                where i.id = any (v_seen)
                  and (i.seller_id <> s1 or i.status <> 'active' or i.stock = 0 or i.live_only)) then
    raise exception 'second page';
  end if;
  if not ('00000000-0000-0000-0000-00000000fab5' = any (v_seen)) then
    raise exception 'the auction is missing';
  end if;
  if array(select id from public.product_feed(p_seller => s2))
     <> array['00000000-0000-0000-0000-00000000fab6'::uuid] then
    raise exception 'other seller';
  end if;
  -- With the other filters; a buyer sells nothing.
  if (select count(*) from public.product_feed(p_seller => s1, p_category => 'shopauction')) <> 1
     or exists (select 1 from public.product_feed(p_seller => '00000000-0000-0000-0000-00000000fa03')) then
    raise exception 'combined';
  end if;
  -- Without p_seller, everybody's.
  if (select count(distinct seller_id) from public.product_feed(p_category => 'shopcat')) < 1
     or not exists (select 1 from public.product_feed()) then
    raise exception 'no seller';
  end if;
end $$;
reset role;

set local role anon;
do $$ begin
  perform public.product_feed(p_seller => '00000000-0000-0000-0000-00000000fa01');
  raise exception 'anon can read the feed';
exception when insufficient_privilege then null; end $$;
reset role;
rollback;
