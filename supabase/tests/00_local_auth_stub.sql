-- Local test only: stands in for the Supabase auth schema and roles.
do $$ begin
  if not exists (select 1 from pg_roles where rolname = 'anon') then create role anon; end if;
  if not exists (select 1 from pg_roles where rolname = 'authenticated') then create role authenticated; end if;
  if not exists (select 1 from pg_roles where rolname = 'service_role') then create role service_role; end if;
end $$;
create schema auth;
create table auth.users (id uuid primary key);
-- Like Supabase: the signed-in user comes from the JWT claim (null when unset).
create function auth.uid() returns uuid language sql stable as $$
  select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid
$$;
-- Like Supabase: the API roles may call it (triggers run with their rights).
grant usage on schema auth to anon, authenticated, service_role;
-- Like Supabase: new tables and functions in public are granted to the API
-- roles by default, so a function that must not be called from the app has to
-- revoke from anon and authenticated, not only from public.
alter default privileges in schema public grant all on tables to anon, authenticated, service_role;
alter default privileges in schema public grant all on sequences to anon, authenticated, service_role;
alter default privileges in schema public grant execute on functions to anon, authenticated, service_role;
