-- P3-10: audience tools (scope 2.12).
-- Who is watching, hidden comments, blocked words, muted viewers, blocked
-- users kept out of the chat and the sales, buying for verified buyers only,
-- and polls. Seller actions go through the `audience` Edge Function.

-- Who is watching ------------------------------------------------------------

-- The app writes its own row when it opens a live and again every 30
-- seconds; a viewer counts as watching for 60 seconds after the last one.
create table public.live_viewers (
  live_id uuid not null references public.lives (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  joined_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now(),
  primary key (live_id, user_id)
);

create index live_viewers_recent on public.live_viewers (live_id, last_seen_at desc);

alter table public.live_viewers enable row level security;

create policy "own viewer row insert" on public.live_viewers
  for insert to authenticated with check (user_id = auth.uid());
create policy "own viewer row update" on public.live_viewers
  for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own viewer row read" on public.live_viewers
  for select to authenticated using (user_id = auth.uid());

-- The server keeps the times, so a phone can't fake them.
create function public.stamp_live_viewer()
returns trigger
language plpgsql
as $$
begin
  if tg_op = 'INSERT' then
    new.joined_at := now();
  else
    new.joined_at := old.joined_at;
  end if;
  new.last_seen_at := now();
  return new;
end;
$$;

create trigger live_viewers_stamp
  before insert or update on public.live_viewers
  for each row execute function public.stamp_live_viewer();

-- A verified buyer has received at least one order (delivered or
-- completed). This is the default the owner can change.
create function public.is_verified_buyer(p_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from orders
                 where buyer_id = p_user_id and status in ('delivered', 'completed'))
$$;

revoke execute on function public.is_verified_buyer(uuid) from public, anon, authenticated;

-- Muted viewers -------------------------------------------------------------

create table public.live_mutes (
  live_id uuid not null references public.lives (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  muted_until timestamptz not null,
  primary key (live_id, user_id)
);

alter table public.live_mutes enable row level security;

-- The muted viewer sees their own mute; the seller sees the live's mutes.
create policy "mutes read" on public.live_mutes
  for select to authenticated
  using (user_id = auth.uid()
         or exists (select 1 from public.lives l where l.id = live_id and l.seller_id = auth.uid()));

-- The seller's viewer list: who was seen in the last 60 seconds, whether
-- they are verified buyers and until when they are muted.
create function public.live_viewer_list(p_live_id uuid)
returns table (user_id uuid, display_name text, joined_at timestamptz, last_seen_at timestamptz,
               verified boolean, muted_until timestamptz)
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  if not exists (select 1 from lives where id = p_live_id and seller_id = auth.uid()) then
    perform rule_error('notOwner');
  end if;
  return query
    select v.user_id, p.display_name, v.joined_at, v.last_seen_at,
           is_verified_buyer(v.user_id),
           (select m.muted_until from live_mutes m
            where m.live_id = v.live_id and m.user_id = v.user_id and m.muted_until > now())
    from live_viewers v
    join profiles p on p.id = v.user_id
    where v.live_id = p_live_id and v.last_seen_at > now() - interval '60 seconds'
    order by v.joined_at;
end;
$$;

revoke execute on function public.live_viewer_list(uuid) from public, anon;
grant execute on function public.live_viewer_list(uuid) to authenticated;

-- Blocked words -------------------------------------------------------------

-- Lower case, one word of 2 to 30 letters or digits, 100 per seller.
create table public.chat_blocked_words (
  seller_id uuid not null references public.profiles (id) on delete cascade,
  word text not null check (word ~ '^[^[:space:]]{2,30}$' and word = lower(word)),
  created_at timestamptz not null default now(),
  primary key (seller_id, word)
);

alter table public.chat_blocked_words enable row level security;

create policy "own blocked words read" on public.chat_blocked_words
  for select to authenticated using (seller_id = auth.uid());

-- True when one of the comment's words is blocked by the seller. Words are
-- split on anything that is not a letter or a digit, so "flouss" does not
-- block "floussek".
create function public.has_blocked_word(p_seller_id uuid, p_body text)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from chat_blocked_words w
    where w.seller_id = p_seller_id
      and w.word = any (regexp_split_to_array(lower(p_body), '[^[:alnum:]]+'))
  )
$$;

revoke execute on function public.has_blocked_word(uuid, text) from public, anon, authenticated;

-- Hidden comments -----------------------------------------------------------

alter table public.live_messages add column hidden boolean not null default false;

-- A hidden comment shows only to its author and the seller.
drop policy "chat readable" on public.live_messages;
create policy "chat readable" on public.live_messages
  for select to authenticated
  using (not hidden
         or author_id = auth.uid()
         or exists (select 1 from public.lives l where l.id = live_id and l.seller_id = auth.uid()));

create or replace view public.live_chat_lines
with (security_invoker = true) as
select m.id, m.live_id, m.author_id, p.display_name as author_name, m.kind, m.body,
       m.item_id, i.code as item_code, m.amount_millimes, m.created_at, m.hidden
from public.live_messages m
join public.profiles p on p.id = m.author_id
left join public.items i on i.id = m.item_id;

-- Comments now also check blocks, mutes and blocked words. Sale events
-- (one trigger level deeper) still pass as written.
create or replace function public.check_chat_message()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_live public.lives;
begin
  if pg_trigger_depth() > 1 then
    return new;
  end if;
  select * into v_live from public.lives where id = new.live_id;
  if not found then perform public.rule_error('notFound'); end if;
  if v_live.status::text <> 'live' then perform public.rule_error('liveNotOn'); end if;
  new.body := btrim(new.body);
  if char_length(new.body) not between 1 and 200 then
    perform public.rule_error('invalidComment');
  end if;
  if new.author_id <> v_live.seller_id then
    if public.is_blocked_between(new.author_id, v_live.seller_id) then
      perform public.rule_error('blocked');
    end if;
    if exists (select 1 from public.live_mutes
               where live_id = new.live_id and user_id = new.author_id and muted_until > now()) then
      perform public.rule_error('muted');
    end if;
    if public.has_blocked_word(v_live.seller_id, new.body) then
      perform public.rule_error('blockedWord');
    end if;
  end if;
  new.kind := case when new.author_id = v_live.seller_id then 'seller' else 'comment' end;
  new.item_id := null;
  new.amount_millimes := null;
  new.hidden := false;
  new.created_at := now();
  return new;
end;
$$;

-- Blocked users and verified-only lives -------------------------------------

alter table public.lives add column verified_buyers_only boolean not null default false;

-- Checked on every purchase and bid, whichever function writes it.
create function public.check_buyer_allowed(p_live_id uuid, p_buyer_id uuid)
returns void
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_live lives;
begin
  select * into v_live from lives where id = p_live_id;
  if not found then return; end if;
  if is_blocked_between(p_buyer_id, v_live.seller_id) then
    perform rule_error('blocked');
  end if;
  if v_live.verified_buyers_only and not is_verified_buyer(p_buyer_id) then
    perform rule_error('verifiedBuyersOnly');
  end if;
end;
$$;

revoke execute on function public.check_buyer_allowed(uuid, uuid) from public, anon, authenticated;

create function public.purchases_buyer_allowed()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  perform public.check_buyer_allowed(new.live_id, new.buyer_id);
  return new;
end;
$$;

create trigger purchases_buyer_allowed
  before insert on public.purchases
  for each row execute function public.purchases_buyer_allowed();

create function public.bids_buyer_allowed()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_live_id uuid;
begin
  select live_id into v_live_id from public.auctions where id = new.auction_id;
  perform public.check_buyer_allowed(v_live_id, new.bidder_id);
  return new;
end;
$$;

create trigger bids_buyer_allowed
  before insert on public.bids
  for each row execute function public.bids_buyer_allowed();

-- Polls ---------------------------------------------------------------------

create table public.live_polls (
  id uuid primary key,
  live_id uuid not null references public.lives (id) on delete cascade,
  question text not null check (char_length(question) between 1 and 120),
  options text[] not null check (cardinality(options) between 2 and 4),
  counts integer[] not null,
  created_at timestamptz not null default now(),
  closed_at timestamptz
);

-- One open poll per live.
create unique index live_polls_one_open on public.live_polls (live_id) where closed_at is null;

create table public.live_poll_votes (
  poll_id uuid not null references public.live_polls (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  option smallint not null check (option between 0 and 3),
  voted_at timestamptz not null default now(),
  primary key (poll_id, user_id)
);

alter table public.live_polls enable row level security;
alter table public.live_poll_votes enable row level security;

create policy "polls readable" on public.live_polls
  for select to authenticated using (true);
create policy "own votes read" on public.live_poll_votes
  for select to authenticated using (user_id = auth.uid());

-- Seller actions ------------------------------------------------------------

create function public.owned_live(p_user_id uuid, p_live_id uuid)
returns public.lives
language plpgsql
security definer
set search_path = public
as $$
declare
  v_live lives;
begin
  select * into v_live from lives where id = p_live_id for update;
  if not found then perform rule_error('notFound'); end if;
  if v_live.seller_id <> p_user_id then perform rule_error('notOwner'); end if;
  return v_live;
end;
$$;

-- Hides or shows a comment again. A hidden pinned comment is unpinned.
create function public.hide_message(p_user_id uuid, p_message_id uuid, p_hidden boolean)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_message live_messages;
begin
  select * into v_message from live_messages where id = p_message_id;
  if not found then perform rule_error('notFound'); end if;
  perform owned_live(p_user_id, v_message.live_id);
  if v_message.kind <> 'comment' then perform rule_error('notPinnableMessage'); end if;
  update live_messages set hidden = p_hidden where id = p_message_id;
  if p_hidden then
    update lives set pinned_message_id = null
    where id = v_message.live_id and pinned_message_id = p_message_id;
  end if;
end;
$$;

-- Mutes a viewer in this live for 5, 15 or 60 minutes; 0 lifts the mute.
create function public.mute_viewer(p_user_id uuid, p_live_id uuid, p_target uuid, p_minutes integer)
returns timestamptz
language plpgsql
security definer
set search_path = public
as $$
declare
  v_live lives;
  v_until timestamptz;
begin
  v_live := owned_live(p_user_id, p_live_id);
  if p_target = v_live.seller_id or p_minutes not in (0, 5, 15, 60) then
    perform rule_error('invalidMute');
  end if;
  if p_minutes = 0 then
    delete from live_mutes where live_id = p_live_id and user_id = p_target;
    return null;
  end if;
  v_until := now() + make_interval(mins => p_minutes);
  insert into live_mutes (live_id, user_id, muted_until) values (p_live_id, p_target, v_until)
  on conflict (live_id, user_id) do update set muted_until = excluded.muted_until;
  return v_until;
end;
$$;

create function public.add_blocked_word(p_user_id uuid, p_word text)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  v_word text := lower(btrim(p_word));
begin
  if not exists (select 1 from profiles where id = p_user_id and is_seller) then
    perform rule_error('notOwner');
  end if;
  if v_word !~ '^[^[:space:]]{2,30}$' then perform rule_error('invalidBlockedWord'); end if;
  if exists (select 1 from chat_blocked_words where seller_id = p_user_id and word = v_word) then
    return v_word;
  end if;
  if (select count(*) from chat_blocked_words where seller_id = p_user_id) >= 100 then
    perform rule_error('limitReached');
  end if;
  insert into chat_blocked_words (seller_id, word) values (p_user_id, v_word);
  return v_word;
end;
$$;

create function public.remove_blocked_word(p_user_id uuid, p_word text)
returns void
language sql
security definer
set search_path = public
as $$
  delete from chat_blocked_words where seller_id = p_user_id and word = lower(btrim(p_word))
$$;

create function public.set_verified_only(p_user_id uuid, p_live_id uuid, p_on boolean)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  perform owned_live(p_user_id, p_live_id);
  update lives set verified_buyers_only = p_on where id = p_live_id;
end;
$$;

-- Starts a poll while the live is on: a question of 1 to 120 characters and
-- 2 to 4 answers of 1 to 40 characters.
create function public.start_poll(p_id uuid, p_user_id uuid, p_live_id uuid, p_question text, p_options text[])
returns public.live_polls
language plpgsql
security definer
set search_path = public
as $$
declare
  v_live lives;
  v_options text[];
  v_poll live_polls;
begin
  select * into v_poll from live_polls where id = p_id;
  if found then return v_poll; end if;
  v_live := owned_live(p_user_id, p_live_id);
  if v_live.status::text <> 'live' then perform rule_error('liveNotOn'); end if;
  select coalesce(array_agg(btrim(o) order by n), '{}') into v_options
  from unnest(p_options) with ordinality as t(o, n);
  if char_length(btrim(coalesce(p_question, ''))) not between 1 and 120
     or cardinality(v_options) not between 2 and 4
     or exists (select 1 from unnest(v_options) o where char_length(o) not between 1 and 40) then
    perform rule_error('invalidPoll');
  end if;
  if exists (select 1 from live_polls where live_id = p_live_id and closed_at is null) then
    perform rule_error('pollOpen');
  end if;
  insert into live_polls (id, live_id, question, options, counts)
  values (p_id, p_live_id, btrim(p_question), v_options, array_fill(0, array[cardinality(v_options)]))
  returning * into v_poll;
  return v_poll;
end;
$$;

-- One vote per viewer; voting again moves the vote.
create function public.vote_poll(p_user_id uuid, p_poll_id uuid, p_option integer)
returns public.live_polls
language plpgsql
security definer
set search_path = public
as $$
declare
  v_poll live_polls;
  v_before smallint;
begin
  select * into v_poll from live_polls where id = p_poll_id for update;
  if not found then perform rule_error('notFound'); end if;
  if v_poll.closed_at is not null
     or not exists (select 1 from lives where id = v_poll.live_id and status::text = 'live') then
    perform rule_error('pollClosed');
  end if;
  if p_option < 0 or p_option >= cardinality(v_poll.options) then
    perform rule_error('invalidPoll');
  end if;
  select option into v_before from live_poll_votes where poll_id = p_poll_id and user_id = p_user_id;
  if v_before = p_option then return v_poll; end if;
  if v_before is not null then
    v_poll.counts[v_before + 1] := v_poll.counts[v_before + 1] - 1;
  end if;
  v_poll.counts[p_option + 1] := v_poll.counts[p_option + 1] + 1;
  insert into live_poll_votes (poll_id, user_id, option) values (p_poll_id, p_user_id, p_option)
  on conflict (poll_id, user_id) do update set option = excluded.option, voted_at = now();
  update live_polls set counts = v_poll.counts where id = p_poll_id;
  return v_poll;
end;
$$;

create function public.close_poll(p_user_id uuid, p_poll_id uuid)
returns public.live_polls
language plpgsql
security definer
set search_path = public
as $$
declare
  v_poll live_polls;
begin
  select * into v_poll from live_polls where id = p_poll_id;
  if not found then perform rule_error('notFound'); end if;
  perform owned_live(p_user_id, v_poll.live_id);
  update live_polls set closed_at = coalesce(closed_at, now()) where id = p_poll_id
  returning * into v_poll;
  return v_poll;
end;
$$;

-- Ending a live closes its poll.
create function public.close_polls_on_end()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.status::text <> 'live' and old.status::text = 'live' then
    update live_polls set closed_at = now() where live_id = new.id and closed_at is null;
  end if;
  return new;
end;
$$;

create trigger lives_close_polls
  after update of status on public.lives
  for each row execute function public.close_polls_on_end();

revoke execute on function public.owned_live(uuid, uuid) from public, anon, authenticated;
revoke execute on function public.hide_message(uuid, uuid, boolean) from public, anon, authenticated;
revoke execute on function public.mute_viewer(uuid, uuid, uuid, integer) from public, anon, authenticated;
revoke execute on function public.add_blocked_word(uuid, text) from public, anon, authenticated;
revoke execute on function public.remove_blocked_word(uuid, text) from public, anon, authenticated;
revoke execute on function public.set_verified_only(uuid, uuid, boolean) from public, anon, authenticated;
revoke execute on function public.start_poll(uuid, uuid, uuid, text, text[]) from public, anon, authenticated;
revoke execute on function public.vote_poll(uuid, uuid, integer) from public, anon, authenticated;
revoke execute on function public.close_poll(uuid, uuid) from public, anon, authenticated;
revoke execute on function public.close_polls_on_end() from public, anon, authenticated;
revoke execute on function public.check_chat_message() from public, anon, authenticated;
revoke execute on function public.purchases_buyer_allowed() from public, anon, authenticated;
revoke execute on function public.bids_buyer_allowed() from public, anon, authenticated;
grant execute on function public.hide_message(uuid, uuid, boolean) to service_role;
grant execute on function public.mute_viewer(uuid, uuid, uuid, integer) to service_role;
grant execute on function public.add_blocked_word(uuid, text) to service_role;
grant execute on function public.remove_blocked_word(uuid, text) to service_role;
grant execute on function public.set_verified_only(uuid, uuid, boolean) to service_role;
grant execute on function public.start_poll(uuid, uuid, uuid, text, text[]) to service_role;
grant execute on function public.vote_poll(uuid, uuid, integer) to service_role;
grant execute on function public.close_poll(uuid, uuid) to service_role;
