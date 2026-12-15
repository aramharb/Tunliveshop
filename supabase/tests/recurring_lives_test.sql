-- P4-07: a weekly live plans the next one when it ends; the seller sees how
-- many buyers bookmarked a live.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000f401'), ('00000000-0000-0000-0000-00000000f402'),
  ('00000000-0000-0000-0000-00000000f403');
insert into public.profiles (id, display_name, is_seller, created_at) values
  ('00000000-0000-0000-0000-00000000f401', 'Seller', true, now() - interval '1 year'),
  ('00000000-0000-0000-0000-00000000f402', 'Amine', false, now() - interval '1 year'),
  ('00000000-0000-0000-0000-00000000f403', 'Sarra', false, now() - interval '1 year');
insert into public.shops (seller_id, name) values ('00000000-0000-0000-0000-00000000f401', 'Fripe');
insert into public.items (id, seller_id, title, category, price_millimes, stock, status)
values
  ('00000000-0000-0000-0000-00000000f4a1', '00000000-0000-0000-0000-00000000f401',
   'Veste', 'hwayej', 10000, 2, 'active'),
  ('00000000-0000-0000-0000-00000000f4a2', '00000000-0000-0000-0000-00000000f401',
   'Sac', 'hwayej', 5000, 0, 'active'),
  ('00000000-0000-0000-0000-00000000f4a3', '00000000-0000-0000-0000-00000000f401',
   'Kabbout', 'hwayej', 8000, 1, 'active');
insert into public.lives (id, seller_id, title, category, status, scheduled_at,
                          tags, repeat_weekly, verified_buyers_only)
values
  ('00000000-0000-0000-0000-00000000f4b1', '00000000-0000-0000-0000-00000000f401',
   'Weekly', 'women', 'scheduled', now() + interval '1 hour', '{fripe}', true, true),
  ('00000000-0000-0000-0000-00000000f4b2', '00000000-0000-0000-0000-00000000f401',
   'Once', 'women', 'scheduled', now() + interval '1 hour', '{}', false, false);
insert into public.live_items (live_id, item_id, position) values
  ('00000000-0000-0000-0000-00000000f4b1', '00000000-0000-0000-0000-00000000f4a3', 1),
  ('00000000-0000-0000-0000-00000000f4b1', '00000000-0000-0000-0000-00000000f4a2', 2),
  ('00000000-0000-0000-0000-00000000f4b1', '00000000-0000-0000-0000-00000000f4a1', 3);
insert into public.bookmarks (user_id, live_id) values
  ('00000000-0000-0000-0000-00000000f402', '00000000-0000-0000-0000-00000000f4b1'),
  ('00000000-0000-0000-0000-00000000f403', '00000000-0000-0000-0000-00000000f4b1');

do $$
declare
  s uuid := '00000000-0000-0000-0000-00000000f401';
  b uuid := '00000000-0000-0000-0000-00000000f402';
  weekly uuid := '00000000-0000-0000-0000-00000000f4b1';
  once uuid := '00000000-0000-0000-0000-00000000f4b2';
  nxt public.lives;
  n integer;
  items uuid[];
begin
  -- Whole weeks after the base, the first in the future.
  if public.next_weekly_start('2026-12-01 20:00+00', '2026-12-03 10:00+00')
     <> '2026-12-08 20:00+00' then raise exception 'next week'; end if;
  if public.next_weekly_start('2026-12-01 20:00+00', '2026-12-16 10:00+00')
     <> '2026-12-22 20:00+00' then raise exception 'weeks skipped while late'; end if;

  -- Interested buyers: the seller only.
  perform set_config('request.jwt.claim.sub', s::text, true);
  set local role authenticated;
  if public.interested_count(weekly) <> 2 then raise exception 'count'; end if;
  if public.interested_count(once) <> 0 then raise exception 'count zero'; end if;
  perform set_config('request.jwt.claim.sub', b::text, true);
  if public.interested_count(weekly) is not null then raise exception 'buyer sees count'; end if;
  reset role;

  -- A weekly live, ended, plans the next week with products still for sale.
  update public.lives set status = 'live', started_at = now() where id = weekly;
  update public.lives set status = 'ended', ended_at = now() where id = weekly;
  select * into nxt from public.lives where repeat_of = weekly;
  if not found then raise exception 'no next live'; end if;
  if nxt.status <> 'scheduled' or not nxt.repeat_weekly or nxt.title <> 'Weekly'
     or nxt.tags <> '{fripe}' or not nxt.verified_buyers_only then
    raise exception 'next live copy %', row_to_json(nxt);
  end if;
  if nxt.scheduled_at <= now() + interval '6 days' then
    raise exception 'next live not a week later: %', nxt.scheduled_at;
  end if;
  select array_agg(item_id order by position) into items
  from public.live_items where live_id = nxt.id;
  if items <> array['00000000-0000-0000-0000-00000000f4a3',
                    '00000000-0000-0000-0000-00000000f4a1']::uuid[] then
    raise exception 'next products %', items;
  end if;

  -- Ending the next one plans the one after; one live is planned only once.
  update public.lives set status = 'live' where id = nxt.id;
  update public.lives set status = 'ended' where id = nxt.id;
  select count(*) into n from public.lives where repeat_of = nxt.id;
  if n <> 1 then raise exception 'series continues: %', n; end if;

  -- A one-off live and a cancelled weekly live plan nothing.
  update public.lives set status = 'live' where id = once;
  update public.lives set status = 'ended' where id = once;
  if exists (select 1 from public.lives where repeat_of = once) then
    raise exception 'one-off repeated';
  end if;
  update public.lives set status = 'cancelled'
  where repeat_of = nxt.id;
  if exists (select 1 from public.lives l join public.lives p on l.repeat_of = p.id
             where p.repeat_of = nxt.id) then
    raise exception 'cancelled repeated';
  end if;
end;
$$;
rollback;
