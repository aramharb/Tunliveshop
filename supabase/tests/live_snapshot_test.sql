begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000c901'), ('00000000-0000-0000-0000-00000000c902');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000c901', 'Sami', true),
  ('00000000-0000-0000-0000-00000000c902', 'Mariem', false);
insert into public.items (id, seller_id, title, category, price_millimes, stock, status, selling_method)
values
  ('00000000-0000-0000-0000-00000000c9a1', '00000000-0000-0000-0000-00000000c901', 'Botte', 'sbabet', 45000, 2, 'active', 'fixed_price'),
  ('00000000-0000-0000-0000-00000000c9a2', '00000000-0000-0000-0000-00000000c901', 'Montre', 'tech', 20000, 1, 'active', 'auction'),
  ('00000000-0000-0000-0000-00000000c9a3', '00000000-0000-0000-0000-00000000c901', 'Draft', 'tech', 0, 0, 'draft', 'fixed_price');
insert into public.lives (id, seller_id, title, category, status, viewer_count)
  values ('00000000-0000-0000-0000-00000000c9b1', '00000000-0000-0000-0000-00000000c901', 'L', 'sbabet', 'live', 42);

select public.pin_item('00000000-0000-0000-0000-00000000c9b1', '00000000-0000-0000-0000-00000000c9a1',
  '00000000-0000-0000-0000-00000000c901');
select public.buy_now('00000000-0000-0000-0000-00000000c9d1', '00000000-0000-0000-0000-00000000c9b1',
  '00000000-0000-0000-0000-00000000c9a1', '00000000-0000-0000-0000-00000000c902');
select public.start_auction('00000000-0000-0000-0000-00000000c9b1', '00000000-0000-0000-0000-00000000c9a2',
  '00000000-0000-0000-0000-00000000c901', 20000, 1000, 30, 'sudden_death');

do $$ declare s jsonb; begin
  s := public.live_snapshot('00000000-0000-0000-0000-00000000c9b1');
  if s->>'pinnedItemId' <> '00000000-0000-0000-0000-00000000c9a2' then
    raise exception 'pinned: %', s->>'pinnedItemId';
  end if;
  if (s->>'viewerCount')::int <> 42 then raise exception 'viewers'; end if;
  if (s->'items'->'00000000-0000-0000-0000-00000000c9a1'->>'stock')::int <> 1 then
    raise exception 'stock not taken: %', s->'items';
  end if;
  if s->'items' ? '00000000-0000-0000-0000-00000000c9a3' then raise exception 'draft listed'; end if;
  if s->'auction'->>'mode' <> 'suddenDeath' or s->'auction'->>'status' <> 'running' then
    raise exception 'auction: %', s->'auction';
  end if;
  if jsonb_array_length(s->'purchases') <> 1
     or s->'purchases'->0->>'status' <> 'reserved' then
    raise exception 'purchases: %', s->'purchases';
  end if;
  if s->'chat'->0->>'kind' <> 'purchase' or s->'chat'->0->>'authorName' <> 'Mariem' then
    raise exception 'chat: %', s->'chat';
  end if;
  if public.live_snapshot('00000000-0000-0000-0000-00000000c9ff') is not null then
    raise exception 'unknown live returned something';
  end if;
end $$;
rollback;
