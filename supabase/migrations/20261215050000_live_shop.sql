-- P1-06: live shop. Products can be imported while the live runs (added at
-- the end of the order); the seller unpins through the live-pin function.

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
  -- Adding is allowed while scheduled or live; any other change only while
  -- scheduled.
  if not (v_live.status = 'scheduled'
          or (tg_op = 'INSERT' and v_live.status = 'live')) then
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
  if tg_op = 'INSERT' and new.position is null then
    select coalesce(max(position), 0) + 1 into new.position
    from public.live_items where live_id = new.live_id;
  end if;
  return coalesce(new, old);
end;
$$;

create or replace function public.unpin_item(p_live_id uuid, p_seller_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_live public.lives;
begin
  select * into v_live from public.lives where id = p_live_id;
  if not found then perform public.rule_error('notFound'); end if;
  if v_live.seller_id <> p_seller_id then perform public.rule_error('notOwner'); end if;
  update public.lives set pinned_item_id = null where id = p_live_id;
end;
$$;
revoke execute on function public.unpin_item(uuid, uuid) from public, anon, authenticated;
grant execute on function public.unpin_item(uuid, uuid) to service_role;
