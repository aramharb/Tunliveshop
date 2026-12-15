-- P3-04: buyer writes to a shop, the shop answers, blocks stop both ways,
-- only the two people read the conversation.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000e401'), ('00000000-0000-0000-0000-00000000e402'),
  ('00000000-0000-0000-0000-00000000e403');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000e401', 'Shop', true),
  ('00000000-0000-0000-0000-00000000e402', 'Buyer', false),
  ('00000000-0000-0000-0000-00000000e403', 'Stranger', false);
insert into public.shops (seller_id, name) values ('00000000-0000-0000-0000-00000000e401', 'Fripe');
insert into public.items (id, seller_id, title, category, price_millimes, stock, status) values
  ('00000000-0000-0000-0000-00000000e4a1', '00000000-0000-0000-0000-00000000e401', 'Sac', 'hwayej', 10000, 3, 'active');

create function pg_temp.expect_rule(p_sql text, p_code text) returns void language plpgsql as $$
begin
  execute p_sql;
  raise exception 'expected %', p_code;
exception when sqlstate 'P0001' then
  if sqlerrm <> p_code then raise exception 'expected %, got %', p_code, sqlerrm; end if;
end;
$$;

do $$
declare
  s uuid := '00000000-0000-0000-0000-00000000e401';
  b uuid := '00000000-0000-0000-0000-00000000e402';
  x uuid := '00000000-0000-0000-0000-00000000e403';
  item uuid := '00000000-0000-0000-0000-00000000e4a1';
  m public.messages;
  c public.conversations;
begin
  -- The shop cannot write first to someone with no order.
  perform pg_temp.expect_rule(format('select public.send_message(gen_random_uuid(), %L, %L, %L)',
    s, b, 'Salem'), 'notOwner');
  -- Two buyers cannot write to each other.
  perform pg_temp.expect_rule(format('select public.send_message(gen_random_uuid(), %L, %L, %L)',
    b, x, 'Salem'), 'notFound');
  perform pg_temp.expect_rule(format('select public.send_message(gen_random_uuid(), %L, %L, %L)',
    b, s, '   '), 'invalidMessage');

  m := public.send_message('00000000-0000-0000-0000-00000000e4c1', b, s, ' Fama taille M? ', item);
  if m.body <> 'Fama taille M?' or m.item_id <> item then raise exception 'message %', m; end if;
  -- Same id again: no second row.
  perform public.send_message('00000000-0000-0000-0000-00000000e4c1', b, s, 'Fama taille M?', item);
  if (select count(*) from public.messages where conversation_id = m.conversation_id) <> 1 then
    raise exception 'retry duplicated';
  end if;
  if not exists (select 1 from public.notifications where user_id = s and kind = 'message_received') then
    raise exception 'no notification';
  end if;

  -- Now the shop may answer.
  perform public.send_message(gen_random_uuid(), s, b, 'Ey fama');
  select * into c from public.conversations where id = m.conversation_id;
  if c.buyer_id <> b or c.seller_id <> s or c.seller_read_at is null then raise exception 'conv %', c; end if;

  -- Turning message notifications off stops them.
  insert into public.notification_prefs (user_id, messages) values (b, false);
  delete from public.notifications where user_id = b;
  perform public.send_message(gen_random_uuid(), s, b, 'Zid 7aja?');
  if exists (select 1 from public.notifications where user_id = b) then raise exception 'pref ignored'; end if;

  -- A block stops both ways.
  insert into public.blocks (blocker_id, blocked_id) values (b, s);
  perform pg_temp.expect_rule(format('select public.send_message(gen_random_uuid(), %L, %L, %L)',
    s, b, 'Allo'), 'blocked');
  perform pg_temp.expect_rule(format('select public.send_message(gen_random_uuid(), %L, %L, %L)',
    b, s, 'Allo'), 'blocked');
  delete from public.blocks;

  -- Read marker.
  perform public.read_conversation(b, c.id);
  perform pg_temp.expect_rule(format('select public.read_conversation(%L, %L)', x, c.id), 'notFound');
end $$;

-- Only the two people see the conversation and its messages.
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000e403', true);
do $$
begin
  if exists (select 1 from public.conversations) or exists (select 1 from public.messages) then
    raise exception 'stranger reads';
  end if;
end $$;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000e402', true);
do $$
begin
  if (select count(*) from public.messages) <> 3 then raise exception 'buyer reads'; end if;
  begin
    insert into public.messages (id, conversation_id, sender_id, body)
    select gen_random_uuid(), id, auth.uid(), 'x' from public.conversations;
    raise exception 'direct insert allowed';
  exception when insufficient_privilege then null;
  end;
end $$;
reset role;

-- 20 messages a minute at most.
do $$
declare
  s uuid := '00000000-0000-0000-0000-00000000e401';
  b uuid := '00000000-0000-0000-0000-00000000e402';
begin
  -- The buyer sent 1 already; 19 more makes 20.
  for i in 1..19 loop
    perform public.send_message(gen_random_uuid(), b, s, 'msg ' || i);
  end loop;
  perform pg_temp.expect_rule(format('select public.send_message(gen_random_uuid(), %L, %L, %L)',
    b, s, 'one more'), 'limitReached');
end $$;
rollback;
