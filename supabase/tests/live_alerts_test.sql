-- Scheduled lives: announced to followers, reminded one hour before to
-- followers and savers, and both hear when it starts (owner, 17 Dec 2026).
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000c101'), ('00000000-0000-0000-0000-00000000c102'),
  ('00000000-0000-0000-0000-00000000c103'), ('00000000-0000-0000-0000-00000000c104');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000c101', 'Seller', true),
  ('00000000-0000-0000-0000-00000000c102', 'Follower', false),
  ('00000000-0000-0000-0000-00000000c103', 'Saver', false),
  ('00000000-0000-0000-0000-00000000c104', 'Muted', false);
insert into public.shops (seller_id, name) values ('00000000-0000-0000-0000-00000000c101', 'Fripe');
insert into public.follows (follower_id, seller_id) values
  ('00000000-0000-0000-0000-00000000c102', '00000000-0000-0000-0000-00000000c101'),
  ('00000000-0000-0000-0000-00000000c104', '00000000-0000-0000-0000-00000000c101');
insert into public.notification_prefs (user_id, lives) values
  ('00000000-0000-0000-0000-00000000c104', false);

create function pg_temp.n(p_user text, p_kind text) returns bigint language sql as $$
  select count(*) from public.notifications where user_id = p_user::uuid and kind::text = p_kind
$$;

do $$
declare
  s text := '00000000-0000-0000-0000-00000000c101';
  f text := '00000000-0000-0000-0000-00000000c102';
  v text := '00000000-0000-0000-0000-00000000c103';
  m text := '00000000-0000-0000-0000-00000000c104';
  later uuid := gen_random_uuid();
  soon uuid := gen_random_uuid();
begin
  -- 1. Planned for tomorrow: the follower hears, the muted one and the
  -- seller don't.
  insert into public.lives (id, seller_id, title, category, status, scheduled_at)
    values (later, s::uuid, 'Fripe sbe7', 'hwayej', 'scheduled', now() + interval '1 day');
  if pg_temp.n(f, 'live_scheduled') <> 1 or pg_temp.n(m, 'live_scheduled') <> 0
    or pg_temp.n(s, 'live_scheduled') <> 0 then
    raise exception 'announce';
  end if;
  insert into public.bookmarks (user_id, live_id) values (v::uuid, later);

  -- 2. Not due yet; then moved to 50 minutes from now: one reminder, to the
  -- follower and the saver, sent once.
  if public.live_reminders() <> 0 then raise exception 'too early'; end if;
  update public.lives set scheduled_at = now() + interval '50 minutes' where id = later;
  -- Moving it within the hour counts as already reminded (announced soon);
  -- reset the mark like a time set a day ahead then reached.
  update public.lives set reminder_sent_at = null where id = later;
  if public.live_reminders() <> 1 then raise exception 'due'; end if;
  if public.live_reminders() <> 0 then raise exception 'twice'; end if;
  if pg_temp.n(f, 'live_reminder') <> 1 or pg_temp.n(v, 'live_reminder') <> 1
    or pg_temp.n(m, 'live_reminder') <> 0 then
    raise exception 'reminder audience';
  end if;

  -- A live planned 30 minutes ahead: announced, no separate reminder.
  insert into public.lives (id, seller_id, title, category, status, scheduled_at)
    values (soon, s::uuid, 'Flash', 'hwayej', 'scheduled', now() + interval '30 minutes');
  if pg_temp.n(f, 'live_scheduled') <> 2 then raise exception 'announce soon'; end if;
  if public.live_reminders() <> 0 then raise exception 'soon reminded'; end if;

  -- A new time a day ahead gets its reminder back.
  update public.lives set scheduled_at = now() + interval '2 days' where id = soon;
  if (select reminder_sent_at from public.lives where id = soon) is not null then
    raise exception 'reset';
  end if;

  -- 3. It starts: follower and saver both hear.
  update public.lives set status = 'live' where id = later;
  if pg_temp.n(f, 'followed_live') <> 1 or pg_temp.n(v, 'followed_live') <> 1
    or pg_temp.n(s, 'followed_live') <> 0 then
    raise exception 'started';
  end if;
end $$;
rollback;
