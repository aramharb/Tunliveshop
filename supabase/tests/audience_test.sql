-- P3-10: blocked words, mutes, hidden comments, blocks, verified-only
-- buying, polls and the seller's viewer list.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000fa01'), ('00000000-0000-0000-0000-00000000fa02'),
  ('00000000-0000-0000-0000-00000000fa03');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000fa01', 'Seller', true),
  ('00000000-0000-0000-0000-00000000fa02', 'Buyer', false),
  ('00000000-0000-0000-0000-00000000fa03', 'Other', false);
insert into public.shops (seller_id, name) values ('00000000-0000-0000-0000-00000000fa01', 'Fripe');
insert into public.items (id, seller_id, title, category, price_millimes, stock, status)
values ('00000000-0000-0000-0000-00000000faa1', '00000000-0000-0000-0000-00000000fa01',
  'Sac', 'hwayej', 25500, 10, 'active');
insert into public.lives (id, seller_id, title, category, status) values
  ('00000000-0000-0000-0000-00000000fab1', '00000000-0000-0000-0000-00000000fa01', 'Old', 'women', 'ended'),
  ('00000000-0000-0000-0000-00000000fab2', '00000000-0000-0000-0000-00000000fa01', 'Now', 'women', 'live'),
  ('00000000-0000-0000-0000-00000000fab3', '00000000-0000-0000-0000-00000000fa01', 'Other', 'women', 'live');

-- The buyer received an order earlier, so they are a verified buyer.
insert into public.purchases (id, live_id, item_id, buyer_id, seller_id, price_millimes, position, status)
values ('00000000-0000-0000-0000-00000000fac1', '00000000-0000-0000-0000-00000000fab1',
  '00000000-0000-0000-0000-00000000faa1', '00000000-0000-0000-0000-00000000fa02',
  '00000000-0000-0000-0000-00000000fa01', 25500, 1, 'reserved');
update public.orders set status = 'delivered', cash_status = 'collected', delivered_at = now(),
  cash_collected_millimes = 25500, cash_collected_by = 'courier'
where live_id = '00000000-0000-0000-0000-00000000fab1';

create function pg_temp.expect_rule(p_sql text, p_code text) returns void language plpgsql as $$
begin
  execute p_sql;
  raise exception 'expected %', p_code;
exception when sqlstate 'P0001' then
  if sqlerrm <> p_code then raise exception 'expected %, got %', p_code, sqlerrm; end if;
end;
$$;

create function pg_temp.comment(p_author uuid, p_body text) returns uuid language sql as $$
  insert into public.live_messages (live_id, author_id, body)
  values ('00000000-0000-0000-0000-00000000fab2', p_author, p_body) returning id
$$;

create function pg_temp.buy(p_buyer uuid) returns void language sql as $$
  insert into public.purchases (id, live_id, item_id, buyer_id, seller_id, price_millimes, position, status)
  select gen_random_uuid(), '00000000-0000-0000-0000-00000000fab2',
    '00000000-0000-0000-0000-00000000faa1', p_buyer,
    '00000000-0000-0000-0000-00000000fa01', 25500,
    coalesce(max(position), 0) + 1, 'reserved'
  from public.purchases where live_id = '00000000-0000-0000-0000-00000000fab2'
$$;

do $$
declare
  s uuid := '00000000-0000-0000-0000-00000000fa01';
  b uuid := '00000000-0000-0000-0000-00000000fa02';
  x uuid := '00000000-0000-0000-0000-00000000fa03';
  l uuid := '00000000-0000-0000-0000-00000000fab2';
  until timestamptz;
  m uuid;
  poll public.live_polls;
  i integer;
begin
  -- Blocked words: whole words only, any case.
  perform pg_temp.expect_rule(format('select public.add_blocked_word(%L, %L)', b, 'khayeb'), 'notOwner');
  perform pg_temp.expect_rule(format('select public.add_blocked_word(%L, %L)', s, 'two words'), 'invalidBlockedWord');
  perform pg_temp.expect_rule(format('select public.add_blocked_word(%L, %L)', s, 'k'), 'invalidBlockedWord');
  if public.add_blocked_word(s, ' KHAYEB ') <> 'khayeb' then raise exception 'word stored lower'; end if;
  perform public.add_blocked_word(s, 'khayeb');
  perform pg_temp.expect_rule(format('select pg_temp.comment(%L, %L)', b, 'enti KHAYEB!'), 'blockedWord');
  perform pg_temp.comment(b, 'khayeba hedhi?');
  -- The seller's own messages are never checked.
  perform pg_temp.comment(s, 'khayeb ken mouch mrigel');
  perform public.remove_blocked_word(s, 'Khayeb');
  perform pg_temp.comment(b, 'enti khayeb');
  for i in 1..100 loop perform public.add_blocked_word(s, 'w' || i); end loop;
  perform pg_temp.expect_rule(format('select public.add_blocked_word(%L, %L)', s, 'w101'), 'limitReached');
  delete from public.chat_blocked_words where seller_id = s;

  -- Mutes: 5, 15 or 60 minutes, never the seller; 0 lifts it.
  perform pg_temp.expect_rule(format('select public.mute_viewer(%L, %L, %L, 5)', b, l, x), 'notOwner');
  perform pg_temp.expect_rule(format('select public.mute_viewer(%L, %L, %L, 7)', s, l, x), 'invalidMute');
  perform pg_temp.expect_rule(format('select public.mute_viewer(%L, %L, %L, 5)', s, l, s), 'invalidMute');
  until := public.mute_viewer(s, l, x, 15);
  if until <> now() + interval '15 minutes' then raise exception 'mute until'; end if;
  perform pg_temp.expect_rule(format('select pg_temp.comment(%L, %L)', x, 'salam'), 'muted');
  -- The mute is for this live only.
  insert into public.live_messages (live_id, author_id, body)
  values ('00000000-0000-0000-0000-00000000fab3', x, 'salam');
  update public.live_mutes set muted_until = now() - interval '1 second' where user_id = x;
  perform pg_temp.comment(x, 'rja3t');
  perform public.mute_viewer(s, l, x, 60);
  if public.mute_viewer(s, l, x, 0) is not null then raise exception 'unmute'; end if;
  perform pg_temp.comment(x, 'merci');

  -- Hiding: only comments, only by the live's seller; a hidden pin is unpinned.
  m := pg_temp.comment(b, 'raqmi 22 333 444');
  update public.lives set pinned_message_id = m where id = l;
  perform pg_temp.expect_rule(format('select public.hide_message(%L, %L, true)', x, m), 'notOwner');
  perform public.hide_message(s, m, true);
  if (select pinned_message_id from public.lives where id = l) is not null then
    raise exception 'hidden pin stays';
  end if;
  perform pg_temp.expect_rule(format('select public.hide_message(%L, %L, true)', s,
    (select id from public.live_messages where author_id = s limit 1)), 'notPinnableMessage');

  -- Blocks keep a user out of the chat and the sales, both ways.
  insert into public.blocks (blocker_id, blocked_id) values (s, x);
  perform pg_temp.expect_rule(format('select pg_temp.comment(%L, %L)', x, 'ahla'), 'blocked');
  perform pg_temp.expect_rule(format('select pg_temp.buy(%L)', x), 'blocked');
  delete from public.blocks;
  insert into public.blocks (blocker_id, blocked_id) values (x, s);
  perform pg_temp.expect_rule(format('select pg_temp.buy(%L)', x), 'blocked');
  delete from public.blocks;

  -- Verified buyers only.
  perform pg_temp.expect_rule(format('select public.set_verified_only(%L, %L, true)', x, l), 'notOwner');
  perform public.set_verified_only(s, l, true);
  perform pg_temp.expect_rule(format('select pg_temp.buy(%L)', x), 'verifiedBuyersOnly');
  perform pg_temp.buy(b);
  if not public.is_verified_buyer(b) or public.is_verified_buyer(x) then
    raise exception 'verified rule';
  end if;
  perform public.set_verified_only(s, l, false);
  perform pg_temp.buy(x);

  -- Polls.
  perform pg_temp.expect_rule(format(
    'select public.start_poll(gen_random_uuid(), %L, %L, %L, %L)', s, l, 'Chnowa?', '{"wa7ed"}'),
    'invalidPoll');
  perform pg_temp.expect_rule(format(
    'select public.start_poll(gen_random_uuid(), %L, %L, %L, %L)', s, l, ' ', '{"a","b"}'),
    'invalidPoll');
  perform pg_temp.expect_rule(format(
    'select public.start_poll(gen_random_uuid(), %L, %L, %L, %L)', x, l, 'Chnowa?', '{"a","b"}'),
    'notOwner');
  poll := public.start_poll('00000000-0000-0000-0000-00000000fad1', s, l, ' Ama loun? ',
    array[' A7mer', 'Azrak ', 'K7el']);
  if poll.question <> 'Ama loun?' or poll.options <> array['A7mer', 'Azrak', 'K7el']
     or poll.counts <> array[0, 0, 0] then
    raise exception 'poll stored: %', row_to_json(poll);
  end if;
  -- Same id again returns the same poll.
  perform public.start_poll('00000000-0000-0000-0000-00000000fad1', s, l, 'x', array['a', 'b']);
  perform pg_temp.expect_rule(format(
    'select public.start_poll(gen_random_uuid(), %L, %L, %L, %L)', s, l, 'Okhra', '{"a","b"}'),
    'pollOpen');
  perform public.vote_poll(b, poll.id, 0);
  perform public.vote_poll(x, poll.id, 1);
  perform public.vote_poll(b, poll.id, 0);
  poll := public.vote_poll(b, poll.id, 1);
  if poll.counts <> array[0, 2, 0] then raise exception 'moved vote: %', poll.counts; end if;
  perform pg_temp.expect_rule(format('select public.vote_poll(%L, %L, 3)', b, poll.id), 'invalidPoll');
  perform pg_temp.expect_rule(format('select public.close_poll(%L, %L)', b, poll.id), 'notOwner');
  poll := public.close_poll(s, poll.id);
  if poll.closed_at is null then raise exception 'closed'; end if;
  perform pg_temp.expect_rule(format('select public.vote_poll(%L, %L, 0)', b, poll.id), 'pollClosed');
  -- Ending the live closes its open poll.
  poll := public.start_poll(gen_random_uuid(), s, '00000000-0000-0000-0000-00000000fab3', 'Bye?',
    array['ey', 'le']);
  update public.lives set status = 'ended' where id = '00000000-0000-0000-0000-00000000fab3';
  if (select closed_at from public.live_polls where id = poll.id) is null then
    raise exception 'poll open after the live';
  end if;
  perform pg_temp.expect_rule(format(
    'select public.start_poll(gen_random_uuid(), %L, %L, %L, %L)', s,
    '00000000-0000-0000-0000-00000000fab3', 'Late', '{"a","b"}'), 'liveNotOn');

  perform public.mute_viewer(s, l, x, 5);
end $$;

-- What each one reads.
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000fa03', true);
do $$
begin
  if exists (select 1 from public.live_chat_lines where body = 'raqmi 22 333 444') then
    raise exception 'hidden comment shown to others';
  end if;
  if (select count(*) from public.live_mutes) <> 1 then raise exception 'own mute'; end if;
  if exists (select 1 from public.chat_blocked_words) then raise exception 'words readable'; end if;
  insert into public.live_viewers (live_id, user_id, joined_at)
  values ('00000000-0000-0000-0000-00000000fab2', '00000000-0000-0000-0000-00000000fa03', now() - interval '1 day');
  if (select joined_at from public.live_viewers) <> now() then raise exception 'server time'; end if;
  begin
    insert into public.live_viewers (live_id, user_id)
    values ('00000000-0000-0000-0000-00000000fab2', '00000000-0000-0000-0000-00000000fa02');
    raise exception 'wrote another viewer';
  exception when insufficient_privilege then null;
  end;
  perform pg_temp.expect_rule(
    'select * from public.live_viewer_list(''00000000-0000-0000-0000-00000000fab2'')', 'notOwner');
  if exists (select 1 from public.live_poll_votes where user_id <> '00000000-0000-0000-0000-00000000fa03') then
    raise exception 'other votes readable';
  end if;
  if (select count(*) from public.live_polls) <> 2 then raise exception 'polls readable'; end if;
end $$;

select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000fa02', true);
do $$
begin
  if not exists (select 1 from public.live_chat_lines where body = 'raqmi 22 333 444' and hidden) then
    raise exception 'author sees own hidden comment';
  end if;
  insert into public.live_viewers (live_id, user_id)
  values ('00000000-0000-0000-0000-00000000fab2', '00000000-0000-0000-0000-00000000fa02');
  if (select count(*) from public.live_viewers) <> 1 then raise exception 'own viewer row'; end if;
end $$;

select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000fa01', true);
do $$
declare
  r record;
begin
  if not exists (select 1 from public.live_chat_lines where body = 'raqmi 22 333 444') then
    raise exception 'seller sees hidden comment';
  end if;
  if (select count(*) from public.live_viewer_list('00000000-0000-0000-0000-00000000fab2')) <> 2 then
    raise exception 'viewer list';
  end if;
  select * into r from public.live_viewer_list('00000000-0000-0000-0000-00000000fab2')
  where user_id = '00000000-0000-0000-0000-00000000fa03';
  if r.verified or r.muted_until is null or r.display_name <> 'Other' then
    raise exception 'viewer row: %', row_to_json(r);
  end if;
  select * into r from public.live_viewer_list('00000000-0000-0000-0000-00000000fab2')
  where user_id = '00000000-0000-0000-0000-00000000fa02';
  if not r.verified or r.muted_until is not null then raise exception 'buyer row'; end if;
end $$;
reset role;

-- A viewer not seen for a minute has left. The stamp trigger keeps server time on update, so move it around the trigger.
alter table public.live_viewers disable trigger live_viewers_stamp;
update public.live_viewers set last_seen_at = now() - interval '61 seconds'
where user_id = '00000000-0000-0000-0000-00000000fa03';
alter table public.live_viewers enable trigger live_viewers_stamp;
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000fa01', true);
do $$
begin
  if (select count(*) from public.live_viewer_list('00000000-0000-0000-0000-00000000fab2')) <> 1 then
    raise exception 'left viewer still listed';
  end if;
end $$;
reset role;
rollback;
\echo audience ok
