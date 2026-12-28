-- P4-14: the buyer's Accueil (scope 14) is a feed of products for sale.

-- The feed is sorted by created_at, so a seller must not be able to choose it:
-- for calls from the app the server sets it once and keeps it.
create function public.items_keep_created_at() returns trigger
language plpgsql as $$
begin
  if auth.uid() is not null then
    new.created_at := case when tg_op = 'INSERT' then now() else old.created_at end;
  end if;
  return new;
end $$;

create trigger items_keep_created_at
  before insert or update on public.items
  for each row execute function public.items_keep_created_at();

create index items_feed_idx on public.items (created_at desc, id desc)
  where status = 'active' and not live_only;

-- Products on sale, newest first, 20 per page (one more row says there is a
-- next page). The next page starts after the last product shown (p_before,
-- p_before_id), so products added meanwhile never repeat a row. Only what a
-- card shows is sent, with at most 5 photos in the seller's order. Runs under the caller's row-level security.
create function public.product_feed(
  p_category text default null,
  p_governorate public.governorate default null,
  p_before timestamptz default null,
  p_before_id uuid default null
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
    and (p_category is null or public.matches_category(i.category, p_category))
    and (p_governorate is null or s.governorate = p_governorate)
    and (p_before is null or (i.created_at, i.id) < (p_before, p_before_id))
  order by i.created_at desc, i.id desc
  limit 21;
$$;
revoke execute on function public.product_feed(text, public.governorate, timestamptz, uuid)
  from public, anon;
grant execute on function public.product_feed(text, public.governorate, timestamptz, uuid)
  to authenticated;
