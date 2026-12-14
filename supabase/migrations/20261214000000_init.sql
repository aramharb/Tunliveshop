-- Souk Live: first schema. Applied with the Supabase CLI (`supabase db push`),
-- never by hand in the dashboard. Not deployed yet: waits for the keys (M4).
-- Money is integer millimes (1 TND = 1000). See docs/architecture/04.

create extension if not exists pg_trgm;

-- ---------------------------------------------------------------------------
-- Arabizi normaliser. Same rules as lib/core/text/arabizi.dart; keep in sync.
-- ---------------------------------------------------------------------------
create or replace function public.normalize_arabizi(input text)
returns text
language sql
immutable
parallel safe
as $$
  select trim(regexp_replace(
    regexp_replace(
      replace(replace(replace(replace(replace(replace(replace(replace(
        translate(lower(trim(coalesce(input, ''))),
                  'éèêëàâîïôùûç', 'eeeeaaiiouuc'),
        'sh', 'ch'), 'kh', '5'), 'gh', '8'), '7', 'h'),
        '3', 'a'), '9', 'k'), 'q', 'k'), '2', 'a'),
      '(.)\1+', '\1', 'g'),
    '\s+', ' ', 'g'));
$$;

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null check (char_length(display_name) between 1 and 60),
  avatar_path text,
  city text,
  is_seller boolean not null default false,
  bio text check (char_length(bio) <= 500),
  created_at timestamptz not null default now()
);

create table public.items (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null references public.profiles (id) on delete cascade,
  title text not null check (char_length(title) between 1 and 120),
  description text check (char_length(description) <= 2000),
  category text not null,
  price_millimes integer not null check (price_millimes >= 0),
  stock integer not null default 1 check (stock >= 0),
  size text,
  color text,
  condition text,
  photo_paths text[] not null default '{}',
  search_text text generated always as (
    public.normalize_arabizi(title || ' ' || coalesce(description, '') || ' ' || category)
  ) stored,
  created_at timestamptz not null default now()
);

create type public.live_status as enum ('scheduled', 'live', 'ended');

create table public.lives (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null references public.profiles (id) on delete cascade,
  title text not null check (char_length(title) between 1 and 120),
  category text not null,
  status public.live_status not null default 'scheduled',
  scheduled_at timestamptz,
  started_at timestamptz,
  ended_at timestamptz,
  viewer_count integer not null default 0 check (viewer_count >= 0),
  search_text text generated always as (
    public.normalize_arabizi(title || ' ' || category)
  ) stored,
  created_at timestamptz not null default now()
);

create table public.live_items (
  live_id uuid not null references public.lives (id) on delete cascade,
  item_id uuid not null references public.items (id) on delete cascade,
  photo_ok boolean not null default false,
  price_ok boolean not null default false,
  size_ok boolean not null default false,
  condition_ok boolean not null default false,
  stock_ok boolean not null default false,
  checked_at timestamptz,
  pinned_at timestamptz,
  primary key (live_id, item_id)
);

create type public.request_status as enum ('pending', 'held', 'accepted', 'rejected');

-- id is the client UUID, so a retried request is stored once (FE-15).
create table public.live_requests (
  id uuid primary key,
  live_id uuid not null references public.lives (id) on delete cascade,
  item_id uuid not null references public.items (id) on delete cascade,
  buyer_id uuid not null references public.profiles (id) on delete cascade,
  status public.request_status not null default 'pending',
  note text check (char_length(note) <= 280),
  created_at timestamptz not null default now(),
  decided_at timestamptz
);

create type public.order_status as enum ('confirmed', 'shipped', 'delivered', 'cancelled');

create table public.orders (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null unique references public.live_requests (id),
  buyer_id uuid not null references public.profiles (id),
  seller_id uuid not null references public.profiles (id),
  item_id uuid not null references public.items (id),
  price_millimes integer not null check (price_millimes >= 0),
  payment text not null default 'cod' check (payment = 'cod'),
  status public.order_status not null default 'confirmed',
  address text,
  phone text,
  created_at timestamptz not null default now()
);

create table public.follows (
  follower_id uuid not null references public.profiles (id) on delete cascade,
  seller_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (follower_id, seller_id),
  check (follower_id <> seller_id)
);

create table public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references public.profiles (id) on delete cascade,
  target_type text not null check (target_type in ('user', 'live', 'item')),
  target_id uuid not null,
  reason text not null check (char_length(reason) <= 500),
  created_at timestamptz not null default now()
);

create table public.blocks (
  blocker_id uuid not null references public.profiles (id) on delete cascade,
  blocked_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker_id, blocked_id)
);

create table public.device_tokens (
  user_id uuid not null references public.profiles (id) on delete cascade,
  fcm_token text not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, fcm_token)
);

-- ---------------------------------------------------------------------------
-- Indexes
-- ---------------------------------------------------------------------------
create index items_seller_idx on public.items (seller_id);
create index items_search_trgm on public.items using gin (search_text gin_trgm_ops);
create index lives_status_viewers_idx on public.lives (status, viewer_count desc);
create index lives_seller_idx on public.lives (seller_id);
create index lives_search_trgm on public.lives using gin (search_text gin_trgm_ops);
create index live_requests_live_idx on public.live_requests (live_id, created_at);
create index live_requests_buyer_idx on public.live_requests (buyer_id);
create index orders_seller_idx on public.orders (seller_id);
create index orders_buyer_idx on public.orders (buyer_id);

-- ---------------------------------------------------------------------------
-- Row-level security. Privileged changes go through Edge Functions using the
-- service role (request decisions, orders, live status).
-- ---------------------------------------------------------------------------
alter table public.profiles enable row level security;
alter table public.items enable row level security;
alter table public.lives enable row level security;
alter table public.live_items enable row level security;
alter table public.live_requests enable row level security;
alter table public.orders enable row level security;
alter table public.follows enable row level security;
alter table public.reports enable row level security;
alter table public.blocks enable row level security;
alter table public.device_tokens enable row level security;

create policy "profiles readable" on public.profiles
  for select to authenticated using (true);
create policy "own profile insert" on public.profiles
  for insert to authenticated with check (id = auth.uid());
create policy "own profile update" on public.profiles
  for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

create policy "items readable" on public.items
  for select to authenticated using (true);
create policy "own items write" on public.items
  for all to authenticated
  using (seller_id = auth.uid()) with check (seller_id = auth.uid());

create policy "lives readable" on public.lives
  for select to authenticated using (true);
-- Sellers create and edit their scheduled lives; going live and ending are
-- done by Edge Functions / the LiveKit webhook.
create policy "own lives insert" on public.lives
  for insert to authenticated
  with check (seller_id = auth.uid() and status = 'scheduled');
create policy "own lives update" on public.lives
  for update to authenticated
  using (seller_id = auth.uid() and status = 'scheduled')
  with check (seller_id = auth.uid() and status = 'scheduled');

create policy "live items readable" on public.live_items
  for select to authenticated using (true);
create policy "live items seller write" on public.live_items
  for all to authenticated
  using (exists (select 1 from public.lives l where l.id = live_id and l.seller_id = auth.uid()))
  with check (
    exists (select 1 from public.lives l where l.id = live_id and l.seller_id = auth.uid())
    and exists (select 1 from public.items i where i.id = item_id and i.seller_id = auth.uid())
  );

-- Inserts go through the `live-request` function; reads are direct.
create policy "requests buyer or seller read" on public.live_requests
  for select to authenticated using (
    buyer_id = auth.uid()
    or exists (select 1 from public.lives l where l.id = live_id and l.seller_id = auth.uid())
  );

create policy "orders parties read" on public.orders
  for select to authenticated using (buyer_id = auth.uid() or seller_id = auth.uid());

create policy "own follows" on public.follows
  for all to authenticated
  using (follower_id = auth.uid()) with check (follower_id = auth.uid());

create policy "own reports insert" on public.reports
  for insert to authenticated with check (reporter_id = auth.uid());

create policy "own blocks" on public.blocks
  for all to authenticated
  using (blocker_id = auth.uid()) with check (blocker_id = auth.uid());

create policy "own device tokens" on public.device_tokens
  for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- ---------------------------------------------------------------------------
-- Discovery search (FE-22): server-side filters, 20 per page.
-- ---------------------------------------------------------------------------
create or replace function public.search_lives(
  p_query text default '',
  p_category text default null,
  p_status public.live_status default null,
  p_seller_id uuid default null,
  p_min_price integer default null,
  p_max_price integer default null,
  p_sort text default 'viewers',
  p_page integer default 1
)
returns setof public.lives
language sql
stable
security invoker
as $$
  select l.*
  from public.lives l
  join public.profiles p on p.id = l.seller_id
  where l.status <> 'ended'
    and (p_status is null or l.status = p_status)
    and (p_category is null or l.category = p_category)
    and (p_seller_id is null or l.seller_id = p_seller_id)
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
-- 21 rows: the app shows 20 and uses the 21st to know a next page exists.
