-- P2-08: a buyer applies to sell; the owner approves or refuses by hand.
begin;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000a801'), ('00000000-0000-0000-0000-00000000a802'),
  ('00000000-0000-0000-0000-00000000a803');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000a801', 'Amel', false),
  ('00000000-0000-0000-0000-00000000a802', 'Seller', true),
  ('00000000-0000-0000-0000-00000000a803', 'Other', false);

create function pg_temp.expect_rule(p_sql text, p_code text) returns void language plpgsql as $$
begin
  execute p_sql;
  raise exception 'expected % from %', p_code, p_sql;
exception when sqlstate 'P0001' then
  if sqlerrm <> p_code then raise exception 'expected % got % from %', p_code, sqlerrm, p_sql; end if;
end $$;

do $$
declare
  u uuid := '00000000-0000-0000-0000-00000000a801';
  s uuid := '00000000-0000-0000-0000-00000000a802';
  a1 uuid := '00000000-0000-0000-0000-00000000a811';
  a2 uuid := '00000000-0000-0000-0000-00000000a812';
  f text := u::text || '/front.jpg';
  b text := u::text || '/back.jpg';
  v public.seller_applications;
begin
  perform pg_temp.expect_rule(format(
    'select public.submit_seller_application(%L, %L, ''Fripe Amel'', ''+21698123456'', ''tunis'', ''individual'', null, null, %L, %L, null)',
    a1, s, s::text || '/f.jpg', s::text || '/b.jpg'), 'alreadySeller');
  -- Another user's folder, a bad phone, a company without its details.
  perform pg_temp.expect_rule(format(
    'select public.submit_seller_application(%L, %L, ''Fripe Amel'', ''+21698123456'', ''tunis'', ''individual'', null, null, %L, %L, null)',
    a1, u, s::text || '/f.jpg', b), 'invalidRequest');
  perform pg_temp.expect_rule(format(
    'select public.submit_seller_application(%L, %L, ''Fripe Amel'', ''98123456'', ''tunis'', ''individual'', null, null, %L, %L, null)',
    a1, u, f, b), 'invalidRequest');
  perform pg_temp.expect_rule(format(
    'select public.submit_seller_application(%L, %L, ''Fripe Amel'', ''+21698123456'', ''tunis'', ''company'', ''SARL'', null, %L, %L, null)',
    a1, u, f, b), 'invalidRequest');

  v := public.submit_seller_application(a1, u, '  Fripe Amel ', '+21698123456', 'tunis',
    'individual', 'ignored', 'ignored', f, b, null);
  if v.status <> 'pending' or v.shop_name <> 'Fripe Amel' or v.business_name is not null then
    raise exception 'submit: %', v;
  end if;
  if (public.submit_seller_application(a1, u, 'x', 'x', 'tunis', 'individual', null, null, f, b, null)).id <> a1 then
    raise exception 'not idempotent';
  end if;
  perform pg_temp.expect_rule(format(
    'select public.submit_seller_application(%L, %L, ''Fripe Amel'', ''+21698123456'', ''tunis'', ''individual'', null, null, %L, %L, null)',
    a2, u, f, b), 'applicationOpen');

  -- A refusal needs a reason; the user can apply again.
  perform pg_temp.expect_rule(format(
    'select public.review_seller_application(%L, false, ''  '')', a1), 'invalidRequest');
  v := public.review_seller_application(a1, false, 'Taswiret el carte mech wadh7a');
  if v.status <> 'refused' or v.reviewed_at is null then raise exception 'refuse: %', v; end if;
  perform pg_temp.expect_rule(format(
    'select public.review_seller_application(%L, true)', a1), 'invalidRequest');
  if public.is_seller(u) then raise exception 'refused became seller'; end if;

  v := public.submit_seller_application(a2, u, 'Fripe Amel', '+21698123456', 'sfax',
    'company', 'Amel SARL', 'B0123456', f, b, u::text || '/selfie.jpg');
  if v.business_name <> 'Amel SARL' then raise exception 'company: %', v; end if;
  v := public.review_seller_application(a2, true);
  if v.status <> 'approved' or not public.is_seller(u) then raise exception 'approve: %', v; end if;
  if not exists (
    select 1 from public.shops where seller_id = u and name = 'Fripe Amel' and governorate = 'sfax'
  ) then
    raise exception 'shop not opened';
  end if;
end $$;

-- Each user reads only their own applications and cannot call the functions.
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000a803', true);
do $$ begin
  if (select count(*) from public.seller_applications) <> 0 then raise exception 'other sees applications'; end if;
  begin
    perform public.review_seller_application('00000000-0000-0000-0000-00000000a811', true);
    raise exception 'user reviewed';
  exception when insufficient_privilege then null;
  end;
end $$;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000a801', true);
do $$ begin
  if (select count(*) from public.seller_applications) <> 2 then raise exception 'applicant reads own'; end if;
end $$;
reset role;
rollback;
