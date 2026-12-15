-- P3-11: live statistics and deeper seller analytics (scope 2.13, 2.18).
-- The app adds the numbers up from rows the seller already reads; this adds
-- the two it could not read: shares of a live and the seller's followers
-- with the date they followed.

-- A seller reads who follows them and since when (new followers during a
-- live, follower growth). Buyers still read only their own follows.
create policy "sellers read their followers" on public.follows
  for select to authenticated using (seller_id = auth.uid());

-- One row per person who shared a live, so a share counts once per person.
create table public.live_shares (
  live_id uuid not null references public.lives (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (live_id, user_id)
);

alter table public.live_shares enable row level security;

create policy "own share insert" on public.live_shares
  for insert to authenticated with check (user_id = auth.uid());
create policy "shares read" on public.live_shares
  for select to authenticated
  using (user_id = auth.uid()
         or exists (select 1 from public.lives l where l.id = live_id and l.seller_id = auth.uid()));

revoke update on public.live_shares from authenticated;
