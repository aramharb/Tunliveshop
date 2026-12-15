-- P3-12: trust and fraud (scope 4.5 and 12).
-- * Buyer reliability from their own order history (unconfirmed and refused
--   orders), with an owner override in account_restrictions.
-- * Configurable limits on open reservations; restricted buyers get a lower
--   one, blocked accounts cannot buy, bid or make offers.
-- * Appeals against a restriction, read by the owner.
-- * Rate limits on purchases, bids, comments, private messages, offers and
--   reports, in the database so no path skips them.
-- * Fraud flags (new-account bids, risky bidders, one-seller bidders, shared
--   phone numbers) and an audit log of purchases, auctions and restrictions,
--   both readable only by the owner (service role).
-- Phone OTP stays out (scope 18.1: SMS costs money).

-- ---------------------------------------------------------------------------
-- Settings (owner edits them in the SQL editor)
-- ---------------------------------------------------------------------------
create table public.trust_settings (
  id boolean primary key default true check (id),
  max_open_reservations integer not null default 10
    check (max_open_reservations between 1 and 100),
  restricted_max_open_reservations integer not null default 2
    check (restricted_max_open_reservations between 0 and 100),
  -- Over this window (days), 2 refused deliveries or 3 unconfirmed orders
  -- restrict a buyer; 1 refusal or 2 unconfirmed orders put them on watch.
  history_days integer not null default 180 check (history_days between 7 and 730)
);
insert into public.trust_settings default values;
alter table public.trust_settings enable row level security;
revoke all on public.trust_settings from anon, authenticated;

-- ---------------------------------------------------------------------------
-- Owner override: 'none' lifts an automatic restriction (after an appeal),
-- 'limited' restricts, 'blocked' stops buying, bidding and offers.
-- ---------------------------------------------------------------------------
create table public.account_restrictions (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  level text not null check (level in ('none', 'limited', 'blocked')),
  reason text check (char_length(reason) <= 300),
  until timestamptz,
  set_at timestamptz not null default now()
);
alter table public.account_restrictions enable row level security;
create policy "restriction own read" on public.account_restrictions
  for select to authenticated using (user_id = auth.uid());
revoke insert, update, delete on public.account_restrictions from anon, authenticated;

-- Counts over the settings window.
create function public.buyer_history(p_uid uuid)
returns table (completed integer, refused integer, unconfirmed integer)
language sql
stable
security definer
set search_path = public
as $$
  with s as (select history_days from trust_settings),
  o as (
    select o.* from orders o, s
    where o.buyer_id = p_uid
      and o.created_at > now() - make_interval(days => s.history_days)
  )
  select
    (select count(*) from o where o.status in ('delivered', 'completed'))::integer,
    (select count(*) from o where exists (
       select 1 from order_events e where e.order_id = o.id and e.status = 'refused'
     ))::integer,
    (select count(*) from o where o.status = 'expired')::integer;
$$;
revoke execute on function public.buyer_history(uuid) from public, anon, authenticated;

-- 'new', 'good', 'watch', 'restricted' or 'blocked'.
create function public.buyer_level(p_uid uuid)
returns text
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_override text;
  h record;
begin
  select level into v_override from account_restrictions
  where user_id = p_uid and (until is null or until > now());
  if v_override = 'blocked' then return 'blocked'; end if;
  if v_override = 'limited' then return 'restricted'; end if;
  select * into h from buyer_history(p_uid);
  if h.refused >= 2 or h.unconfirmed >= 3 then
    -- The owner lifted the automatic restriction: keep watching.
    if v_override = 'none' then return 'watch'; end if;
    return 'restricted';
  end if;
  if h.refused >= 1 or h.unconfirmed >= 2 then return 'watch'; end if;
  if h.completed = 0 then return 'new'; end if;
  return 'good';
end;
$$;
revoke execute on function public.buyer_level(uuid) from public, anon, authenticated;

-- Purchases still waiting on the buyer or the seller: reserved or in line,
-- not yet in a confirmed order.
create function public.open_reservations(p_uid uuid)
returns integer
language sql
stable
security definer
set search_path = public
as $$
  select count(*)::integer from purchases p
  left join orders o on o.id = p.order_id
  where p.buyer_id = p_uid
    and p.status in ('reserved', 'backup')
    and (o.id is null or o.status in ('open', 'awaiting_seller'));
$$;
revoke execute on function public.open_reservations(uuid) from public, anon, authenticated;

create function public.reservation_limit(p_level text)
returns integer
language sql
stable
security definer
set search_path = public
as $$
  select case p_level
    when 'blocked' then 0
    when 'restricted' then restricted_max_open_reservations
    else max_open_reservations
  end
  from trust_settings;
$$;
revoke execute on function public.reservation_limit(text) from public, anon, authenticated;

-- Raises accountRestricted or reservationLimit.
create function public.check_reservation(p_uid uuid)
returns void
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_level text := buyer_level(p_uid);
begin
  if v_level = 'blocked' then perform rule_error('accountRestricted'); end if;
  if open_reservations(p_uid) >= reservation_limit(v_level) then
    perform rule_error('reservationLimit');
  end if;
end;
$$;
revoke execute on function public.check_reservation(uuid) from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- Rate limits: one row per person and action, a fixed window.
-- ---------------------------------------------------------------------------
create table public.rate_hits (
  user_id uuid not null references public.profiles (id) on delete cascade,
  action text not null,
  window_start timestamptz not null,
  hits integer not null,
  primary key (user_id, action)
);
alter table public.rate_hits enable row level security;
revoke all on public.rate_hits from anon, authenticated;

create function public.take_rate(p_uid uuid, p_action text, p_max integer, p_seconds integer)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_hits integer;
begin
  insert into rate_hits as r (user_id, action, window_start, hits)
  values (p_uid, p_action, now(), 1)
  on conflict (user_id, action) do update set
    window_start = case
      when r.window_start <= now() - make_interval(secs => p_seconds) then now()
      else r.window_start end,
    hits = case
      when r.window_start <= now() - make_interval(secs => p_seconds) then 1
      else r.hits + 1 end
  returning hits into v_hits;
  if v_hits > p_max then perform rule_error('tooManyRequests'); end if;
end;
$$;
revoke execute on function public.take_rate(uuid, text, integer, integer) from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- Fraud flags and audit log (owner only)
-- ---------------------------------------------------------------------------
create table public.fraud_flags (
  id bigint generated always as identity primary key,
  kind text not null check (kind in (
    'new_account_bid', 'risky_bidder', 'one_seller_bidder', 'shared_phone'
  )),
  user_id uuid not null references public.profiles (id) on delete cascade,
  ref_id uuid not null,
  details jsonb not null default '{}',
  created_at timestamptz not null default now(),
  reviewed boolean not null default false,
  unique (kind, user_id, ref_id)
);
alter table public.fraud_flags enable row level security;
revoke all on public.fraud_flags from anon, authenticated;

create function public.flag(p_kind text, p_uid uuid, p_ref uuid, p_details jsonb)
returns void
language sql
security definer
set search_path = public
as $$
  insert into fraud_flags (kind, user_id, ref_id, details)
  values (p_kind, p_uid, p_ref, p_details)
  on conflict (kind, user_id, ref_id) do nothing;
$$;
revoke execute on function public.flag(text, uuid, uuid, jsonb) from public, anon, authenticated;

create table public.audit_log (
  id bigint generated always as identity primary key,
  at timestamptz not null default now(),
  actor_id uuid,
  entity text not null,
  entity_id uuid not null,
  action text not null,
  details jsonb not null default '{}'
);
create index audit_log_entity on public.audit_log (entity, entity_id, id);
alter table public.audit_log enable row level security;
revoke all on public.audit_log from anon, authenticated;

create function public.audit_row()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_id uuid;
  v_details jsonb;
begin
  if tg_table_name = 'account_restrictions' then
    v_id := coalesce(new.user_id, old.user_id);
    v_details := jsonb_build_object(
      'old', case when tg_op = 'INSERT' then null else old.level end,
      'new', case when tg_op = 'DELETE' then null else new.level end
    );
  elsif tg_op = 'INSERT' then
    v_id := new.id;
    v_details := jsonb_build_object('status', new.status);
    if tg_table_name = 'purchases' then
      v_details := v_details || jsonb_build_object(
        'buyer', new.buyer_id, 'item', new.item_id, 'live', new.live_id,
        'price_millimes', new.price_millimes);
    end if;
  else
    if new.status is not distinct from old.status then return new; end if;
    v_id := new.id;
    v_details := jsonb_build_object('old', old.status, 'new', new.status);
  end if;
  insert into audit_log (actor_id, entity, entity_id, action, details)
  values (auth.uid(), tg_table_name, v_id, lower(tg_op), v_details);
  return coalesce(new, old);
end;
$$;
revoke execute on function public.audit_row() from public, anon, authenticated;

create trigger purchases_audit after insert or update of status on public.purchases
  for each row execute function public.audit_row();
create trigger auctions_audit after insert or update of status on public.auctions
  for each row execute function public.audit_row();
create trigger restrictions_audit after insert or update or delete on public.account_restrictions
  for each row execute function public.audit_row();

-- ---------------------------------------------------------------------------
-- Checks on the way in
-- ---------------------------------------------------------------------------
-- Buy Now (not auction wins, which were already checked at the bid).
create function public.purchases_trust()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.auction_id is null then
    perform take_rate(new.buyer_id, 'purchase', 20, 60);
    perform check_reservation(new.buyer_id);
  end if;
  return new;
end;
$$;
revoke execute on function public.purchases_trust() from public, anon, authenticated;
create trigger purchases_trust before insert on public.purchases
  for each row execute function public.purchases_trust();

create function public.bids_trust()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  perform take_rate(new.bidder_id, 'bid', 30, 60);
  perform check_reservation(new.bidder_id);
  return new;
end;
$$;
revoke execute on function public.bids_trust() from public, anon, authenticated;
create trigger bids_trust before insert on public.bids
  for each row execute function public.bids_trust();

-- Flags only: they never stop the bid.
create function public.bids_flags()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_seller uuid;
  v_level text;
  v_created timestamptz;
  v_auctions integer;
  v_other integer;
begin
  select seller_id into v_seller from auctions where id = new.auction_id;
  v_level := buyer_level(new.bidder_id);
  if v_level in ('watch', 'restricted') then
    perform flag('risky_bidder', new.bidder_id, new.auction_id,
                 jsonb_build_object('level', v_level));
  end if;
  select created_at into v_created from profiles where id = new.bidder_id;
  if v_created > now() - interval '24 hours' then
    perform flag('new_account_bid', new.bidder_id, new.auction_id,
                 jsonb_build_object('amount_millimes', new.amount_millimes));
  end if;
  -- Bids on 3 or more auctions of one seller in 30 days, none elsewhere and
  -- never a purchase: a pattern of pushing prices up for that seller.
  select count(distinct a.id) filter (where a.seller_id = v_seller),
         count(*) filter (where a.seller_id <> v_seller)
    into v_auctions, v_other
  from bids b join auctions a on a.id = b.auction_id
  where b.bidder_id = new.bidder_id and b.created_at > now() - interval '30 days';
  if v_auctions >= 3 and v_other = 0
     and not exists (select 1 from purchases where buyer_id = new.bidder_id) then
    perform flag('one_seller_bidder', new.bidder_id, v_seller,
                 jsonb_build_object('auctions', v_auctions));
  end if;
  return new;
end;
$$;
revoke execute on function public.bids_flags() from public, anon, authenticated;
create trigger bids_flags after insert on public.bids
  for each row execute function public.bids_flags();

-- Offers: blocked accounts cannot make them.
create function public.offers_trust()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  perform take_rate(new.buyer_id, 'offer', 10, 60);
  if buyer_level(new.buyer_id) = 'blocked' then
    perform rule_error('accountRestricted');
  end if;
  return new;
end;
$$;
revoke execute on function public.offers_trust() from public, anon, authenticated;
create trigger offers_trust before insert on public.price_offers
  for each row execute function public.offers_trust();

create function public.rate_comment()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.kind = 'comment' then
    perform take_rate(new.author_id, 'comment', 20, 60);
  end if;
  return new;
end;
$$;
revoke execute on function public.rate_comment() from public, anon, authenticated;
create trigger live_messages_rate before insert on public.live_messages
  for each row execute function public.rate_comment();

create function public.rate_message()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  perform take_rate(new.sender_id, 'message', 30, 60);
  return new;
end;
$$;
revoke execute on function public.rate_message() from public, anon, authenticated;
create trigger messages_rate before insert on public.messages
  for each row execute function public.rate_message();

create function public.rate_report()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  perform take_rate(new.reporter_id, 'report', 10, 3600);
  return new;
end;
$$;
revoke execute on function public.rate_report() from public, anon, authenticated;
create trigger reports_rate before insert on public.reports
  for each row execute function public.rate_report();

-- The same phone on two accounts.
create function public.addresses_flags()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_other uuid;
begin
  for v_other in
    select distinct user_id from addresses
    where user_id <> new.user_id
      and (phone = new.phone or second_phone = new.phone)
  loop
    perform flag('shared_phone', new.user_id, v_other,
                 jsonb_build_object('phone', new.phone));
  end loop;
  return new;
end;
$$;
revoke execute on function public.addresses_flags() from public, anon, authenticated;
create trigger addresses_flags after insert or update of phone on public.addresses
  for each row execute function public.addresses_flags();

-- ---------------------------------------------------------------------------
-- Appeals: "my restriction is wrong" (scope 4.5)
-- ---------------------------------------------------------------------------
create table public.restriction_appeals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  message text not null check (char_length(btrim(message)) between 10 and 500),
  status text not null default 'open' check (status in ('open', 'answered')),
  answer text check (char_length(answer) <= 500),
  created_at timestamptz not null default now()
);
create unique index restriction_appeals_one_open
  on public.restriction_appeals (user_id) where status = 'open';
alter table public.restriction_appeals enable row level security;
create policy "appeal own read" on public.restriction_appeals
  for select to authenticated using (user_id = auth.uid());
-- Only a restricted or blocked account appeals, and the owner answers.
create policy "appeal own insert" on public.restriction_appeals
  for insert to authenticated
  with check (
    user_id = auth.uid() and status = 'open' and answer is null
  );
revoke update, delete on public.restriction_appeals from anon, authenticated;

create function public.appeal_allowed()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if buyer_level(new.user_id) not in ('restricted', 'blocked') then
    perform rule_error('invalidAppeal');
  end if;
  if exists (select 1 from restriction_appeals
             where user_id = new.user_id and status = 'open') then
    perform rule_error('appealOpen');
  end if;
  new.message := btrim(new.message);
  if char_length(new.message) not between 10 and 500 then
    perform rule_error('invalidAppeal');
  end if;
  return new;
end;
$$;
revoke execute on function public.appeal_allowed() from public, anon, authenticated;
create trigger restriction_appeals_check before insert on public.restriction_appeals
  for each row execute function public.appeal_allowed();

-- ---------------------------------------------------------------------------
-- What the app shows the person about themselves
-- ---------------------------------------------------------------------------
create function public.my_trust()
returns table (
  level text,
  open_reservations integer,
  reservation_limit integer,
  restricted_until timestamptz,
  appeal_status text
)
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_level text;
begin
  if v_uid is null then return; end if;
  v_level := buyer_level(v_uid);
  return query select
    v_level,
    public.open_reservations(v_uid),
    public.reservation_limit(v_level),
    (select r.until from account_restrictions r
      where r.user_id = v_uid and r.level <> 'none'
        and (r.until is null or r.until > now())),
    (select a.status from restriction_appeals a
      where a.user_id = v_uid order by a.created_at desc limit 1);
end;
$$;
revoke execute on function public.my_trust() from public, anon;
grant execute on function public.my_trust() to authenticated;
