-- P1-14: rows the app follows with Supabase Realtime outside a live (the live
-- itself uses the LiveKit data channel, P1-09). Realtime applies the same RLS,
-- so a buyer only hears about their own orders. Skipped on a plain Postgres
-- that has no `supabase_realtime` publication (local tests).
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    alter publication supabase_realtime add table public.orders, public.purchases;
  end if;
end $$;
