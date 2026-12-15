-- P1-08: live chat and reactions (scope 2.12, 3.4).
-- Comments and seller messages are typed by people; sale events (purchases,
-- bids, auction wins) are written by triggers, so they can't be faked.

create type public.chat_kind as enum ('comment', 'seller', 'purchase', 'bid', 'auction_won');

create table public.live_messages (
  -- From the phone for comments, so a retry is stored once (FE-15).
  id uuid primary key default gen_random_uuid(),
  live_id uuid not null references public.lives (id) on delete cascade,
  author_id uuid not null references public.profiles (id) on delete cascade,
  kind public.chat_kind not null default 'comment',
  body text not null default '' check (char_length(body) <= 200),
  item_id uuid references public.items (id) on delete set null,
  amount_millimes integer check (amount_millimes is null or amount_millimes > 0),
  created_at timestamptz not null default now()
);

create index live_messages_live_time on public.live_messages (live_id, created_at desc);

alter table public.lives
  add column pinned_message_id uuid references public.live_messages (id) on delete set null;

-- Reaction totals live apart from `lives`, so a burst of hearts does not
-- lock the live's row.
create table public.live_reaction_totals (
  live_id uuid primary key references public.lives (id) on delete cascade,
  total bigint not null default 0
);

alter table public.live_messages enable row level security;
alter table public.live_reaction_totals enable row level security;

create policy "chat readable" on public.live_messages
  for select to authenticated using (true);
create policy "own comments insert" on public.live_messages
  for insert to authenticated
  with check (author_id = auth.uid() and kind in ('comment', 'seller'));
create policy "reaction totals readable" on public.live_reaction_totals
  for select to authenticated using (true);

-- A direct insert is a comment: the live must be on, the text 1 to 200
-- characters once trimmed, and the kind comes from who writes. Inserts from
-- the sale triggers below (one level deeper) are events and pass as written.
create or replace function public.check_chat_message()
returns trigger
language plpgsql
as $$
declare
  v_live public.lives;
begin
  if pg_trigger_depth() > 1 then
    return new;
  end if;
  select * into v_live from public.lives where id = new.live_id;
  if not found then perform public.rule_error('notFound'); end if;
  if v_live.status::text <> 'live' then perform public.rule_error('liveNotOn'); end if;
  new.body := btrim(new.body);
  if char_length(new.body) not between 1 and 200 then
    perform public.rule_error('invalidComment');
  end if;
  new.kind := case when new.author_id = v_live.seller_id then 'seller' else 'comment' end;
  new.item_id := null;
  new.amount_millimes := null;
  new.created_at := now();
  return new;
end;
$$;

create trigger live_messages_check
  before insert on public.live_messages
  for each row execute function public.check_chat_message();

-- Sale events.
create or replace function public.chat_purchase_event()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.live_messages (live_id, author_id, kind, item_id, amount_millimes, created_at)
  values (
    new.live_id, new.buyer_id,
    case when new.auction_id is null then 'purchase' else 'auction_won' end::public.chat_kind,
    new.item_id,
    case when new.auction_id is null then null else new.price_millimes end,
    new.created_at
  );
  return new;
end;
$$;

create trigger purchases_chat_event
  after insert on public.purchases
  for each row execute function public.chat_purchase_event();

create or replace function public.chat_bid_event()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.live_messages (live_id, author_id, kind, item_id, amount_millimes, created_at)
  select a.live_id, new.bidder_id, 'bid', a.item_id, new.amount_millimes, new.created_at
  from public.auctions a where a.id = new.auction_id;
  return new;
end;
$$;

create trigger bids_chat_event
  after insert on public.bids
  for each row execute function public.chat_bid_event();

-- What the app reads: each line with its author's name and product code.
create view public.live_chat_lines
with (security_invoker = true) as
select m.id, m.live_id, m.author_id, p.display_name as author_name, m.kind, m.body,
       m.item_id, i.code as item_code, m.amount_millimes, m.created_at
from public.live_messages m
join public.profiles p on p.id = m.author_id
left join public.items i on i.id = m.item_id;

grant select on public.live_chat_lines to authenticated;

-- The seller pins a comment or a seller message; null unpins.
create or replace function public.pin_message(p_live_id uuid, p_message_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_live public.lives;
  v_message public.live_messages;
begin
  select * into v_live from public.lives where id = p_live_id for update;
  if not found then perform public.rule_error('notFound'); end if;
  if v_live.seller_id <> auth.uid() then perform public.rule_error('notOwner'); end if;
  if p_message_id is not null then
    select * into v_message from public.live_messages
    where id = p_message_id and live_id = p_live_id;
    if not found then perform public.rule_error('notFound'); end if;
    if v_message.kind not in ('comment', 'seller') then
      perform public.rule_error('notPinnableMessage');
    end if;
  end if;
  update public.lives set pinned_message_id = p_message_id where id = p_live_id;
end;
$$;

-- Adds 1 to 20 reactions while the live is on (the app batches taps) and
-- returns the new total. Each reaction itself travels over the data channel.
create or replace function public.add_reactions(p_live_id uuid, p_count integer)
returns bigint
language plpgsql
security definer
set search_path = public
as $$
declare
  v_total bigint;
begin
  if auth.uid() is null then perform public.rule_error('notOwner'); end if;
  if not exists (select 1 from public.lives where id = p_live_id and status::text = 'live') then
    perform public.rule_error('liveNotOn');
  end if;
  insert into public.live_reaction_totals as t (live_id, total)
  values (p_live_id, least(greatest(p_count, 1), 20))
  on conflict (live_id) do update set total = t.total + excluded.total
  returning total into v_total;
  return v_total;
end;
$$;

revoke all on function public.pin_message(uuid, uuid) from public, anon;
revoke all on function public.add_reactions(uuid, integer) from public, anon;
grant execute on function public.pin_message(uuid, uuid) to authenticated;
grant execute on function public.add_reactions(uuid, integer) to authenticated;
