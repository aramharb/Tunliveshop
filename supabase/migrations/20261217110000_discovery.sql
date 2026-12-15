-- P3-02: discovery filters by the seller's governorate, rating and the
-- live's format, and the home lists of popular, trending and new sellers.

alter table public.shops add column created_at timestamptz not null default now();

drop function public.search_lives(text, text, public.live_status, uuid, integer, integer, text, integer);

-- p_format: 'fixed_price' or 'auction' — the live shows at least one such
-- product (its own list, or the seller's products when the list is empty).
create function public.search_lives(
  p_query text default '',
  p_category text default null,
  p_status public.live_status default null,
  p_seller_id uuid default null,
  p_min_price integer default null,
  p_max_price integer default null,
  p_sort text default 'viewers',
  p_page integer default 1,
  p_governorate public.governorate default null,
  p_min_rating numeric default null,
  p_format public.selling_method default null
)
returns setof public.lives
language sql
stable
security invoker
as $$
  select l.*
  from public.lives l
  join public.profiles p on p.id = l.seller_id
  left join public.shops s on s.seller_id = l.seller_id
  where l.status::text not in ('ended', 'cancelled')
    and (p_status is null or l.status = p_status)
    and (p_category is null or l.category = p_category)
    and (p_seller_id is null or l.seller_id = p_seller_id)
    and (p_governorate is null or s.governorate = p_governorate)
    and (p_min_rating is null or coalesce(s.rating_avg, 0) >= p_min_rating)
    and (
      p_format is null
      or exists (
        select 1 from public.items i
        where i.seller_id = l.seller_id
          and i.selling_method = p_format
          and (
            not exists (select 1 from public.live_items li where li.live_id = l.id)
            or exists (select 1 from public.live_items li where li.live_id = l.id and li.item_id = i.id)
          )
      )
    )
    and (
      (p_min_price is null and p_max_price is null)
      or exists (
        select 1 from public.items i
        where i.seller_id = l.seller_id
          and (p_min_price is null or i.price_millimes >= p_min_price)
          and (p_max_price is null or i.price_millimes <= p_max_price)
      )
    )
    and (
      public.normalize_arabizi(p_query) = ''
      or l.search_text like '%' || public.normalize_arabizi(p_query) || '%'
      or exists (
        select 1 from unnest(l.tags) t
        where t like '%' || public.normalize_arabizi(p_query) || '%'
      )
      or public.normalize_arabizi(p.display_name) like '%' || public.normalize_arabizi(p_query) || '%'
      or exists (
        select 1 from public.items i
        where i.seller_id = l.seller_id
          and i.search_text like '%' || public.normalize_arabizi(p_query) || '%'
      )
    )
  order by
    (l.status = 'live') desc,
    case when p_sort = 'viewers' then l.viewer_count end desc nulls last,
    l.created_at desc
  limit 21 offset (greatest(p_page, 1) - 1) * 20;
$$;

-- Home lists (scope 3.2). popular: most followers. trending: most products
-- held by buyers in the last 7 days. new: shops opened in the last 30 days,
-- newest first. Purchases are private, so only counts leave this function.
create function public.home_sellers(p_kind text, p_limit integer default 10)
returns table (seller_id uuid, score numeric)
language sql
stable
security definer
set search_path = public
as $$
  select t.seller_id, t.score
  from (
    select s.seller_id,
      case p_kind
        when 'popular' then s.follower_count::numeric
        -- Buy presses (first in line or backup) in the last 7 days.
        when 'trending' then (
          select count(*) from purchases pu
          where pu.seller_id = s.seller_id and pu.status <> 'released'
            and pu.created_at > now() - interval '7 days')::numeric
        else extract(epoch from s.created_at)::numeric
      end as score
    from shops s
    join profiles p on p.id = s.seller_id and p.is_seller
    where p_kind in ('popular', 'trending', 'new')
      and (p_kind <> 'new' or s.created_at > now() - interval '30 days')
  ) t
  where p_kind <> 'trending' or t.score > 0
  order by t.score desc, t.seller_id
  limit least(greatest(p_limit, 1), 30);
$$;
revoke execute on function public.home_sellers(text, integer) from public, anon;
grant execute on function public.home_sellers(text, integer) to authenticated;
