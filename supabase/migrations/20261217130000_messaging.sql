-- P3-04: private messages between a buyer and a seller (scope 2.20, 3.14),
-- block and report.
--
-- One conversation per (buyer, seller) pair. A message may point at one of
-- the seller's products or at an order between the two. Rules, also in
-- lib/features/messages/domain/direct_message.dart:
--   * a buyer may write to any seller with a shop; a seller may write to a
--     buyer only once they share an order or the buyer wrote first (no cold
--     messages from shops);
--   * nobody writes to someone who blocked them, or whom they blocked
--     (code blocked);
--   * a message is 1 to 1000 characters (code invalidMessage);
--   * at most 20 messages a minute per sender (code limitReached).

alter type public.notification_kind add value 'message_received';

alter table public.notification_prefs
  add column messages boolean not null default true;

create table public.conversations (
  id uuid primary key default gen_random_uuid(),
  buyer_id uuid not null references public.profiles (id) on delete cascade,
  seller_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  last_message_at timestamptz not null default now(),
  buyer_read_at timestamptz,
  seller_read_at timestamptz,
  unique (buyer_id, seller_id),
  check (buyer_id <> seller_id)
);
create index conversations_buyer on public.conversations (buyer_id, last_message_at desc);
create index conversations_seller on public.conversations (seller_id, last_message_at desc);

create table public.messages (
  id uuid primary key,
  conversation_id uuid not null references public.conversations (id) on delete cascade,
  sender_id uuid not null references public.profiles (id) on delete cascade,
  body text not null check (char_length(btrim(body)) between 1 and 1000),
  item_id uuid references public.items (id) on delete set null,
  order_id uuid references public.orders (id) on delete set null,
  created_at timestamptz not null default now()
);
create index messages_conversation on public.messages (conversation_id, created_at);
create index messages_sender_recent on public.messages (sender_id, created_at);

alter table public.conversations enable row level security;
alter table public.messages enable row level security;
create policy conversations_read on public.conversations for select to authenticated
  using (auth.uid() in (buyer_id, seller_id));
create policy messages_read on public.messages for select to authenticated
  using (exists (select 1 from public.conversations c
                 where c.id = conversation_id and auth.uid() in (c.buyer_id, c.seller_id)));
revoke all on public.conversations, public.messages from anon, authenticated;
grant select on public.conversations, public.messages to authenticated;

-- Reports can now point at a message.
alter table public.reports drop constraint reports_target_type_check;
alter table public.reports add constraint reports_target_type_check
  check (target_type in ('user', 'live', 'item', 'review', 'message'));

create or replace function public.notification_group(p_kind public.notification_kind)
returns text language sql immutable as $$
  select case p_kind::text
    when 'followed_live' then 'lives'
    when 'outbid' then 'auctions'
    when 'auction_won' then 'auctions'
    when 'low_stock' then 'selling'
    when 'application_reviewed' then 'selling'
    when 'review_received' then 'selling'
    when 'message_received' then 'messages'
    else 'orders'
  end
$$;

create or replace function public.notify_user(p_user uuid, p_kind public.notification_kind, p_data jsonb)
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
      when 'messages' then v_prefs.messages
      else v_prefs.orders
    end) then
    return;
  end if;
  insert into notifications (user_id, kind, data) values (p_user, p_kind, coalesce(p_data, '{}'));
end;
$$;
revoke execute on function public.notify_user(uuid, public.notification_kind, jsonb)
  from public, anon, authenticated;

create function public.is_blocked_between(a uuid, b uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from blocks
                 where (blocker_id = a and blocked_id = b) or (blocker_id = b and blocked_id = a))
$$;
revoke execute on function public.is_blocked_between(uuid, uuid) from public, anon, authenticated;

-- Sends one message from p_sender to p_to. Called by the `messages` Edge
-- Function with the caller's id. Retrying with the same id is a no-op.
create function public.send_message(
  p_id uuid,
  p_sender uuid,
  p_to uuid,
  p_body text,
  p_item_id uuid default null,
  p_order_id uuid default null
)
returns public.messages
language plpgsql
security definer
set search_path = public
as $$
declare
  v_buyer uuid;
  v_seller uuid;
  v_conv public.conversations;
  v_msg public.messages;
begin
  select * into v_msg from messages where id = p_id;
  if found then
    if v_msg.sender_id <> p_sender then perform rule_error('notOwner'); end if;
    return v_msg;
  end if;

  if p_sender = p_to or not exists (select 1 from profiles where id = p_to) then
    perform rule_error('notFound');
  end if;
  if char_length(btrim(coalesce(p_body, ''))) not between 1 and 1000 then
    perform rule_error('invalidMessage');
  end if;
  if is_blocked_between(p_sender, p_to) then perform rule_error('blocked'); end if;
  if (select count(*) from messages
      where sender_id = p_sender and created_at > now() - interval '1 minute') >= 20 then
    perform rule_error('limitReached');
  end if;

  -- Who is the shop: the one with a shop; when both have one, the receiver
  -- (a seller writing to another seller writes as a buyer).
  if exists (select 1 from shops where seller_id = p_to) then
    v_buyer := p_sender; v_seller := p_to;
  elsif exists (select 1 from shops where seller_id = p_sender) then
    v_buyer := p_to; v_seller := p_sender;
    if not exists (select 1 from conversations c
                   where c.buyer_id = v_buyer and c.seller_id = v_seller
                     and exists (select 1 from messages m
                                 where m.conversation_id = c.id and m.sender_id = v_buyer))
       and not exists (select 1 from orders o
                       where o.buyer_id = v_buyer and o.seller_id = v_seller) then
      perform rule_error('notOwner');
    end if;
  else
    perform rule_error('notFound');
  end if;

  if p_item_id is not null and not exists (
      select 1 from items where id = p_item_id and seller_id = v_seller) then
    perform rule_error('notFound');
  end if;
  if p_order_id is not null and not exists (
      select 1 from orders where id = p_order_id and buyer_id = v_buyer and seller_id = v_seller) then
    perform rule_error('notFound');
  end if;

  insert into conversations (buyer_id, seller_id)
  values (v_buyer, v_seller)
  on conflict (buyer_id, seller_id) do update set last_message_at = now()
  returning * into v_conv;

  insert into messages (id, conversation_id, sender_id, body, item_id, order_id)
  values (p_id, v_conv.id, p_sender, btrim(p_body), p_item_id, p_order_id)
  returning * into v_msg;

  update conversations set last_message_at = v_msg.created_at,
    buyer_read_at = case when p_sender = v_buyer then v_msg.created_at else buyer_read_at end,
    seller_read_at = case when p_sender = v_seller then v_msg.created_at else seller_read_at end
  where id = v_conv.id;

  perform notify_user(p_to, 'message_received', jsonb_build_object(
    'conversation_id', v_conv.id, 'from_id', p_sender,
    'from_name', (select display_name from profiles where id = p_sender),
    'preview', left(btrim(p_body), 80)));
  return v_msg;
end;
$$;
revoke all on function public.send_message(uuid, uuid, uuid, text, uuid, uuid) from public, anon, authenticated;
grant execute on function public.send_message(uuid, uuid, uuid, text, uuid, uuid) to service_role;

-- Marks the conversation read for p_user.
create function public.read_conversation(p_user uuid, p_conversation uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare v_conv public.conversations;
begin
  select * into v_conv from conversations where id = p_conversation;
  if not found or p_user not in (v_conv.buyer_id, v_conv.seller_id) then
    perform rule_error('notFound');
  end if;
  update conversations set
    buyer_read_at = case when p_user = buyer_id then now() else buyer_read_at end,
    seller_read_at = case when p_user = seller_id then now() else seller_read_at end
  where id = p_conversation;
end;
$$;
revoke all on function public.read_conversation(uuid, uuid) from public, anon, authenticated;
grant execute on function public.read_conversation(uuid, uuid) to service_role;
