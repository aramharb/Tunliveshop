begin;
insert into auth.users (id) values ('00000000-0000-0000-0000-00000000a601');
insert into public.profiles (id, display_name, is_seller)
  values ('00000000-0000-0000-0000-00000000a601', 'Sami', true);
insert into public.items (id, seller_id, title, category, price_millimes, stock, status)
values
  ('00000000-0000-0000-0000-00000000a6a1', '00000000-0000-0000-0000-00000000a601', 'Botte', 'sbabet', 45000, 2, 'active'),
  ('00000000-0000-0000-0000-00000000a6a2', '00000000-0000-0000-0000-00000000a601', 'Sandale', 'sbabet', 30000, 1, 'active');
insert into public.lives (id, seller_id, title, category, status)
  values ('00000000-0000-0000-0000-00000000a6b1', '00000000-0000-0000-0000-00000000a601', 'L', 'sbabet', 'live');

-- Import during the live: position given automatically at the end.
insert into public.live_items (live_id, item_id) values
  ('00000000-0000-0000-0000-00000000a6b1', '00000000-0000-0000-0000-00000000a6a1');
insert into public.live_items (live_id, item_id) values
  ('00000000-0000-0000-0000-00000000a6b1', '00000000-0000-0000-0000-00000000a6a2');
do $$ begin
  if (select position from public.live_items
      where item_id = '00000000-0000-0000-0000-00000000a6a2') <> 2 then
    raise exception 'imported product not at the end';
  end if;
end $$;
-- Reordering during the live is refused.
do $$ begin
  update public.live_items set position = 9
  where item_id = '00000000-0000-0000-0000-00000000a6a1';
  raise exception 'reorder during live accepted';
exception when raise_exception then
  if sqlerrm <> 'liveNotEditable' then raise; end if;
end $$;

-- Pin then unpin; another seller cannot unpin.
select public.pin_item('00000000-0000-0000-0000-00000000a6b1',
  '00000000-0000-0000-0000-00000000a6a2', '00000000-0000-0000-0000-00000000a601');
do $$ begin
  perform public.unpin_item('00000000-0000-0000-0000-00000000a6b1',
    '00000000-0000-0000-0000-00000000a6ff');
  raise exception 'other seller unpinned';
exception when raise_exception then
  if sqlerrm <> 'notOwner' then raise; end if;
end $$;
select public.unpin_item('00000000-0000-0000-0000-00000000a6b1',
  '00000000-0000-0000-0000-00000000a601');
do $$ begin
  if (select pinned_item_id from public.lives
      where id = '00000000-0000-0000-0000-00000000a6b1') is not null then
    raise exception 'still pinned';
  end if;
end $$;

-- A buyer can buy a product that is not pinned.
insert into auth.users (id) values ('00000000-0000-0000-0000-00000000a602');
insert into public.profiles (id, display_name) values ('00000000-0000-0000-0000-00000000a602', 'Buyer');
select public.buy_now(gen_random_uuid(), '00000000-0000-0000-0000-00000000a6b1',
  '00000000-0000-0000-0000-00000000a6a1', '00000000-0000-0000-0000-00000000a602');
do $$ begin
  if (select stock from public.items where id = '00000000-0000-0000-0000-00000000a6a1') <> 1 then
    raise exception 'unpinned buy did not reserve';
  end if;
end $$;
rollback;
