-- P1-14: what the app (anon, authenticated) may call or write directly.
-- Runs with Supabase's default grants (see 00_local_auth_stub.sql).
do $$
declare
  bad text;
begin
  -- Security-definer functions run with the owner's rights. Only these may be
  -- called from the app; the rest take a user id and go through Edge Functions.
  select string_agg(p.proname, ', ' order by p.proname) into bad
  from pg_proc p join pg_namespace n on n.oid = p.pronamespace
  where n.nspname = 'public' and p.prosecdef
    and pg_get_function_result(p.oid) <> 'trigger'
    and has_function_privilege('authenticated', p.oid, 'execute')
    and p.proname not in ('add_reactions', 'cancel_live', 'close_auction',
                          'pin_message', 'is_seller',
                          -- P3-02: returns seller ids and public counts only.
                          'home_sellers',
                          -- P3-03: work on auth.uid() only.
                          'seller_performance', 'recommended_lives',
                          -- P3-09: works on auth.uid() only.
                          'seller_loyalty_stats',
                          -- P3-10: checks the caller owns the live.
                          'live_viewer_list', 'my_trust', 'pre_bid_counts',
                          -- P4-07: counts only for the live's seller.
                          'interested_count',
                          -- Account safety: freezes auth.uid() only.
                          'report_hacked_account',
                          -- P4-21: the caller's own history only.
                          'record_browse', 'clear_browsing_history',
                          'for_you_products',
                          -- ADR 0022: read points and freezes for the order
                          -- and return neither.
                          'product_feed', 'search_products');
  if bad is not null then raise exception 'callable by authenticated: %', bad; end if;

  select string_agg(p.proname, ', ' order by p.proname) into bad
  from pg_proc p join pg_namespace n on n.oid = p.pronamespace
  where n.nspname = 'public' and p.prosecdef
    and pg_get_function_result(p.oid) <> 'trigger'
    and has_function_privilege('anon', p.oid, 'execute')
    and p.proname not in ('is_seller');
  if bad is not null then raise exception 'callable by anon: %', bad; end if;

  -- Every table has row-level security.
  select string_agg(c.relname, ', ') into bad
  from pg_class c join pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity;
  if bad is not null then raise exception 'no RLS: %', bad; end if;

  -- Money rows are never written by the app.
  if has_table_privilege('authenticated', 'public.orders', 'insert')
     or has_table_privilege('authenticated', 'public.orders', 'update') then
    raise exception 'orders writable by the app';
  end if;

  -- A buyer's history is written only through record_browse (P4-21).
  if has_table_privilege('authenticated', 'public.browsing_events', 'insert')
     or has_table_privilege('authenticated', 'public.browsing_events', 'update')
     or has_table_privilege('authenticated', 'public.browsing_events', 'delete') then
    raise exception 'browsing_events writable by the app';
  end if;
end $$;
\echo security ok
