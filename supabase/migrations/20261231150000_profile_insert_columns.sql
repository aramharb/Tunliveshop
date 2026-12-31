-- Closes a hole: "own profile insert" let a new account write its first
-- profile row with is_seller = true, so it became a seller without the
-- owner's approval (scope 18.2). The app may fill only the columns it may
-- already change (20261215010000), plus the id; is_seller keeps its default.
revoke insert on public.profiles from public, anon, authenticated;
grant insert (id, display_name, avatar_path, city, bio, username)
  on public.profiles to authenticated;
