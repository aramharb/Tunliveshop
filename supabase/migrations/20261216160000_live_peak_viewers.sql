-- P2-09: the highest viewer count a live reached, for the post-live summary
-- (scope 2.13, 2.14). Kept by the database whenever viewer_count changes, so
-- the LiveKit webhook needs no change.
alter table public.lives
  add column peak_viewer_count integer not null default 0 check (peak_viewer_count >= 0);

create function public.keep_peak_viewers() returns trigger
language plpgsql as $$
begin
  new.peak_viewer_count := greatest(coalesce(old.peak_viewer_count, 0), new.viewer_count);
  return new;
end;
$$;

create trigger lives_peak_viewers
  before update of viewer_count on public.lives
  for each row execute function public.keep_peak_viewers();
