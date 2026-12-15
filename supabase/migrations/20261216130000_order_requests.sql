-- P2-06: buyer requests on an order (scope 3.11, 2.15). The buyer asks to
-- cancel the order or one product before shipment, or reports a problem
-- after delivery (damaged, missing, incorrect, not as described) with photos
-- and may ask to send it back. The seller accepts or refuses with a reason; a
-- refused buyer can escalate to a dispute, which the owner handles by hand
-- (section 18.2). Refunds are agreed and paid outside the app, then recorded.
create type public.order_request_kind as enum ('cancel_order', 'cancel_line', 'report');
create type public.order_request_reason as enum (
  'changed_mind', 'mistake', 'too_slow',
  'damaged', 'missing', 'incorrect', 'not_as_described',
  'other'
);
create type public.order_request_status as enum (
  'pending', 'accepted', 'refused', 'disputed', 'resolved', 'withdrawn'
);

-- Days after delivery during which a buyer may report a problem or ask for a
-- return; 0 = no returns. Each shop sets it (default 7, to confirm with the
-- owner against Tunisian consumer law).
alter table public.shops
  add column return_window_days integer not null default 7
    check (return_window_days between 0 and 30);

create table public.order_requests (
  id uuid primary key,
  order_id uuid not null references public.orders (id) on delete cascade,
  buyer_id uuid not null references public.profiles (id),
  seller_id uuid not null references public.profiles (id),
  kind public.order_request_kind not null,
  reason public.order_request_reason not null,
  purchase_id uuid references public.purchases (id),
  details text not null check (char_length(btrim(details)) between 3 and 500),
  photo_urls text[] not null default '{}' check (cardinality(photo_urls) <= 5),
  wants_return boolean not null default false,
  status public.order_request_status not null default 'pending',
  seller_note text check (char_length(seller_note) <= 300),
  refund_millimes integer check (refund_millimes >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  updated_by uuid references public.profiles (id),
  check (kind = 'cancel_line' or purchase_id is null or kind = 'report'),
  check (kind <> 'cancel_line' or purchase_id is not null)
);
-- One request in progress per order.
create unique index order_requests_one_open on public.order_requests (order_id)
  where status in ('pending', 'accepted', 'disputed');
create index order_requests_seller on public.order_requests (seller_id, status);
alter table public.order_requests enable row level security;
create policy order_requests_read on public.order_requests for select to authenticated
  using (buyer_id = auth.uid() or seller_id = auth.uid());
revoke all on public.order_requests from anon;
revoke insert, update, delete on public.order_requests from authenticated;
grant select on public.order_requests to authenticated;

-- Buyer and seller talk about a request.
create table public.order_request_messages (
  id bigint generated always as identity primary key,
  request_id uuid not null references public.order_requests (id) on delete cascade,
  author_id uuid not null references public.profiles (id),
  body text not null check (char_length(btrim(body)) between 1 and 500),
  created_at timestamptz not null default now()
);
create index order_request_messages_request on public.order_request_messages (request_id, id);
alter table public.order_request_messages enable row level security;
create policy order_request_messages_read on public.order_request_messages
  for select to authenticated
  using (exists (
    select 1 from public.order_requests r
    where r.id = request_id and (r.buyer_id = auth.uid() or r.seller_id = auth.uid())
  ));
create policy order_request_messages_write on public.order_request_messages
  for insert to authenticated
  with check (
    author_id = auth.uid()
    and exists (
      select 1 from public.order_requests r
      where r.id = request_id
        and (r.buyer_id = auth.uid() or r.seller_id = auth.uid())
        and r.status <> 'withdrawn'
    )
  );
revoke all on public.order_request_messages from anon;
revoke update, delete on public.order_request_messages from authenticated;
grant select, insert on public.order_request_messages to authenticated;

-- Which reasons fit which kind.
create or replace function public.request_reason_fits(
  p_kind public.order_request_kind,
  p_reason public.order_request_reason
)
returns boolean
language sql
immutable
as $$
  select case p_kind
    when 'report' then p_reason in ('damaged', 'missing', 'incorrect', 'not_as_described', 'other')
    else p_reason in ('changed_mind', 'mistake', 'too_slow', 'other')
  end
$$;

-- The buyer opens a request. p_request_id comes from the app, so a retry
-- returns the same request.
create or replace function public.open_order_request(
  p_request_id uuid,
  p_order_id uuid,
  p_buyer_id uuid,
  p_kind public.order_request_kind,
  p_reason public.order_request_reason,
  p_purchase_id uuid,
  p_details text,
  p_photo_urls text[],
  p_wants_return boolean
)
returns public.order_requests
language plpgsql
security definer
set search_path = public
as $$
declare
  v_order public.orders;
  v_request public.order_requests;
  v_window integer;
  v_details text := btrim(coalesce(p_details, ''));
begin
  select * into v_request from public.order_requests where id = p_request_id;
  if found then
    if v_request.buyer_id <> p_buyer_id then perform public.rule_error('notFound'); end if;
    return v_request;
  end if;
  select * into v_order from public.orders where id = p_order_id for update;
  if not found or v_order.buyer_id <> p_buyer_id then perform public.rule_error('notFound'); end if;
  if char_length(v_details) not between 3 and 500
     or not public.request_reason_fits(p_kind, p_reason) then
    perform public.rule_error('invalidReason');
  end if;
  if cardinality(coalesce(p_photo_urls, '{}')) > 5 then
    perform public.rule_error('invalidRequest');
  end if;
  if exists (
    select 1 from public.order_requests
    where order_id = p_order_id and status in ('pending', 'accepted', 'disputed')
  ) then
    perform public.rule_error('requestOpen');
  end if;

  if p_kind = 'cancel_order' then
    if v_order.status not in ('open', 'awaiting_seller', 'confirmed', 'preparing', 'ready') then
      perform public.rule_error('wrongOrderStatus');
    end if;
  elsif p_kind = 'cancel_line' then
    if v_order.status not in ('open', 'awaiting_seller', 'confirmed') then
      perform public.rule_error('wrongOrderStatus');
    end if;
    if not exists (
      select 1 from public.purchases
      where id = p_purchase_id and order_id = p_order_id and status = 'reserved'
    ) then
      perform public.rule_error('notFound');
    end if;
    if (select count(*) from public.purchases
        where order_id = p_order_id and status = 'reserved') < 2 then
      perform public.rule_error('lastLine');
    end if;
  else
    if v_order.status not in ('delivered', 'completed') then
      perform public.rule_error('wrongOrderStatus');
    end if;
    select return_window_days into v_window from public.shops where seller_id = v_order.seller_id;
    if coalesce(v_window, 7) = 0
       or v_order.delivered_at + make_interval(days => coalesce(v_window, 7)) < now() then
      perform public.rule_error('returnWindowClosed');
    end if;
    if p_purchase_id is not null and not exists (
      select 1 from public.purchases where id = p_purchase_id and order_id = p_order_id
    ) then
      perform public.rule_error('notFound');
    end if;
  end if;

  insert into public.order_requests (
    id, order_id, buyer_id, seller_id, kind, reason, purchase_id, details,
    photo_urls, wants_return, updated_by
  ) values (
    p_request_id, p_order_id, p_buyer_id, v_order.seller_id, p_kind, p_reason,
    p_purchase_id, v_details, coalesce(p_photo_urls, '{}'),
    p_kind = 'report' and coalesce(p_wants_return, false), p_buyer_id
  )
  returning * into v_request;
  return v_request;
end;
$$;

-- The buyer takes back a request the seller has not answered.
create or replace function public.withdraw_order_request(p_request_id uuid, p_buyer_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_request public.order_requests;
begin
  select * into v_request from public.order_requests where id = p_request_id for update;
  if not found or v_request.buyer_id <> p_buyer_id then perform public.rule_error('notFound'); end if;
  if v_request.status <> 'pending' then perform public.rule_error('wrongOrderStatus'); end if;
  update public.order_requests
  set status = 'withdrawn', updated_at = now(), updated_by = p_buyer_id
  where id = p_request_id;
end;
$$;

-- The seller answers. A refusal needs a reason. An accepted cancellation is
-- carried out at once (the products go to the next buyer in line or back to
-- stock) and the request is resolved; an accepted report waits for the
-- refund to be recorded, and a return puts the order on its way back.
create or replace function public.answer_order_request(
  p_request_id uuid,
  p_seller_id uuid,
  p_accept boolean,
  p_note text
)
returns public.order_requests
language plpgsql
security definer
set search_path = public
as $$
declare
  v_request public.order_requests;
  v_note text := nullif(btrim(coalesce(p_note, '')), '');
  v_status public.order_status;
begin
  select * into v_request from public.order_requests where id = p_request_id for update;
  if not found then perform public.rule_error('notFound'); end if;
  if v_request.seller_id <> p_seller_id then perform public.rule_error('notOwner'); end if;
  if v_request.status <> 'pending' then perform public.rule_error('wrongOrderStatus'); end if;
  if char_length(coalesce(v_note, '')) > 300
     or (not p_accept and char_length(coalesce(v_note, '')) < 3) then
    perform public.rule_error('invalidReason');
  end if;

  if not p_accept then
    update public.order_requests
    set status = 'refused', seller_note = v_note, updated_at = now(), updated_by = p_seller_id
    where id = p_request_id returning * into v_request;
    return v_request;
  end if;

  if v_request.kind = 'cancel_order' then
    perform public.cancel_order(
      v_request.order_id, p_seller_id, left('Talab el client: ' || v_request.details, 300)
    );
  elsif v_request.kind = 'cancel_line' then
    perform public.cancel_order_line(
      v_request.order_id, v_request.purchase_id, p_seller_id,
      left('Talab el client: ' || v_request.details, 300)
    );
  elsif v_request.wants_return then
    select status into v_status from public.orders where id = v_request.order_id for update;
    if v_status in ('delivered', 'completed') then
      perform set_config('fripi.actor', p_seller_id::text, true);
      update public.orders
      set status = 'returning', status_note = left(v_request.details, 300)
      where id = v_request.order_id;
    end if;
  end if;

  update public.order_requests
  set status = case when kind = 'report' then 'accepted' else 'resolved' end::public.order_request_status,
      seller_note = v_note, updated_at = now(), updated_by = p_seller_id
  where id = p_request_id returning * into v_request;
  return v_request;
end;
$$;

-- A refused buyer escalates; the owner looks at it by hand (section 18.2).
create or replace function public.escalate_order_request(p_request_id uuid, p_buyer_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_request public.order_requests;
begin
  select * into v_request from public.order_requests where id = p_request_id for update;
  if not found or v_request.buyer_id <> p_buyer_id then perform public.rule_error('notFound'); end if;
  if v_request.status <> 'refused' then perform public.rule_error('wrongOrderStatus'); end if;
  if exists (
    select 1 from public.order_requests
    where order_id = v_request.order_id and id <> p_request_id
      and status in ('pending', 'accepted', 'disputed')
  ) then
    perform public.rule_error('requestOpen');
  end if;
  update public.order_requests
  set status = 'disputed', updated_at = now(), updated_by = p_buyer_id
  where id = p_request_id;
end;
$$;

-- The seller records the refund agreed and paid outside the app (0 when the
-- problem was solved another way) and closes the request.
create or replace function public.resolve_order_request(
  p_request_id uuid,
  p_seller_id uuid,
  p_refund_millimes integer,
  p_note text
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_request public.order_requests;
  v_total integer;
  v_note text := nullif(btrim(coalesce(p_note, '')), '');
begin
  select * into v_request from public.order_requests where id = p_request_id for update;
  if not found then perform public.rule_error('notFound'); end if;
  if v_request.seller_id <> p_seller_id then perform public.rule_error('notOwner'); end if;
  if v_request.status <> 'accepted' then perform public.rule_error('wrongOrderStatus'); end if;
  select total_millimes into v_total
    from public.order_summaries where id = v_request.order_id;
  if p_refund_millimes is null or p_refund_millimes < 0 or p_refund_millimes > coalesce(v_total, 0) then
    perform public.rule_error('invalidRequest');
  end if;
  if char_length(coalesce(v_note, '')) > 300 then perform public.rule_error('invalidReason'); end if;
  update public.order_requests
  set status = 'resolved', refund_millimes = p_refund_millimes,
      seller_note = coalesce(v_note, seller_note), updated_at = now(), updated_by = p_seller_id
  where id = p_request_id;
end;
$$;

do $$
declare
  f text;
begin
  foreach f in array array[
    'open_order_request(uuid, uuid, uuid, public.order_request_kind, public.order_request_reason, uuid, text, text[], boolean)',
    'withdraw_order_request(uuid, uuid)',
    'answer_order_request(uuid, uuid, boolean, text)',
    'escalate_order_request(uuid, uuid)',
    'resolve_order_request(uuid, uuid, integer, text)'
  ] loop
    execute format('revoke execute on function public.%s from public, anon, authenticated', f);
    execute format('grant execute on function public.%s to service_role', f);
  end loop;
end $$;

do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    alter publication supabase_realtime add table public.order_requests, public.order_request_messages;
  end if;
end $$;
