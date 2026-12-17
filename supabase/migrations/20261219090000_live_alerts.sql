-- Scheduled lives and their three alerts (owner, 17 Dec 2026):
--   1. a seller plans a live      -> their followers get "live_scheduled";
--   2. one hour before it starts  -> followers and people who saved it get
--      "live_reminder" (live_reminders(), run every few minutes by pg_cron,
--      see supabase/README.md);
--   3. it goes live               -> followers and people who saved it get
--      "followed_live" (notify_live_started, now also for savers).
-- All three land in the app's list; the notify Edge Function turns them into
-- phone pushes once the Firebase keys exist.
alter type public.notification_kind add value if not exists 'live_scheduled';
alter type public.notification_kind add value if not exists 'live_reminder';

alter table public.lives add column reminder_sent_at timestamptz;

create or replace function public.notification_group(p_kind public.notification_kind)
returns text language sql immutable as $$
  select case p_kind::text
    when 'followed_live' then 'lives'
    when 'live_scheduled' then 'lives'
    when 'live_reminder' then 'lives'
    when 'outbid' then 'auctions'
    when 'auction_won' then 'auctions'
    when 'low_stock' then 'selling'
    when 'application_reviewed' then 'selling'
    when 'review_received' then 'selling'
    when 'offer_received' then 'selling'
    when 'message_received' then 'messages'
    else 'orders'
  end
$$;

-- Who hears about a live: the seller's followers and the people who saved
-- the live, never the seller.
create function public.live_audience(p_live_id uuid)
returns setof uuid language sql stable security definer set search_path = public as $$
  select f.follower_id from lives l join follows f on f.seller_id = l.seller_id
  where l.id = p_live_id and f.follower_id <> l.seller_id
  union
  select b.user_id from lives l join bookmarks b on b.live_id = l.id
  where l.id = p_live_id and b.user_id <> l.seller_id
$$;
revoke all on function public.live_audience(uuid) from public, anon, authenticated;

-- A live planned within the hour needs no separate reminder: the
-- announcement already says it is soon. A new time gets a new reminder.
create function public.live_reminder_mark() returns trigger
language plpgsql set search_path = public as $$
begin
  if tg_op = 'INSERT' or new.scheduled_at is distinct from old.scheduled_at then
    new.reminder_sent_at := case
      when new.scheduled_at is not null and new.scheduled_at <= now() + interval '1 hour'
        then now()
    end;
  end if;
  return new;
end;
$$;
create trigger lives_reminder_mark before insert or update of scheduled_at on public.lives
  for each row execute function public.live_reminder_mark();

-- 1. A live is planned (by the seller, or the next week of a weekly live).
create function public.notify_live_scheduled() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_person uuid;
begin
  if new.status = 'scheduled' and new.scheduled_at > now() then
    for v_person in select * from live_audience(new.id) loop
      perform notify_user(v_person, 'live_scheduled', jsonb_build_object(
        'live_id', new.id, 'seller_id', new.seller_id, 'title', new.title,
        'scheduled_at', new.scheduled_at));
    end loop;
  end if;
  return null;
end;
$$;
create trigger lives_notify_scheduled after insert on public.lives
  for each row execute function public.notify_live_scheduled();

-- 2. One hour before. Returns how many lives got their reminder.
create function public.live_reminders() returns integer
language plpgsql security definer set search_path = public as $$
declare
  v_live record;
  v_person uuid;
  v_count integer := 0;
begin
  for v_live in
    select id, seller_id, title, scheduled_at from lives
    where status = 'scheduled' and reminder_sent_at is null
      and scheduled_at > now() and scheduled_at <= now() + interval '1 hour'
    for update skip locked
  loop
    update lives set reminder_sent_at = now() where id = v_live.id;
    for v_person in select * from live_audience(v_live.id) loop
      perform notify_user(v_person, 'live_reminder', jsonb_build_object(
        'live_id', v_live.id, 'seller_id', v_live.seller_id, 'title', v_live.title,
        'scheduled_at', v_live.scheduled_at));
    end loop;
    v_count := v_count + 1;
  end loop;
  return v_count;
end;
$$;
revoke all on function public.live_reminders() from public, anon, authenticated;

-- 3. It goes live: followers, and now also the people who saved it.
create or replace function public.notify_live_started() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_person uuid;
begin
  if new.status = 'live' and old.status is distinct from 'live' then
    for v_person in select * from live_audience(new.id) loop
      perform notify_user(v_person, 'followed_live',
        jsonb_build_object('live_id', new.id, 'seller_id', new.seller_id, 'title', new.title));
    end loop;
  end if;
  return null;
end;
$$;
