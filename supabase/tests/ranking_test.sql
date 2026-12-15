-- P3-03: seller score from delivery, cancels, complaints, rating and
-- followers; recommended lives for the caller.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000e301'), ('00000000-0000-0000-0000-00000000e302'),
  ('00000000-0000-0000-0000-00000000e303'), ('00000000-0000-0000-0000-00000000e304'),
  ('00000000-0000-0000-0000-00000000e305');
insert into public.profiles (id, display_name, is_seller, created_at) values
  ('00000000-0000-0000-0000-00000000e301', 'Seller', true, now() - interval '60 days'),
  ('00000000-0000-0000-0000-00000000e302', 'Buyer 1', false, now() - interval '60 days'),
  ('00000000-0000-0000-0000-00000000e303', 'Buyer 2', false, now()),
  ('00000000-0000-0000-0000-00000000e304', 'Other seller', true, now() - interval '60 days'),
  ('00000000-0000-0000-0000-00000000e305', 'Similar seller', true, now() - interval '60 days');
insert into public.shops (seller_id, name, categories, created_at) values
  ('00000000-0000-0000-0000-00000000e301', 'A', '{sbabet}', now() - interval '60 days'),
  ('00000000-0000-0000-0000-00000000e304', 'B', '{tech}', now() - interval '60 days'),
  ('00000000-0000-0000-0000-00000000e305', 'C', '{sbabet}', now() - interval '60 days');
insert into public.items (id, seller_id, title, category, price_millimes, stock, status) values
  ('00000000-0000-0000-0000-00000000e3a1', '00000000-0000-0000-0000-00000000e301', 'Sabbat', 'sbabet', 10000, 5, 'active'),
  ('00000000-0000-0000-0000-00000000e3a2', '00000000-0000-0000-0000-00000000e301', 'Sandala', 'sbabet', 10000, 5, 'active');
insert into public.lives (id, seller_id, title, category, status, viewer_count) values
  ('00000000-0000-0000-0000-00000000e3b1', '00000000-0000-0000-0000-00000000e301', 'A live', 'sbabet', 'live', 3),
  ('00000000-0000-0000-0000-00000000e3b2', '00000000-0000-0000-0000-00000000e304', 'B live', 'tech', 'live', 50),
  ('00000000-0000-0000-0000-00000000e3b3', '00000000-0000-0000-0000-00000000e305', 'C live', 'other', 'live', 0);
insert into public.purchases (id, live_id, item_id, buyer_id, seller_id, price_millimes, position, status) values
  (gen_random_uuid(), '00000000-0000-0000-0000-00000000e3b1', '00000000-0000-0000-0000-00000000e3a1',
   '00000000-0000-0000-0000-00000000e302', '00000000-0000-0000-0000-00000000e301', 10000, 1, 'reserved'),
  (gen_random_uuid(), '00000000-0000-0000-0000-00000000e3b1', '00000000-0000-0000-0000-00000000e3a2',
   '00000000-0000-0000-0000-00000000e303', '00000000-0000-0000-0000-00000000e301', 10000, 1, 'reserved');
insert into public.follows (follower_id, seller_id) values
  ('00000000-0000-0000-0000-00000000e302', '00000000-0000-0000-0000-00000000e301'),
  ('00000000-0000-0000-0000-00000000e303', '00000000-0000-0000-0000-00000000e301');

do $$
declare
  s uuid := '00000000-0000-0000-0000-00000000e301';
  v record;
begin
  -- Fresh seller: neutral marks, one follower counted (the new account is not).
  select * into v from public.seller_stats(s);
  if v.followers <> 1 then raise exception 'followers %', v.followers; end if;
  if v.score <> round(24 + 20 + 15 + 10 + 10 * ln(2::numeric) / ln(1001::numeric), 1) then
    raise exception 'fresh score %', v.score;
  end if;

  -- One order delivered, one cancelled by the seller.
  update public.orders set status = 'delivered', cash_status = 'collected', delivered_at = now(),
    cash_collected_millimes = 10000, cash_collected_by = 'courier'
  where buyer_id = '00000000-0000-0000-0000-00000000e302';
  perform set_config('fripi.actor', s::text, true);
  update public.orders set status = 'cancelled', closed_at = now(), cancel_reason = 'ma3adech'
  where buyer_id = '00000000-0000-0000-0000-00000000e303' and seller_id = s;
  perform set_config('fripi.actor', '', true);
  select * into v from public.seller_stats(s);
  if (v.delivered, v.failed, v.seller_cancels) <> (1, 0, 1) then
    raise exception 'counts % % %', v.delivered, v.failed, v.seller_cancels;
  end if;
  if v.score <> round(24 + 25 + (1 - 1.0 / v.past_checkout) * 15 + 10 + 10 * ln(2::numeric) / ln(1001::numeric), 1) then
    raise exception 'score % past %', v.score, v.past_checkout;
  end if;
end $$;

-- A buyer cannot read someone else's performance; the seller reads their own.
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000e302', true);
do $$
begin
  perform * from public.seller_performance();
  raise exception 'buyer read performance';
exception when sqlstate 'P0001' then
  if sqlerrm <> 'notOwner' then raise; end if;
end $$;

-- Buyer 1 follows A and bought shoes: A first (followed), then C (similar
-- shop), then B (most viewers but nothing in common).
do $$
declare ids uuid[]; reasons text[];
begin
  select array_agg(live_id order by score desc, live_id), array_agg(reason order by score desc, live_id)
  into ids, reasons
  from public.recommended_lives(50)
  where live_id in ('00000000-0000-0000-0000-00000000e3b1', '00000000-0000-0000-0000-00000000e3b2',
                    '00000000-0000-0000-0000-00000000e3b3');
  if ids <> array['00000000-0000-0000-0000-00000000e3b1', '00000000-0000-0000-0000-00000000e3b3',
                  '00000000-0000-0000-0000-00000000e3b2']::uuid[] then
    raise exception 'order %', ids;
  end if;
  if reasons <> array['followed', 'similar', 'popular'] then raise exception 'reasons %', reasons; end if;
end $$;

select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000e301', true);
do $$
begin
  if (select delivered from public.seller_performance()) <> 1 then raise exception 'own'; end if;
  -- A seller is never shown their own live.
  if exists (select 1 from public.recommended_lives(50)
             where live_id = '00000000-0000-0000-0000-00000000e3b1') then
    raise exception 'own live';
  end if;
end $$;
reset role;
rollback;
