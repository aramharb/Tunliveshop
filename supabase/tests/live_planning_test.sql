begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000f101'), ('00000000-0000-0000-0000-00000000f102');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000f101', 'Lina', true),
  ('00000000-0000-0000-0000-00000000f102', 'Other', true);
insert into public.items (id, seller_id, title, category, price_millimes, stock, status)
values
  ('00000000-0000-0000-0000-00000000f1a1', '00000000-0000-0000-0000-00000000f101', 'Robe', 'hwayej', 45000, 1, 'active'),
  ('00000000-0000-0000-0000-00000000f1a2', '00000000-0000-0000-0000-00000000f101', 'Jacket', 'hwayej', 60000, 1, 'active'),
  ('00000000-0000-0000-0000-00000000f1a3', '00000000-0000-0000-0000-00000000f101', 'Draft', 'hwayej', 0, 1, 'draft'),
  ('00000000-0000-0000-0000-00000000f1a4', '00000000-0000-0000-0000-00000000f102', 'Theirs', 'hwayej', 1000, 1, 'active');

-- Past schedule refused.
do $$ begin
  insert into public.lives (seller_id, title, category, scheduled_at)
  values ('00000000-0000-0000-0000-00000000f101', 'L', 'hwayej', now() - interval '1 hour');
  raise exception 'past schedule accepted';
exception when raise_exception then
  if sqlerrm <> 'scheduleInPast' then raise; end if;
end $$;

insert into public.lives (id, seller_id, title, category, scheduled_at, tags)
values ('00000000-0000-0000-0000-00000000f1b1', '00000000-0000-0000-0000-00000000f101',
        'Fripe', 'hwayej', now() + interval '1 day', '{"#Fripe","fripe"," Sbabet "}');
do $$ declare t text[]; begin
  select tags into t from public.lives where id = '00000000-0000-0000-0000-00000000f1b1';
  if not (t @> '{fripe,sbabet}' and cardinality(t) = 2) then
    raise exception 'tags not normalized: %', t;
  end if;
end $$;

-- Ordered products, then swapped inside one transaction.
insert into public.live_items (live_id, item_id, position) values
  ('00000000-0000-0000-0000-00000000f1b1', '00000000-0000-0000-0000-00000000f1a1', 1),
  ('00000000-0000-0000-0000-00000000f1b1', '00000000-0000-0000-0000-00000000f1a2', 2);
update public.live_items set position = 3 - position
  where live_id = '00000000-0000-0000-0000-00000000f1b1';
do $$ declare first uuid; begin
  select item_id into first from public.live_items
  where live_id = '00000000-0000-0000-0000-00000000f1b1' and position = 1;
  if first <> '00000000-0000-0000-0000-00000000f1a2' then raise exception 'order not kept'; end if;
end $$;

-- Drafts and another seller's products refused.
do $$ begin
  insert into public.live_items (live_id, item_id, position)
  values ('00000000-0000-0000-0000-00000000f1b1', '00000000-0000-0000-0000-00000000f1a3', 3);
  raise exception 'draft accepted';
exception when raise_exception then
  if sqlerrm <> 'invalidLive' then raise; end if;
end $$;
do $$ begin
  insert into public.live_items (live_id, item_id, position)
  values ('00000000-0000-0000-0000-00000000f1b1', '00000000-0000-0000-0000-00000000f1a4', 3);
  raise exception 'other seller product accepted';
exception when raise_exception then
  if sqlerrm <> 'notFound' then raise; end if;
end $$;

-- Cancel: only the owner, then it leaves discovery and is no longer editable.
set local request.jwt.claim.sub = '00000000-0000-0000-0000-00000000f102';
do $$ begin
  perform public.cancel_live('00000000-0000-0000-0000-00000000f1b1');
  raise exception 'other seller cancelled';
exception when raise_exception then
  if sqlerrm <> 'notOwner' then raise; end if;
end $$;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-00000000f101';
select public.cancel_live('00000000-0000-0000-0000-00000000f1b1');
do $$ begin
  if (select status from public.lives where id = '00000000-0000-0000-0000-00000000f1b1') <> 'cancelled' then
    raise exception 'not cancelled';
  end if;
  if exists (select 1 from public.search_lives(p_seller_id => '00000000-0000-0000-0000-00000000f101')) then
    raise exception 'cancelled live still listed';
  end if;
end $$;
do $$ begin
  update public.live_items set position = 5
  where live_id = '00000000-0000-0000-0000-00000000f1b1' and position = 1;
  raise exception 'edit after cancel accepted';
exception when raise_exception then
  if sqlerrm <> 'liveNotEditable' then raise; end if;
end $$;
rollback;
