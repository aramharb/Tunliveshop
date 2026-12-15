-- P2-10: notifications (scope 3.15, 2.3 low stock, 2.1 verification). The
-- database writes one row per event for the person concerned, if their
-- preferences allow it. The app shows them in its list (realtime); the
-- notify Edge Function turns new rows into phone pushes once the Firebase
-- keys exist (Milestone 4). Texts are written by the app from kind + data.
create type public.notification_kind as enum (
  'followed_live',        -- a seller you follow went live
  'purchase_confirmed',   -- your Buy Now holds the product
  'outbid',               -- someone bid higher than you
  'auction_won',          -- you won an auction
  'order_update',         -- an order changed status
  'request_update',       -- a cancellation or problem report changed
  'low_stock',            -- seller: a product is about to run out
  'application_reviewed'  -- your seller application got an answer
);

create table public.notifications (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles (id) on delete cascade,
  kind public.notification_kind not null,
  data jsonb not null default '{}',
  created_at timestamptz not null default now(),
  read_at timestamptz,
  pushed_at timestamptz
);
create index notifications_user on public.notifications (user_id, id desc);
create index notifications_unpushed on public.notifications (id) where pushed_at is null;

-- What each person wants to hear about. No row means everything.
create table public.notification_prefs (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  lives boolean not null default true,
  auctions boolean not null default true,
  orders boolean not null default true,
  selling boolean not null default true,
  updated_at timestamptz not null default now()
);

-- Phone push tokens (FCM) exist since the first migration; the platform
-- picks the push format.
alter table public.device_tokens
  add column platform text check (platform in ('android', 'ios'));

alter table public.notifications enable row level security;
alter table public.notification_prefs enable row level security;

create policy "own notifications readable" on public.notifications
  for select to authenticated using (user_id = auth.uid());
create policy "own notifications marked read" on public.notifications
  for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
-- Supabase grants every table to app users by default: keep only reading
-- and marking read.
revoke all on public.notifications from anon, authenticated;
grant select on public.notifications to authenticated;
grant update (read_at) on public.notifications to authenticated;

create policy "own prefs" on public.notification_prefs
  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
grant select, insert, update on public.notification_prefs to authenticated;


create function public.notification_group(p_kind public.notification_kind)
returns text language sql immutable as $$
  select case p_kind
    when 'followed_live' then 'lives'
    when 'outbid' then 'auctions'
    when 'auction_won' then 'auctions'
    when 'low_stock' then 'selling'
    when 'application_reviewed' then 'selling'
    else 'orders'
  end
$$;

create function public.notify_user(p_user uuid, p_kind public.notification_kind, p_data jsonb)
returns void language plpgsql security definer set search_path = public as $$
declare
  v_prefs public.notification_prefs;
  v_group text := notification_group(p_kind);
begin
  if p_user is null then return; end if;
  select * into v_prefs from notification_prefs where user_id = p_user;
  if found and not (case v_group
      when 'lives' then v_prefs.lives
      when 'auctions' then v_prefs.auctions
      when 'selling' then v_prefs.selling
      else v_prefs.orders
    end) then
    return;
  end if;
  insert into notifications (user_id, kind, data) values (p_user, p_kind, coalesce(p_data, '{}'));
end;
$$;
revoke execute on function public.notify_user(uuid, public.notification_kind, jsonb)
  from public, anon, authenticated;

-- A followed seller goes live.
create function public.notify_live_started() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_follower uuid;
begin
  if new.status = 'live' and old.status is distinct from 'live' then
    for v_follower in select follower_id from follows where seller_id = new.seller_id loop
      perform notify_user(v_follower, 'followed_live',
        jsonb_build_object('live_id', new.id, 'seller_id', new.seller_id, 'title', new.title));
    end loop;
  end if;
  return null;
end;
$$;
create trigger lives_notify after update of status on public.lives
  for each row execute function public.notify_live_started();

-- Outbid, and auction won.
create function public.notify_auction() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if old.highest_bidder_id is not null
    and new.highest_bidder_id is distinct from old.highest_bidder_id then
    perform notify_user(old.highest_bidder_id, 'outbid', jsonb_build_object(
      'live_id', new.live_id, 'auction_id', new.id, 'item_id', new.item_id,
      'amount_millimes', new.highest_bid_millimes));
  end if;
  if new.status = 'sold' and old.status is distinct from 'sold' then
    perform notify_user(new.highest_bidder_id, 'auction_won', jsonb_build_object(
      'live_id', new.live_id, 'auction_id', new.id, 'item_id', new.item_id,
      'amount_millimes', new.highest_bid_millimes));
  end if;
  return null;
end;
$$;
create trigger auctions_notify after update on public.auctions
  for each row execute function public.notify_auction();

-- A Buy Now holds the product (first in line, or moved up from the backup
-- line). Auction wins are told by auction_won.
create function public.notify_purchase() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.status = 'reserved' and new.auction_id is null
    and (tg_op = 'INSERT' or old.status is distinct from 'reserved') then
    perform notify_user(new.buyer_id, 'purchase_confirmed', jsonb_build_object(
      'live_id', new.live_id, 'item_id', new.item_id,
      'amount_millimes', new.price_millimes));
  end if;
  return null;
end;
$$;
create trigger purchases_notify after insert or update of status on public.purchases
  for each row execute function public.notify_purchase();

-- Every order status goes to the other party: what the seller or the system
-- did to the buyer, what the buyer did to the seller.
create function public.notify_order_event() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_order public.orders;
begin
  if new.status = 'open' then return null; end if;
  select * into v_order from orders where id = new.order_id;
  if not found then return null; end if;
  perform notify_user(
    case when new.actor_id = v_order.buyer_id then v_order.seller_id else v_order.buyer_id end,
    'order_update',
    jsonb_build_object('order_id', v_order.id, 'number', v_order.number, 'status', new.status,
      'to_seller', new.actor_id = v_order.buyer_id));
  return null;
end;
$$;
create trigger order_events_notify after insert on public.order_events
  for each row execute function public.notify_order_event();

-- Requests on an order: opened and escalated go to the seller, answers to
-- the buyer.
create function public.notify_order_request() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'UPDATE' and new.status is not distinct from old.status then return null; end if;
  perform notify_user(
    case when tg_op = 'INSERT' or new.updated_by = new.buyer_id
      then new.seller_id else new.buyer_id end,
    'request_update',
    jsonb_build_object('order_id', new.order_id, 'request_id', new.id,
      'kind', new.kind, 'status', new.status,
      'to_seller', tg_op = 'INSERT' or new.updated_by = new.buyer_id));
  return null;
end;
$$;
create trigger order_requests_notify after insert or update of status on public.order_requests
  for each row execute function public.notify_order_request();

-- Seller: a product goes down to its last piece or sells out.
create function public.notify_low_stock() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.stock < old.stock and new.stock <= 1 then
    perform notify_user(new.seller_id, 'low_stock', jsonb_build_object(
      'item_id', new.id, 'title', new.title, 'stock', new.stock));
  end if;
  return null;
end;
$$;
create trigger items_notify after update of stock on public.items
  for each row execute function public.notify_low_stock();

-- The owner answered a seller application (P2-08).
create function public.notify_application() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if old.status = 'pending' and new.status <> 'pending' then
    perform notify_user(new.user_id, 'application_reviewed',
      jsonb_build_object('application_id', new.id, 'status', new.status));
  end if;
  return null;
end;
$$;
create trigger seller_applications_notify after update of status on public.seller_applications
  for each row execute function public.notify_application();

do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    alter publication supabase_realtime add table public.notifications;
  end if;
end;
$$;
