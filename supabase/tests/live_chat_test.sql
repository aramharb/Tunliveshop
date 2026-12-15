begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000c801'), ('00000000-0000-0000-0000-00000000c802');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000c801', 'Sami', true),
  ('00000000-0000-0000-0000-00000000c802', 'Mariem', false);
insert into public.items (id, seller_id, title, category, price_millimes, stock, status)
values ('00000000-0000-0000-0000-00000000c8a1', '00000000-0000-0000-0000-00000000c801', 'Botte', 'sbabet', 45000, 2, 'active');
insert into public.lives (id, seller_id, title, category, status) values
  ('00000000-0000-0000-0000-00000000c8b1', '00000000-0000-0000-0000-00000000c801', 'L', 'sbabet', 'live'),
  ('00000000-0000-0000-0000-00000000c8b2', '00000000-0000-0000-0000-00000000c801', 'S', 'sbabet', 'scheduled');

-- A buyer comment is trimmed; asking for another kind does not stick.
insert into public.live_messages (id, live_id, author_id, kind, body) values
  ('00000000-0000-0000-0000-00000000c8c1', '00000000-0000-0000-0000-00000000c8b1',
   '00000000-0000-0000-0000-00000000c802', 'auction_won', '  fama M?  ');
-- The seller's comment becomes a seller message.
insert into public.live_messages (id, live_id, author_id, body) values
  ('00000000-0000-0000-0000-00000000c8c2', '00000000-0000-0000-0000-00000000c8b1',
   '00000000-0000-0000-0000-00000000c801', 'ey fama');
do $$ begin
  if (select body || '/' || kind from public.live_messages
      where id = '00000000-0000-0000-0000-00000000c8c1') <> 'fama M?/comment' then
    raise exception 'comment not cleaned';
  end if;
  if (select kind from public.live_messages
      where id = '00000000-0000-0000-0000-00000000c8c2') <> 'seller' then
    raise exception 'seller kind missing';
  end if;
end $$;

-- Empty, too long, or outside a running live: refused.
do $$ begin
  begin
    insert into public.live_messages (live_id, author_id, body) values
      ('00000000-0000-0000-0000-00000000c8b1', '00000000-0000-0000-0000-00000000c802', '   ');
    raise exception 'empty comment accepted';
  exception when raise_exception then
    if sqlerrm <> 'invalidComment' then raise; end if;
  end;
  begin
    insert into public.live_messages (live_id, author_id, body) values
      ('00000000-0000-0000-0000-00000000c8b1', '00000000-0000-0000-0000-00000000c802', repeat('a', 201));
    raise exception 'long comment accepted';
  exception when raise_exception then
    if sqlerrm <> 'invalidComment' then raise; end if;
  end;
  begin
    insert into public.live_messages (live_id, author_id, body) values
      ('00000000-0000-0000-0000-00000000c8b2', '00000000-0000-0000-0000-00000000c802', 'salem');
    raise exception 'comment on scheduled live accepted';
  exception when raise_exception then
    if sqlerrm <> 'liveNotOn' then raise; end if;
  end;
end $$;

-- A purchase writes its own chat line, with the product code in the view.
select public.buy_now('00000000-0000-0000-0000-00000000c8d1', '00000000-0000-0000-0000-00000000c8b1',
  '00000000-0000-0000-0000-00000000c8a1', '00000000-0000-0000-0000-00000000c802');
do $$ begin
  if not exists (select 1 from public.live_chat_lines
                 where live_id = '00000000-0000-0000-0000-00000000c8b1'
                   and kind = 'purchase' and author_name = 'Mariem' and item_code is not null) then
    raise exception 'no purchase event';
  end if;
end $$;

-- Pinning: only the seller, only typed lines; null unpins.
set local request.jwt.claim.sub = '00000000-0000-0000-0000-00000000c802';
do $$ begin
  perform public.pin_message('00000000-0000-0000-0000-00000000c8b1', '00000000-0000-0000-0000-00000000c8c1');
  raise exception 'buyer pinned';
exception when raise_exception then
  if sqlerrm <> 'notOwner' then raise; end if;
end $$;
select public.add_reactions('00000000-0000-0000-0000-00000000c8b1', 3);
select public.add_reactions('00000000-0000-0000-0000-00000000c8b1', 500);
do $$ begin
  if (select total from public.live_reaction_totals
      where live_id = '00000000-0000-0000-0000-00000000c8b1') <> 23 then
    raise exception 'reaction total wrong';
  end if;
  perform public.add_reactions('00000000-0000-0000-0000-00000000c8b2', 1);
  raise exception 'reaction on scheduled live accepted';
exception when raise_exception then
  if sqlerrm <> 'liveNotOn' then raise; end if;
end $$;

set local request.jwt.claim.sub = '00000000-0000-0000-0000-00000000c801';
select public.pin_message('00000000-0000-0000-0000-00000000c8b1', '00000000-0000-0000-0000-00000000c8c1');
do $$ declare v_event uuid; begin
  if (select pinned_message_id from public.lives where id = '00000000-0000-0000-0000-00000000c8b1')
     <> '00000000-0000-0000-0000-00000000c8c1' then
    raise exception 'not pinned';
  end if;
  select id into v_event from public.live_messages
  where kind = 'purchase' and live_id = '00000000-0000-0000-0000-00000000c8b1';
  begin
    perform public.pin_message('00000000-0000-0000-0000-00000000c8b1', v_event);
    raise exception 'event pinned';
  exception when raise_exception then
    if sqlerrm <> 'notPinnableMessage' then raise; end if;
  end;
  perform public.pin_message('00000000-0000-0000-0000-00000000c8b1', null);
  if (select pinned_message_id from public.lives where id = '00000000-0000-0000-0000-00000000c8b1') is not null then
    raise exception 'not unpinned';
  end if;
end $$;
rollback;
