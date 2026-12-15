-- P1-01: usernames, private phone numbers and delivery addresses (scope 3.1).

-- Usernames: 3 to 20 characters, a-z 0-9 _ . (same rule as isValidUsername).
alter table public.profiles
  add column username text unique
    check (username ~ '^[a-z0-9_.]{3,20}$');

-- Users may change only these profile columns; is_seller is set by the owner
-- (seller verification is manual, scope 18.2).
revoke update on public.profiles from authenticated;
grant update (display_name, avatar_path, city, bio, username)
  on public.profiles to authenticated;

-- Phone numbers stay private: only the owner reads their own.
create table public.profile_contacts (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  phone text check (phone ~ '^\+216[234579][0-9]{7}$'),
  updated_at timestamptz not null default now()
);

alter table public.profile_contacts enable row level security;
create policy "own contact" on public.profile_contacts
  for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

create type public.governorate as enum (
  'tunis', 'ariana', 'ben_arous', 'manouba', 'nabeul', 'zaghouan', 'bizerte',
  'beja', 'jendouba', 'kef', 'siliana', 'sousse', 'monastir', 'mahdia', 'sfax',
  'kairouan', 'kasserine', 'sidi_bouzid', 'gabes', 'medenine', 'tataouine',
  'gafsa', 'tozeur', 'kebili'
);

create table public.addresses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  label text check (char_length(label) <= 40),
  recipient_name text not null check (char_length(btrim(recipient_name)) between 1 and 80),
  phone text not null check (phone ~ '^\+216[234579][0-9]{7}$'),
  second_phone text check (second_phone ~ '^\+216[234579][0-9]{7}$'),
  governorate public.governorate not null,
  delegation text not null check (char_length(btrim(delegation)) between 1 and 80),
  street text not null check (char_length(btrim(street)) between 1 and 200),
  instructions text check (char_length(instructions) <= 300),
  is_default boolean not null default false,
  created_at timestamptz not null default now()
);

create index addresses_user_idx on public.addresses (user_id, created_at);
create unique index addresses_one_default
  on public.addresses (user_id) where is_default;

alter table public.addresses enable row level security;
create policy "own addresses" on public.addresses
  for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Keeps exactly one default per user: the first address is the default, a new
-- default clears the old one, and deleting the default promotes the oldest.
create function public.addresses_before_write() returns trigger
language plpgsql as $$
begin
  -- Rows changed by this trigger's own update below pass through as is.
  if pg_trigger_depth() > 1 then
    return new;
  end if;
  if not exists (
    select 1 from public.addresses
    where user_id = new.user_id and is_default and id <> new.id
  ) then
    new.is_default := true;
  end if;
  if new.is_default then
    update public.addresses set is_default = false
    where user_id = new.user_id and is_default and id <> new.id;
  end if;
  return new;
end $$;

create trigger addresses_before_write
  before insert or update of is_default on public.addresses
  for each row execute function public.addresses_before_write();

create function public.addresses_after_delete() returns trigger
language plpgsql as $$
begin
  if old.is_default then
    update public.addresses set is_default = true
    where id = (
      select id from public.addresses
      where user_id = old.user_id order by created_at, id limit 1
    );
  end if;
  return null;
end $$;

create trigger addresses_after_delete
  after delete on public.addresses
  for each row execute function public.addresses_after_delete();
