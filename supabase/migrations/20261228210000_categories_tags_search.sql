-- Scope 18.6: subcategories, product tags, and search by name, description,
-- category and tag over lives and products.
--
-- A category id is `<group>` or `<group>.<leaf>`. The app holds the catalogue
-- (lib/core/catalog) and the names of its ids in every language, so it sends
-- with a search which ids each typed word names. The same rules are in
-- lib/features/discovery/data/fake_live_repository.dart.

alter table public.items
  add column tags text[] not null default '{}' check (cardinality(tags) <= 10);
create index items_tags_idx on public.items using gin (tags);

comment on column public.items.tags is
  'Tag ids ticked by the seller: lower case, no #, no duplicates, 10 at most.';

-- Lower case, trimmed, no `#`, no duplicates, the first 10, in the order
-- given (`normalizeTags` in the app).
create function public.normalize_item_tags() returns trigger
language plpgsql as $$
begin
  new.tags := array(
    select t.tag from (
      select regexp_replace(lower(raw), '^[\s#]+|[\s#]+$', '', 'g') as tag, min(n) as n
      from unnest(new.tags) with ordinality u(raw, n)
      group by 1
    ) t
    where t.tag <> ''
    order by t.n
    limit 10
  );
  return new;
end;
$$;
create trigger items_tags before insert or update of tags on public.items
  for each row execute function public.normalize_item_tags();

-- A group finds itself and everything under it, a leaf only itself.
create function public.matches_category(p_value text, p_filter text)
returns boolean
language sql immutable parallel safe
as $$
  select p_value = p_filter or starts_with(p_value, p_filter || '.');
$$;

-- p_groups: [["coton", "souf"], ["sif"]] — one tag of each inner list.
create function public.matches_tag_groups(p_tags text[], p_groups jsonb)
returns boolean
language sql immutable parallel safe
as $$
  select not exists (
    select 1 from jsonb_array_elements(p_groups) g where not (g ?| p_tags)
  );
$$;

-- The words of a search, normalised.
create function public.search_words(p_query text)
returns text[]
language sql immutable parallel safe
as $$
  select array_remove(string_to_array(public.normalize_arabizi(p_query), ' '), '');
$$;

-- Every word is in the normalised text, in a tag, or names the category or
-- one of the tags. p_labels: {"mrawel": {"categories": ["hwayej.mrawel"],
-- "tags": []}}, keyed by normalised word.
create function public.matches_words(
  p_words text[], p_text text, p_category text, p_tags text[], p_labels jsonb
)
returns boolean
language sql immutable parallel safe
as $$
  select not exists (
    select 1 from unnest(p_words) w
    where not (
      strpos(p_text, w) > 0
      or exists (
        select 1 from unnest(p_tags) t
        where strpos(public.normalize_arabizi(t), w) > 0
      )
      or exists (
        select 1 from jsonb_array_elements_text(p_labels -> w -> 'categories') c
        where public.matches_category(p_category, c)
      )
      or coalesce((p_labels -> w -> 'tags') ?| p_tags, false)
    )
  );
$$;

drop function public.search_lives(
  text, text, public.live_status, uuid, integer, integer, text, integer,
  public.governorate, numeric, public.selling_method
);

-- p_tags: see matches_tag_groups. p_labels: see matches_words.
-- A live has a category or the ticked tags when it does itself, or when an
-- active product it shows does (its own list, or the seller's products when
-- the list is empty). Words are all in the live and seller texts, or all in
-- one active product of the seller.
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
  p_format public.selling_method default null,
  p_tags jsonb default '[]',
  p_labels jsonb default '{}'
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
  cross join (select public.search_words(p_query) as words) q
  where l.status::text not in ('ended', 'cancelled')
    and (p_status is null or l.status = p_status)
    and (p_seller_id is null or l.seller_id = p_seller_id)
    and (p_governorate is null or s.governorate = p_governorate)
    and (p_min_rating is null or coalesce(s.rating_avg, 0) >= p_min_rating)
    and (
      p_category is null
      or public.matches_category(l.category, p_category)
      or exists (
        select 1 from public.items i
        where i.seller_id = l.seller_id
          and i.status = 'active'
          and public.matches_category(i.category, p_category)
          and (
            not exists (select 1 from public.live_items li where li.live_id = l.id)
            or exists (select 1 from public.live_items li where li.live_id = l.id and li.item_id = i.id)
          )
      )
    )
    and (
      public.matches_tag_groups(l.tags, p_tags)
      or exists (
        select 1 from public.items i
        where i.seller_id = l.seller_id
          and i.status = 'active'
          and public.matches_tag_groups(i.tags, p_tags)
          and (
            not exists (select 1 from public.live_items li where li.live_id = l.id)
            or exists (select 1 from public.live_items li where li.live_id = l.id and li.item_id = i.id)
          )
      )
    )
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
      public.matches_words(
        q.words, l.search_text || ' ' || public.normalize_arabizi(p.display_name),
        l.category, l.tags, p_labels
      )
      or exists (
        select 1 from public.items i
        where i.seller_id = l.seller_id
          and i.status = 'active'
          and public.matches_words(q.words, i.search_text, i.category, i.tags, p_labels)
      )
    )
  order by
    (l.status = 'live') desc,
    case when p_sort = 'viewers' then l.viewer_count end desc nulls last,
    l.created_at desc
  limit 21 offset (greatest(p_page, 1) - 1) * 20;
$$;

-- Products on sale outside a live, for the buyer's search, newest first.
-- 21 rows: the app shows 20 and uses the 21st to know a next page exists.
create function public.search_products(
  p_query text default '',
  p_category text default null,
  p_seller_id uuid default null,
  p_min_price integer default null,
  p_max_price integer default null,
  p_page integer default 1,
  p_governorate public.governorate default null,
  p_min_rating numeric default null,
  p_format public.selling_method default null,
  p_tags jsonb default '[]',
  p_labels jsonb default '{}'
)
returns setof public.items
language sql
stable
security invoker
as $$
  select i.*
  from public.items i
  left join public.shops s on s.seller_id = i.seller_id
  where i.status = 'active'
    and i.stock > 0
    and not i.live_only
    and (p_category is null or public.matches_category(i.category, p_category))
    and (p_seller_id is null or i.seller_id = p_seller_id)
    and (p_min_price is null or i.price_millimes >= p_min_price)
    and (p_max_price is null or i.price_millimes <= p_max_price)
    and (p_governorate is null or s.governorate = p_governorate)
    and (p_min_rating is null or coalesce(s.rating_avg, 0) >= p_min_rating)
    and (p_format is null or i.selling_method = p_format)
    and public.matches_tag_groups(i.tags, p_tags)
    and public.matches_words(
      public.search_words(p_query), i.search_text, i.category, i.tags, p_labels
    )
  order by i.created_at desc, i.id
  limit 21 offset (greatest(p_page, 1) - 1) * 20;
$$;

-- As before (20261217120000_ranking.sql, grants kept), with categories compared
-- by group: buying hwayej.robe recommends every hwayej live.
create or replace function public.recommended_lives(p_limit integer default 20)
returns table (live_id uuid, score numeric, reason text)
language sql
stable
security definer
set search_path = public
as $$
  with me as (select auth.uid() as id),
  followed as (
    select f.seller_id from follows f, me where f.follower_id = me.id
  ),
  interests as (
    select split_part(i.category, '.', 1) as grp from purchases pu join items i on i.id = pu.item_id, me
      where pu.buyer_id = me.id
    union select split_part(l.category, '.', 1) from bookmarks b join lives l on l.id = b.live_id, me
      where b.user_id = me.id
    union select split_part(i.category, '.', 1) as grp from bookmarks b join items i on i.id = b.item_id, me
      where b.user_id = me.id
    union select split_part(l.category, '.', 1) from lives l join followed f on f.seller_id = l.seller_id
  ),
  alike as (
    select distinct s.seller_id
    from shops s, shops fs
    where fs.seller_id in (select seller_id from followed)
      and s.seller_id not in (select seller_id from followed)
      and exists (
        select 1 from unnest(s.categories) a join unnest(fs.categories) b
          on split_part(a, '.', 1) = split_part(b, '.', 1)
      )
  ),
  scored as (
    select l.id,
      (l.seller_id in (select seller_id from followed)) as is_followed,
      (split_part(l.category, '.', 1) in (select grp from interests)) as is_interest,
      (l.seller_id in (select seller_id from alike)) as is_similar,
      coalesce(s.created_at > now() - interval '30 days', false) as is_new,
      (select st.score from seller_stats(l.seller_id) st) as seller_score,
      l.viewer_count, l.status
    from lives l
    left join shops s on s.seller_id = l.seller_id, me
    where me.id is not null
      and l.seller_id <> me.id
      and (l.status = 'live'
        or (l.status = 'scheduled' and l.scheduled_at <= now() + interval '7 days'))
  )
  select id,
    round(
      case when is_followed then 30 else 0 end
      + case when is_interest then 20 else 0 end
      + case when is_similar then 10 else 0 end
      + case when is_new then 8 else 0 end
      + case when status = 'live' then 10 else 0 end
      + least(10, ln(1 + viewer_count::numeric) * 2)
      + coalesce(seller_score, 0) * 0.3, 1),
    case
      when is_followed then 'followed'
      when is_interest then 'interest'
      when is_similar then 'similar'
      when is_new then 'new_seller'
      else 'popular'
    end
  from scored
  order by 2 desc, id
  limit least(greatest(p_limit, 1), 50);
$$;
