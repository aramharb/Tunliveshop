-- P4-18: a shop page ticket gets the product's details from the feed, and
-- still nothing that is not on sale.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000fc01'), ('00000000-0000-0000-0000-00000000fc02');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000fc01', 'Ticket shop', true),
  ('00000000-0000-0000-0000-00000000fc02', 'Buyer', false);
insert into public.items
  (id, seller_id, title, category, price_millimes, stock, status, size, color, condition, description) values
  ('00000000-0000-0000-0000-00000000fca1', '00000000-0000-0000-0000-00000000fc01', 'Robe', 'hwayej.robe', 45000, 3, 'active', 'M', 'a7mar', 'brand_new', 'Coton'),
  ('00000000-0000-0000-0000-00000000fca2', '00000000-0000-0000-0000-00000000fc01', 'Bare', 'hwayej', 9000, 1, 'active', null, null, null, null),
  ('00000000-0000-0000-0000-00000000fca3', '00000000-0000-0000-0000-00000000fc01', 'Hidden', 'hwayej', 9000, 1, 'inactive', 'S', null, null, null);

set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000fc02', true);
do $$
declare
  s uuid := '00000000-0000-0000-0000-00000000fc01';
  r record;
begin
  select * into r from public.product_feed(p_seller => s)
  where id = '00000000-0000-0000-0000-00000000fca1';
  if r.code is null or r.category <> 'hwayej.robe' or r.size <> 'M' or r.color <> 'a7mar'
     or r.condition <> 'brand_new' or r.description <> 'Coton' then
    raise exception 'ticket details: %', r;
  end if;
  select * into r from public.product_feed(p_seller => s)
  where id = '00000000-0000-0000-0000-00000000fca2';
  if r.size is not null or r.color is not null or r.condition is not null
     or r.description is not null then
    raise exception 'empty details stay empty: %', r;
  end if;
  if (select count(*) from public.product_feed(p_seller => s)) <> 2 then
    raise exception 'only products on sale';
  end if;
end $$;
reset role;
rollback;
