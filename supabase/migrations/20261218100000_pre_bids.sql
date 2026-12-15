-- P4-02: pre-bidding on upcoming auctions (scope 2.9, 3.7). The seller turns
-- pre-bidding on for an auction product of a live; buyers leave the most
-- they will pay before its auction starts. When the seller starts that
-- auction, the pre-bids become automatic bids (P4-01), so the best pre-bid
-- is the opening bid. Only the bidder reads their pre-bid; the seller sees
-- how many people pre-bid, never their amounts.

alter table public.live_items add column pre_bidding boolean not null default false;

create table public.pre_bids (
  live_id uuid not null,
  item_id uuid not null,
  bidder_id uuid not null references public.profiles (id) on delete cascade,
  max_millimes integer not null check (max_millimes between 1 and 100000000),
  -- Equal maxes: the one left first wins. Raising a max counts as new.
  seq bigint generated always as identity,
  created_at timestamptz not null default now(),
  primary key (live_id, item_id, bidder_id),
  foreign key (live_id, item_id) references public.live_items (live_id, item_id)
    on delete cascade
);
alter table public.pre_bids enable row level security;
create policy "pre bid own read" on public.pre_bids
  for select to authenticated using (bidder_id = auth.uid());
revoke insert, update, delete on public.pre_bids from anon, authenticated;

-- The seller writes live_items directly (RLS). Pre-bidding only goes on for
-- an auction product; turning it off drops that product's pre-bids.
create function public.live_items_pre_bidding()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.pre_bidding and not old.pre_bidding and not exists (
    select 1 from items where id = new.item_id and selling_method = 'auction')
  then
    perform rule_error('notForSale');
  end if;
  if old.pre_bidding and not new.pre_bidding then
    delete from pre_bids where live_id = new.live_id and item_id = new.item_id;
  end if;
  return new;
end;
$$;
create trigger live_items_pre_bidding
  before update of pre_bidding on public.live_items
  for each row execute function public.live_items_pre_bidding();

-- Sets or raises a pre-bid. Refused with preBiddingOff when the seller did
-- not open it, auctionRunning once the product's auction started, bidTooLow
-- under the product price, invalidAutoBid above 100 000 DT, plus the usual
-- buyer checks (P3-10, P3-12).
create function public.place_pre_bid(
  p_live_id uuid, p_item_id uuid, p_bidder_id uuid, p_max integer
)
returns public.pre_bids
language plpgsql
security definer
set search_path = public
as $$
declare
  v_live public.lives;
  v_item public.items;
  v_on boolean;
  v_result public.pre_bids;
begin
  select * into v_live from lives where id = p_live_id;
  if not found then perform rule_error('notFound'); end if;
  if v_live.status = 'ended' then perform rule_error('liveNotOn'); end if;
  select pre_bidding into v_on from live_items
  where live_id = p_live_id and item_id = p_item_id;
  if not found then perform rule_error('notFound'); end if;
  if not v_on then perform rule_error('preBiddingOff'); end if;
  select * into v_item from items where id = p_item_id;
  if v_item.selling_method <> 'auction' or v_item.status <> 'active' or v_item.stock <= 0
     or p_bidder_id = v_live.seller_id then
    perform rule_error('notForSale');
  end if;
  if exists (select 1 from auctions where live_id = p_live_id and item_id = p_item_id) then
    perform rule_error('auctionRunning');
  end if;
  if p_max is null or p_max <= 0 or p_max > 100000000 then
    perform rule_error('invalidAutoBid');
  end if;
  if p_max < v_item.price_millimes then perform rule_error('bidTooLow'); end if;
  perform take_rate(p_bidder_id, 'pre_bid', 10, 60);
  perform check_buyer_allowed(p_live_id, p_bidder_id);
  perform check_reservation(p_bidder_id);
  insert into pre_bids (live_id, item_id, bidder_id, max_millimes)
  values (p_live_id, p_item_id, p_bidder_id, p_max)
  on conflict (live_id, item_id, bidder_id) do update set
    max_millimes = excluded.max_millimes, seq = default, created_at = now()
  returning * into v_result;
  return v_result;
end;
$$;
revoke execute on function public.place_pre_bid(uuid, uuid, uuid, integer) from public, anon, authenticated;
grant execute on function public.place_pre_bid(uuid, uuid, uuid, integer) to service_role;

create function public.cancel_pre_bid(p_live_id uuid, p_item_id uuid, p_bidder_id uuid)
returns void
language sql
security definer
set search_path = public
as $$
  delete from public.pre_bids
  where live_id = p_live_id and item_id = p_item_id and bidder_id = p_bidder_id;
$$;
revoke execute on function public.cancel_pre_bid(uuid, uuid, uuid) from public, anon, authenticated;
grant execute on function public.cancel_pre_bid(uuid, uuid, uuid) to service_role;

-- How many people pre-bid on each product of the seller's own live.
create function public.pre_bid_counts(p_live_id uuid)
returns table (item_id uuid, bidders integer)
language sql
stable
security definer
set search_path = public
as $$
  select p.item_id, count(*)::integer
  from public.pre_bids p
  join public.lives l on l.id = p.live_id
  where p.live_id = p_live_id and l.seller_id = auth.uid()
  group by p.item_id;
$$;
revoke execute on function public.pre_bid_counts(uuid) from public, anon;
grant execute on function public.pre_bid_counts(uuid) to authenticated, service_role;

-- Same checks as before (P1-07); then the pre-bids that reach the start
-- price become automatic bids in the order they were left, and answer at
-- once: the best pre-bid is the opening bid.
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

  insert into public.auto_bids (auction_id, bidder_id, max_millimes)
  select v_result.id, p.bidder_id, p.max_millimes
  from public.pre_bids p
  where p.live_id = p_live_id and p.item_id = p_item_id
    and p.max_millimes >= p_start_price and p.bidder_id <> p_seller_id
  order by p.seq;
  delete from public.pre_bids where live_id = p_live_id and item_id = p_item_id;
  return public.resolve_auto_bids(v_result.id);
end;
$$;
