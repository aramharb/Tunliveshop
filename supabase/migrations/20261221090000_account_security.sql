-- Account safety (owner, 18 Dec 2026).
-- * Recovery stays with Google sign-in: FripiLive has no password of its
--   own, so a forgotten, hacked or lost account comes back through Google's
--   checks and a new sign-in. "Sign out my other phones" is Supabase Auth's
--   signOut(scope: others) in the app; nothing is needed here for it.
-- * "My account was hacked": report_hacked_account() freezes the account.
--   While frozen, the account cannot sell, go live, edit its shop or items,
--   buy, bid, make offers or send private messages, and nobody can move its
--   open orders on (no checkout, confirm, ship or cancel; the expiry job
--   leaves them alone). Lives on air end at once and running auctions end
--   unsold.
-- * The owner checks it by hand in the SQL editor:
--     select * from account_freezes where status = 'frozen';
--     select * from audit_log where entity = 'account_freezes';
--     select release_account_freeze('<user id>', 'checked with them');
-- Face confirmation stays out (paid service, sensitive data under INPDP).

create table public.account_freezes (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  status text not null default 'frozen' check (status in ('frozen', 'released')),
  note text check (char_length(note) <= 500),
  reported_at timestamptz not null default now(),
  reviewed_at timestamptz,
  review_note text
);
alter table public.account_freezes enable row level security;
create policy account_freezes_own_read on public.account_freezes
  for select to authenticated using (user_id = auth.uid());
revoke insert, update, delete on public.account_freezes from anon, authenticated;

-- Every report and every release lands in the owner's audit log.
create function public.account_freezes_audit()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into audit_log (actor_id, entity, entity_id, action, details)
  values (auth.uid(), 'account_freezes', new.user_id, lower(tg_op),
    jsonb_build_object(
      'old', case when tg_op = 'INSERT' then null else old.status end,
      'new', new.status,
      'note', coalesce(new.review_note, new.note)));
  return new;
end;
$$;
revoke execute on function public.account_freezes_audit() from public, anon, authenticated;
create trigger account_freezes_audit after insert or update on public.account_freezes
  for each row execute function public.account_freezes_audit();

create function public.is_frozen(p_uid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from account_freezes where user_id = p_uid and status = 'frozen');
$$;
revoke execute on function public.is_frozen(uuid) from public, anon, authenticated;

-- "My account was hacked". A second report while frozen changes nothing.
create function public.report_hacked_account(p_note text default null)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_note text := nullif(btrim(coalesce(p_note, '')), '');
begin
  if v_uid is null then perform rule_error('notOwner'); end if;
  if char_length(v_note) > 500 then perform rule_error('invalidRequest'); end if;
  if is_frozen(v_uid) then return; end if;
  -- Nobody keeps selling in this name. (Before the freeze, so a weekly
  -- live can still plan its next date, which then waits for the check.)
  update auctions set status = 'unsold'
    where seller_id = v_uid and status = 'running';
  update lives set status = 'ended', ended_at = now(), pinned_item_id = null,
      viewer_count = 0
    where seller_id = v_uid and status = 'live';
  insert into account_freezes (user_id, status, note, reported_at)
  values (v_uid, 'frozen', v_note, now())
  on conflict (user_id) do update
    set status = 'frozen', note = excluded.note, reported_at = now(),
        reviewed_at = null, review_note = null;
end;
$$;
revoke execute on function public.report_hacked_account(text) from public, anon;
grant execute on function public.report_hacked_account(text) to authenticated;

-- The owner's answer, from the SQL editor only.
create function public.release_account_freeze(p_user uuid, p_note text default null)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  update account_freezes
    set status = 'released', reviewed_at = now(), review_note = p_note
    where user_id = p_user and status = 'frozen';
  if not found then perform rule_error('notFound'); end if;
end;
$$;
revoke execute on function public.release_account_freeze(uuid, text) from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- What a frozen account cannot do
-- ---------------------------------------------------------------------------
-- Buy Now, bids and accepted offers already go through check_reservation().
create or replace function public.check_reservation(p_uid uuid)
returns void
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_level text := buyer_level(p_uid);
begin
  if is_frozen(p_uid) then perform rule_error('accountFrozen'); end if;
  if v_level = 'blocked' then perform rule_error('accountRestricted'); end if;
  if open_reservations(p_uid) >= reservation_limit(v_level) then
    perform rule_error('reservationLimit');
  end if;
end;
$$;
revoke execute on function public.check_reservation(uuid) from public, anon, authenticated;

-- The frozen person acting on their own shop, items, lives and auctions.
-- Others (buyers whose purchase lowers stock, reviews that move a rating)
-- are not stopped; ending or cancelling a live is still allowed.
create function public.frozen_seller_guard()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is null or auth.uid() <> new.seller_id or not is_frozen(new.seller_id) then
    return new;
  end if;
  if tg_table_name = 'lives' and tg_op = 'UPDATE' then
    if new.status in ('ended', 'cancelled') and new.status is distinct from old.status then
      return new;
    end if;
  end if;
  perform rule_error('accountFrozen');
  return null;
end;
$$;
revoke execute on function public.frozen_seller_guard() from public, anon, authenticated;
create trigger shops_frozen before insert or update on public.shops
  for each row execute function public.frozen_seller_guard();
create trigger items_frozen before insert or update on public.items
  for each row execute function public.frozen_seller_guard();
create trigger lives_frozen before insert or update on public.lives
  for each row execute function public.frozen_seller_guard();
create trigger auctions_frozen before insert on public.auctions
  for each row execute function public.frozen_seller_guard();

-- Open orders of a frozen buyer or seller stay where they are.
create function public.frozen_order_guard()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.status is not distinct from old.status
      or not (is_frozen(old.buyer_id) or is_frozen(old.seller_id)) then
    return new;
  end if;
  -- The expiry job (no signed-in user) skips them quietly.
  if auth.uid() is null then return null; end if;
  perform rule_error('accountFrozen');
  return null;
end;
$$;
revoke execute on function public.frozen_order_guard() from public, anon, authenticated;
create trigger orders_frozen before update on public.orders
  for each row execute function public.frozen_order_guard();

-- No private messages from a frozen account.
create function public.frozen_message_guard()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if is_frozen(new.sender_id) then perform rule_error('accountFrozen'); end if;
  return new;
end;
$$;
revoke execute on function public.frozen_message_guard() from public, anon, authenticated;
create trigger messages_frozen before insert on public.messages
  for each row execute function public.frozen_message_guard();
