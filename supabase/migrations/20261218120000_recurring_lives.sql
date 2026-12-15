-- P4-07: weekly lives and the number of interested buyers (scope 2.4).
--
-- A weekly live, once ended, plans the next one a week later with the same
-- title, description, tags, cover, settings and the products still for sale,
-- in the same order. Cancelling a live stops its series; to skip a week the
-- seller moves the date instead.

alter table public.lives
  add column repeat_weekly boolean not null default false,
  add column repeat_of uuid references public.lives (id) on delete set null;

create unique index lives_repeat_of on public.lives (repeat_of)
  where repeat_of is not null;

-- The next start: whole weeks after the base, the first one in the future.
create or replace function public.next_weekly_start(p_base timestamptz, p_now timestamptz)
returns timestamptz
language sql
immutable
as $$
  select p_base + interval '7 days' * greatest(
    1,
    floor(extract(epoch from (p_now - p_base)) / (7 * 86400))::integer + 1
  );
$$;

create or replace function public.plan_next_weekly_live()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_next uuid;
begin
  if new.status <> 'ended' or old.status = 'ended' or not new.repeat_weekly then
    return null;
  end if;
  if exists (select 1 from public.lives where repeat_of = new.id) then
    return null;
  end if;
  insert into public.lives (
    seller_id, title, category, status, scheduled_at, description, tags,
    cover_path, verified_buyers_only, repeat_weekly, repeat_of
  ) values (
    new.seller_id, new.title, new.category, 'scheduled',
    public.next_weekly_start(coalesce(new.scheduled_at, new.started_at, now()), now()),
    new.description, new.tags, new.cover_path, new.verified_buyers_only,
    true, new.id
  )
  returning id into v_next;

  insert into public.live_items (live_id, item_id, position)
  select v_next, li.item_id,
         row_number() over (order by li.position)
  from public.live_items li
  join public.items i on i.id = li.item_id
  where li.live_id = new.id and i.status = 'active' and i.stock > 0;

  return null;
end;
$$;

create trigger lives_plan_next_weekly
  after update of status on public.lives
  for each row execute function public.plan_next_weekly_live();

-- How many buyers bookmarked a live (scope 2.4). Only its seller sees it:
-- null for anyone else.
create or replace function public.interested_count(p_live_id uuid)
returns integer
language sql
stable
security definer
set search_path = public
as $$
  select case
    when l.seller_id = auth.uid() then
      (select count(*)::integer from public.bookmarks b where b.live_id = l.id)
  end
  from public.lives l
  where l.id = p_live_id;
$$;

revoke all on function public.plan_next_weekly_live() from public, anon, authenticated;
revoke all on function public.interested_count(uuid) from public, anon;
grant execute on function public.interested_count(uuid) to authenticated;
