-- P4-16: a seller's shop page (scope 14) shows their products like Accueil,
-- from the same feed, with p_seller.

-- A new argument is a new function: with the old one left in place, a call
-- without p_seller would match both.
drop function if exists
  public.product_feed(text, public.governorate, timestamptz, uuid);

create index items_seller_feed_idx
  on public.items (seller_id, created_at desc, id desc)
  where status = 'active' and not live_only;

-- As in 20261228220000, plus p_seller: only the products of that seller.
create function public.product_feed(
  p_category text default null,
  p_governorate public.governorate default null,
  p_before timestamptz default null,
  p_before_id uuid default null,
  p_seller uuid default null
)
returns table (
  id uuid,
  seller_id uuid,
  title text,
  price_millimes integer,
  selling_method public.selling_method,
  photo_paths text[],
  created_at timestamptz,
  governorate public.governorate
)
language sql
stable
security invoker
as $$
  select i.id, i.seller_id, i.title, i.price_millimes, i.selling_method, i.photo_paths[1:5],
    i.created_at, s.governorate
  from public.items i
  join public.profiles p on p.id = i.seller_id and p.is_seller
  left join public.shops s on s.seller_id = i.seller_id
  where i.status = 'active'
    and i.stock > 0
    and not i.live_only
    and (p_seller is null or i.seller_id = p_seller)
    and (p_category is null or public.matches_category(i.category, p_category))
    and (p_governorate is null or s.governorate = p_governorate)
    and (p_before is null or (i.created_at, i.id) < (p_before, p_before_id))
  order by i.created_at desc, i.id desc
  limit 21;
$$;
revoke execute on function
  public.product_feed(text, public.governorate, timestamptz, uuid, uuid)
  from public, anon;
grant execute on function
  public.product_feed(text, public.governorate, timestamptz, uuid, uuid)
  to authenticated;
