-- Purchase chat: the seller hears about each Buy Now with the buyer's name
-- and phone, and can write to that buyer first.
--
-- 1. A new notification kind, buy_request, in the selling group. It carries
--    the buyer's name and phone so the seller can call or write to them
--    (the owner's rule: the seller sees the first buyers in order and calls
--    the next one when the first does not confirm). Notifications are only
--    readable by the person they are for.
-- 2. send_message: a shop may also write first to a buyer who pressed Buy on
--    one of its products, not only to one with an order.
alter type public.notification_kind add value if not exists 'buy_request';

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
    when 'buy_request' then 'selling'
    when 'message_received' then 'messages'
    else 'orders'
  end
$$;

-- The phone a seller sees for a buyer: the one on their profile, or the one
-- on their default delivery address.
create function public.buyer_contact_phone(p_buyer uuid)
returns text language sql stable security definer set search_path = public as $$
  select coalesce(
    (select phone from profile_contacts where user_id = p_buyer),
    (select phone from addresses where user_id = p_buyer
       order by is_default desc, created_at limit 1))
$$;
revoke all on function public.buyer_contact_phone(uuid) from public, anon, authenticated;

create or replace function public.notify_purchase() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_item public.items;
begin
  if new.status = 'reserved' and new.auction_id is null
    and (tg_op = 'INSERT' or old.status is distinct from 'reserved') then
    perform notify_user(new.buyer_id, 'purchase_confirmed', jsonb_build_object(
      'live_id', new.live_id, 'item_id', new.item_id,
      'amount_millimes', new.price_millimes));
  end if;
  -- Every Buy Now press, held or in line, goes to the seller. Auction wins
  -- and accepted offers have their own notifications.
  if tg_op = 'INSERT' and new.auction_id is null and new.offer_id is null then
    select * into v_item from items where id = new.item_id;
    perform notify_user(new.seller_id, 'buy_request', jsonb_build_object(
      'live_id', new.live_id, 'item_id', new.item_id, 'purchase_id', new.id,
      'buyer_id', new.buyer_id,
      'buyer_name', (select display_name from profiles where id = new.buyer_id),
      'buyer_phone', buyer_contact_phone(new.buyer_id),
      'title', v_item.title, 'code', v_item.code,
      'amount_millimes', new.price_millimes, 'position', new.position));
  end if;
  return null;
end;
$$;

create or replace function public.send_message(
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
                       where o.buyer_id = v_buyer and o.seller_id = v_seller)
       and not exists (select 1 from purchases p
                       where p.buyer_id = v_buyer and p.seller_id = v_seller) then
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
