-- P4-18: a shop page shows each product as a ticket (owner, 29 Dec 2026),
-- with the details a buyer chooses by: code, category, size, colour,
-- condition and description. Never the seller's counts.

-- A new result shape is a new function: drop the old one first.
drop function if exists
  public.product_feed(text, public.governorate, timestamptz, uuid, uuid);

-- As in 20261228240000, plus the ticket's details.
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
  governorate public.governorate,
  code integer,
  category text,
  size text,
  color text,
  condition public.item_condition,
  description text
)
language sql
stable
security invoker
as $$
  select i.id, i.seller_id, i.title, i.price_millimes, i.selling_method, i.photo_paths[1:5],
    i.created_at, s.governorate, i.code, i.category, i.size, i.color, i.condition,
    i.description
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
