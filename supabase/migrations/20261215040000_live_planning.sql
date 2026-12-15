-- P1-04: live preparation. Description, tags, cover, ordered products,
-- cancelled lives; a live is only edited while still scheduled.

alter type public.live_status add value if not exists 'cancelled';

alter table public.lives
  add column description text not null default ''
    check (char_length(description) <= 1000),
  add column tags text[] not null default '{}'
    check (cardinality(tags) <= 10),
  add column cover_path text;

-- Presentation order of the products shown in the live (1 = first).
alter table public.live_items add column position integer;
update public.live_items li set position = r.n
from (
  select live_id, item_id,
         row_number() over (partition by live_id order by item_id) as n
  from public.live_items
) r
where r.live_id = li.live_id and r.item_id = li.item_id;
alter table public.live_items
  alter column position set not null,
  add constraint live_items_position_positive check (position > 0),
  add constraint live_items_position_unique unique (live_id, position)
    deferrable initially deferred;

-- Products in a live belong to its seller and are not drafts; the list is
-- only changed while the live is scheduled.
create or replace function public.check_live_item()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_live_id uuid := coalesce(new.live_id, old.live_id);
  v_live public.lives;
  v_item public.items;
begin
  select * into v_live from public.lives where id = v_live_id;
  if not found then
    -- The live itself is being deleted (cascade).
    return coalesce(new, old);
  end if;
  -- pinned_at changes during a live are made by live-pin, not here.
  if tg_op = 'UPDATE' and new.position = old.position
     and new.item_id = old.item_id then
    return new;
  end if;
  if v_live.status <> 'scheduled' then
    perform public.rule_error('liveNotEditable');
  end if;
  if tg_op <> 'DELETE' then
    select * into v_item from public.items where id = new.item_id;
    if not found or v_item.seller_id <> v_live.seller_id then
      perform public.rule_error('notFound');
    end if;
    if v_item.status = 'draft' then
      perform public.rule_error('invalidLive');
    end if;
  end if;
  return coalesce(new, old);
end;
$$;

create trigger live_items_check
  before insert or update or delete on public.live_items
  for each row execute function public.check_live_item();

-- A scheduled time must not be in the past (2 minutes of grace, as the app).
create or replace function public.check_live_schedule()
returns trigger
language plpgsql
as $$
begin
  if new.status = 'scheduled' and new.scheduled_at is not null
     and new.scheduled_at < now() - interval '2 minutes'
     and (tg_op = 'INSERT' or new.scheduled_at is distinct from old.scheduled_at)
  then
    perform public.rule_error('scheduleInPast');
  end if;
  new.tags := array(
    select distinct lower(btrim(t, ' #')) from unnest(new.tags) t
    where btrim(t, ' #') <> ''
  );
  return new;
end;
$$;

create trigger lives_schedule_check
  before insert or update on public.lives
  for each row execute function public.check_live_schedule();

-- The seller cancels a scheduled live. The row policy only allows
-- scheduled -> scheduled updates, so this goes through a function.
create or replace function public.cancel_live(p_live_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_live public.lives;
begin
  select * into v_live from public.lives where id = p_live_id for update;
  if not found then perform public.rule_error('notFound'); end if;
  if v_live.seller_id <> auth.uid() then perform public.rule_error('notOwner'); end if;
  if v_live.status <> 'scheduled' then perform public.rule_error('liveNotEditable'); end if;
  update public.lives set status = 'cancelled' where id = p_live_id;
end;
$$;

revoke all on function public.cancel_live(uuid) from public;
grant execute on function public.cancel_live(uuid) to authenticated;

-- Discovery leaves out cancelled lives and also matches tags.
create or replace function public.search_lives(
  p_query text default '',
  p_category text default null,
  p_status public.live_status default null,
  p_seller_id uuid default null,
  p_min_price integer default null,
  p_max_price integer default null,
  p_sort text default 'viewers',
  p_page integer default 1
)
returns setof public.lives
language sql
stable
security invoker
as $$
  select l.*
  from public.lives l
  join public.profiles p on p.id = l.seller_id
  where l.status::text not in ('ended', 'cancelled')
    and (p_status is null or l.status = p_status)
    and (p_category is null or l.category = p_category)
    and (p_seller_id is null or l.seller_id = p_seller_id)
    and (
      (p_min_price is null and p_max_price is null)
      or exists (
        select 1 from public.items i
        where i.seller_id = l.seller_id
          and (p_min_price is null or i.price_millimes >= p_min_price)
          and (p_max_price is null or i.price_millimes <= p_max_price)
      )
    )
    and (
      public.normalize_arabizi(p_query) = ''
      or l.search_text like '%' || public.normalize_arabizi(p_query) || '%'
      or exists (
        select 1 from unnest(l.tags) t
        where t like '%' || public.normalize_arabizi(p_query) || '%'
      )
      or public.normalize_arabizi(p.display_name) like '%' || public.normalize_arabizi(p_query) || '%'
      or exists (
        select 1 from public.items i
        where i.seller_id = l.seller_id
          and i.search_text like '%' || public.normalize_arabizi(p_query) || '%'
      )
    )
  order by
    (l.status = 'live') desc,
    case when p_sort = 'viewers' then l.viewer_count end desc nulls last,
    l.created_at desc
  limit 21 offset (greatest(p_page, 1) - 1) * 20;
$$;
