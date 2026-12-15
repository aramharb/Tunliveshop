-- P3-01: following sellers, bookmarks of products and lives, saved searches.

-- Only a shop can be followed. The follower count is kept on the shop so the
-- shop page does not count rows it cannot read (follows are private).
alter table public.shops add column follower_count integer not null default 0;

create function public.check_follow() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if not exists (select 1 from shops where seller_id = new.seller_id) then
    perform rule_error('notFound');
  end if;
  return new;
end;
$$;
create trigger follows_check before insert on public.follows
  for each row execute function public.check_follow();

create function public.count_followers() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'INSERT' then
    update shops set follower_count = follower_count + 1 where seller_id = new.seller_id;
  else
    update shops set follower_count = greatest(follower_count - 1, 0)
      where seller_id = old.seller_id;
  end if;
  return null;
end;
$$;
create trigger follows_count after insert or delete on public.follows
  for each row execute function public.count_followers();

-- Only the follow triggers move the count; a seller's own edit keeps it.
create function public.keep_follower_count() returns trigger
language plpgsql as $$
begin
  if pg_trigger_depth() <= 1 then new.follower_count := old.follower_count; end if;
  return new;
end;
$$;
create trigger shops_keep_follower_count before update of follower_count on public.shops
  for each row execute function public.keep_follower_count();

-- Follows are added or removed, never edited.
revoke update on public.follows from authenticated;

create table public.bookmarks (
  user_id uuid not null references public.profiles (id) on delete cascade,
  item_id uuid references public.items (id) on delete cascade,
  live_id uuid references public.lives (id) on delete cascade,
  created_at timestamptz not null default now(),
  check (num_nonnulls(item_id, live_id) = 1)
);
create unique index bookmarks_item on public.bookmarks (user_id, item_id) where item_id is not null;
create unique index bookmarks_live on public.bookmarks (user_id, live_id) where live_id is not null;
alter table public.bookmarks enable row level security;
create policy "own bookmarks" on public.bookmarks
  for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
revoke all on public.bookmarks from anon, authenticated;
grant select, insert, delete on public.bookmarks to authenticated;

-- A saved search keeps the discovery filter as the app sends it (query,
-- category, prices, status, sort), at most 20 per person.
create table public.saved_searches (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  name text not null check (char_length(btrim(name)) between 1 and 60),
  filter jsonb not null check (jsonb_typeof(filter) = 'object'),
  created_at timestamptz not null default now()
);
create index saved_searches_user on public.saved_searches (user_id, created_at desc);
alter table public.saved_searches enable row level security;
create policy "own saved searches" on public.saved_searches
  for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
revoke all on public.saved_searches from anon, authenticated;
grant select, insert, delete on public.saved_searches to authenticated;

create function public.limit_saved_searches() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if (select count(*) from saved_searches where user_id = new.user_id) >= 20 then
    perform rule_error('limitReached');
  end if;
  return new;
end;
$$;
create trigger saved_searches_limit before insert on public.saved_searches
  for each row execute function public.limit_saved_searches();
