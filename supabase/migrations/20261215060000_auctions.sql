-- P1-07: live auctions. Bids and deadlines are decided here with the
-- database clock (scope 4.3); Edge Function `auction` calls these functions.

create type public.auction_mode as enum ('standard', 'sudden_death');
create type public.auction_status as enum ('running', 'sold', 'unsold');

create table public.auctions (
  id uuid primary key default gen_random_uuid(),
  live_id uuid not null references public.lives (id) on delete cascade,
  item_id uuid not null references public.items (id) on delete cascade,
  seller_id uuid not null references public.profiles (id) on delete cascade,
  start_price_millimes integer not null check (start_price_millimes > 0),
  min_increment_millimes integer not null check (min_increment_millimes > 0),
  mode public.auction_mode not null,
  started_at timestamptz not null default now(),
  ends_at timestamptz not null,
  status public.auction_status not null default 'running',
  highest_bid_millimes integer,
  highest_bidder_id uuid references public.profiles (id),
  bidder_count integer not null default 0,
  winner_purchase_id uuid,
  check (ends_at > started_at)
);
-- One running auction per live (scope 2.9).
create unique index auctions_one_running
  on public.auctions (live_id) where status = 'running';
create index auctions_live_idx on public.auctions (live_id, started_at desc);

-- id is the client UUID, so a retried bid is stored once (FE-15). Kept as
-- the bid history (scope 4.3).
create table public.bids (
  id uuid primary key,
  auction_id uuid not null references public.auctions (id) on delete cascade,
  bidder_id uuid not null references public.profiles (id) on delete cascade,
  amount_millimes integer not null check (amount_millimes > 0),
  created_at timestamptz not null default now()
);
create index bids_auction_idx on public.bids (auction_id, amount_millimes desc);

alter table public.purchases
  add column auction_id uuid references public.auctions (id);
-- An auction win is not a place in the Buy Now line.
drop index public.purchases_one_per_buyer;
create unique index purchases_one_per_buyer
  on public.purchases (live_id, item_id, buyer_id)
  where status <> 'released' and auction_id is null;

alter table public.auctions enable row level security;
alter table public.bids enable row level security;
create policy "auctions readable" on public.auctions
  for select to authenticated using (true);
create policy "bids readable" on public.bids
  for select to authenticated using (true);
-- No write policies: writes only through the functions below.

create or replace function public.start_auction(
  p_live_id uuid,
  p_item_id uuid,
  p_seller_id uuid,
  p_start_price integer,
  p_increment integer,
  p_duration_seconds integer,
  p_mode public.auction_mode
)
returns public.auctions
language plpgsql
security definer
set search_path = public
as $$
declare
  v_live public.lives;
  v_item public.items;
  v_result public.auctions;
begin
  select * into v_live from public.lives where id = p_live_id for update;
  if not found then perform public.rule_error('notFound'); end if;
  if v_live.seller_id <> p_seller_id then perform public.rule_error('notOwner'); end if;
  if v_live.status <> 'live' then perform public.rule_error('liveNotOn'); end if;
  select * into v_item from public.items where id = p_item_id;
  if not found or v_item.seller_id <> p_seller_id then perform public.rule_error('notFound'); end if;
  if v_item.selling_method <> 'auction' or v_item.status <> 'active' or v_item.stock <= 0 then
    perform public.rule_error('notForSale');
  end if;
  if exists (select 1 from public.auctions where live_id = p_live_id and status = 'running') then
    perform public.rule_error('auctionRunning');
  end if;
  if p_start_price <= 0 or p_increment <= 0
     or p_duration_seconds < 10 or p_duration_seconds > 600 then
    perform public.rule_error('invalidAuction');
  end if;
  insert into public.auctions
    (live_id, item_id, seller_id, start_price_millimes, min_increment_millimes, mode, ends_at)
  values
    (p_live_id, p_item_id, p_seller_id, p_start_price, p_increment, p_mode,
     now() + make_interval(secs => p_duration_seconds))
  returning * into v_result;
  -- The auctioned product goes on show.
  update public.lives set pinned_item_id = p_item_id where id = p_live_id;
  return v_result;
end;
$$;

create or replace function public.place_bid(
  p_id uuid,
  p_auction_id uuid,
  p_bidder_id uuid,
  p_amount integer
)
returns public.auctions
language plpgsql
security definer
set search_path = public
as $$
declare
  v_auction public.auctions;
  v_min integer;
  v_new_bidder boolean;
begin
  -- The row lock orders bids: two bids never both win.
  select * into v_auction from public.auctions where id = p_auction_id for update;
  if not found then perform public.rule_error('notFound'); end if;
  if exists (select 1 from public.bids where id = p_id) then return v_auction; end if;
  if v_auction.status <> 'running' or now() >= v_auction.ends_at then
    perform public.rule_error('auctionOver');
  end if;
  if p_bidder_id = v_auction.seller_id then perform public.rule_error('notForSale'); end if;
  if p_bidder_id = v_auction.highest_bidder_id then perform public.rule_error('alreadyHighest'); end if;
  v_min := case when v_auction.highest_bid_millimes is null
                then v_auction.start_price_millimes
                else v_auction.highest_bid_millimes + v_auction.min_increment_millimes end;
  if p_amount < v_min then perform public.rule_error('bidTooLow'); end if;

  v_new_bidder := not exists (
    select 1 from public.bids where auction_id = p_auction_id and bidder_id = p_bidder_id);
  insert into public.bids (id, auction_id, bidder_id, amount_millimes)
  values (p_id, p_auction_id, p_bidder_id, p_amount);
  update public.auctions set
    highest_bid_millimes = p_amount,
    highest_bidder_id = p_bidder_id,
    bidder_count = bidder_count + case when v_new_bidder then 1 else 0 end,
    -- Standard mode: a bid in the last 10 s moves the end to 10 s after it.
    ends_at = case
      when mode = 'standard' and ends_at - now() < interval '10 seconds'
      then now() + interval '10 seconds'
      else ends_at end
  where id = p_auction_id
  returning * into v_auction;
  return v_auction;
end;
$$;

-- Anyone in the live may ask; only the database clock decides.
create or replace function public.close_auction(p_auction_id uuid)
returns public.auctions
language plpgsql
security definer
set search_path = public
as $$
declare
  v_auction public.auctions;
  v_item public.items;
  v_purchase_id uuid;
  v_position integer;
begin
  select * into v_auction from public.auctions where id = p_auction_id for update;
  if not found then perform public.rule_error('notFound'); end if;
  if v_auction.status <> 'running' then return v_auction; end if;
  if now() < v_auction.ends_at then perform public.rule_error('auctionNotOver'); end if;

  select * into v_item from public.items where id = v_auction.item_id for update;
  if v_auction.highest_bidder_id is null or v_item.stock <= 0 then
    update public.auctions set status = 'unsold' where id = p_auction_id
    returning * into v_auction;
    return v_auction;
  end if;

  select coalesce(max(position), 0) + 1 into v_position
  from public.purchases where live_id = v_auction.live_id and item_id = v_auction.item_id;
  v_purchase_id := gen_random_uuid();
  insert into public.purchases
    (id, live_id, item_id, buyer_id, seller_id, price_millimes, position, status, auction_id)
  values
    (v_purchase_id, v_auction.live_id, v_auction.item_id, v_auction.highest_bidder_id,
     v_auction.seller_id, v_auction.highest_bid_millimes, v_position, 'reserved', p_auction_id);
  -- Status first, so the item guard below sees no running auction.
  update public.auctions set status = 'sold', winner_purchase_id = v_purchase_id
  where id = p_auction_id
  returning * into v_auction;
  update public.items set stock = stock - 1 where id = v_auction.item_id;
  return v_auction;
end;
$$;

revoke execute on function public.start_auction(uuid, uuid, uuid, integer, integer, integer, public.auction_mode) from public, anon, authenticated;
revoke execute on function public.place_bid(uuid, uuid, uuid, integer) from public, anon, authenticated;
revoke execute on function public.close_auction(uuid) from public, anon;
grant execute on function public.start_auction(uuid, uuid, uuid, integer, integer, integer, public.auction_mode) to service_role;
grant execute on function public.place_bid(uuid, uuid, uuid, integer) to service_role;
grant execute on function public.close_auction(uuid) to authenticated, service_role;

-- No price, quantity or method change while a product is auctioned.
create or replace function public.guard_item_in_auction()
returns trigger
language plpgsql
as $$
begin
  if (new.price_millimes, new.stock, new.selling_method, new.status)
       is distinct from (old.price_millimes, old.stock, old.selling_method, old.status)
     and exists (select 1 from public.auctions
                 where item_id = old.id and status = 'running')
  then
    perform public.rule_error('auctionRunning');
  end if;
  return new;
end;
$$;

create trigger items_auction_guard
  before update on public.items
  for each row execute function public.guard_item_in_auction();
