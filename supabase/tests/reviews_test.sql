-- P3-05: one review per delivered order, by its buyer; the seller answers;
-- the shop keeps the average of shown reviews.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000d501'), ('00000000-0000-0000-0000-00000000d502'),
  ('00000000-0000-0000-0000-00000000d503');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000d501', 'Seller', true),
  ('00000000-0000-0000-0000-00000000d502', 'Buyer', false),
  ('00000000-0000-0000-0000-00000000d503', 'Other', false);
insert into public.shops (seller_id, name) values ('00000000-0000-0000-0000-00000000d501', 'Fripe');
insert into public.items (id, seller_id, title, category, price_millimes, stock, status)
values ('00000000-0000-0000-0000-00000000d5a1', '00000000-0000-0000-0000-00000000d501',
  'Sac', 'hwayej', 10000, 3, 'active');
insert into public.lives (id, seller_id, title, category, status) values
  ('00000000-0000-0000-0000-00000000d5b1', '00000000-0000-0000-0000-00000000d501', 'Fripe', 'women', 'live');
insert into public.purchases (id, live_id, item_id, buyer_id, seller_id, price_millimes, position, status)
values (gen_random_uuid(), '00000000-0000-0000-0000-00000000d5b1', '00000000-0000-0000-0000-00000000d5a1',
  '00000000-0000-0000-0000-00000000d502', '00000000-0000-0000-0000-00000000d501', 10000, 1, 'reserved');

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
  s uuid := '00000000-0000-0000-0000-00000000d501';
  b uuid := '00000000-0000-0000-0000-00000000d502';
  x uuid := '00000000-0000-0000-0000-00000000d503';
  o uuid;
  r uuid := gen_random_uuid();
  v public.reviews;
begin
  select id into o from public.orders where buyer_id = b;
  perform pg_temp.expect_rule(format(
    'select public.submit_review(%L, %L, %L, 5::smallint, null, null, null, null, null, null)',
    r, b, o), 'wrongOrderStatus');
  update public.orders set status = 'delivered', cash_status = 'collected', delivered_at = now(),
    cash_collected_millimes = 10000, cash_collected_by = 'courier' where id = o;
  perform pg_temp.expect_rule(format(
    'select public.submit_review(%L, %L, %L, 5::smallint, null, null, null, null, null, null)',
    r, x, o), 'notOwner');
  perform pg_temp.expect_rule(format(
    'select public.submit_review(%L, %L, %L, 6::smallint, null, null, null, null, null, null)',
    r, b, o), 'invalidReview');
  perform pg_temp.expect_rule(format(
    'select public.submit_review(%L, %L, %L, 4::smallint, 9::smallint, null, null, null, null, null)',
    r, b, o), 'invalidReview');
  v := public.submit_review(r, b, o, 4::smallint, 5::smallint, null, 3::smallint, null,
    '  Behi barcha  ', array['p1.jpg']);
  if v.body <> 'Behi barcha' or v.seller_id <> s then raise exception 'saved review'; end if;
  -- Sent twice with the same id: the same review back.
  v := public.submit_review(r, b, o, 1::smallint, null, null, null, null, null, null);
  if v.stars <> 4 then raise exception 'not idempotent'; end if;
  perform pg_temp.expect_rule(format(
    'select public.submit_review(%L, %L, %L, 5::smallint, null, null, null, null, null, null)',
    gen_random_uuid(), b, o), 'alreadyReviewed');
  if (select rating_avg from public.shops where seller_id = s) <> 4
     or (select rating_count from public.shops where seller_id = s) <> 1 then
    raise exception 'shop rating';
  end if;
  if (select count(*) from public.notifications where user_id = s and kind::text = 'review_received') <> 1 then
    raise exception 'seller not told';
  end if;

  perform pg_temp.expect_rule(format('select public.reply_review(%L, %L, %L)', r, b, 'hi'), 'notOwner');
  perform pg_temp.expect_rule(format('select public.reply_review(%L, %L, %L)', r, s, '  '), 'invalidReview');
  v := public.reply_review(r, s, 'Ya3tik sa77a');
  if v.seller_reply <> 'Ya3tik sa77a' or v.replied_at is null then raise exception 'reply'; end if;

  -- The owner hides a reported review: it leaves the average.
  update public.reviews set hidden = true where id = r;
  if (select rating_count from public.shops where seller_id = s) <> 0
     or (select rating_avg from public.shops where seller_id = s) is not null then
    raise exception 'hidden still counted';
  end if;
end $$;

set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000d503', true);
do $$ begin
  if (select count(*) from public.reviews) <> 0 then raise exception 'other sees hidden'; end if;
  insert into public.reports (reporter_id, target_type, target_id, reason)
    select '00000000-0000-0000-0000-00000000d503', 'review', gen_random_uuid(), 'insults';
  begin
    insert into public.reviews (id, order_id, seller_id, buyer_id, stars)
      values (gen_random_uuid(), gen_random_uuid(), '00000000-0000-0000-0000-00000000d501',
        '00000000-0000-0000-0000-00000000d503', 5);
    raise exception 'wrote a review directly';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.submit_review(gen_random_uuid(), '00000000-0000-0000-0000-00000000d503',
      gen_random_uuid(), 5::smallint, null, null, null, null, null, null);
    raise exception 'called submit_review';
  exception when insufficient_privilege then null;
  end;
end $$;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000d502', true);
do $$ begin
  if (select count(*) from public.reviews) <> 1 then raise exception 'buyer lost own hidden review'; end if;
end $$;
reset role;
rollback;
