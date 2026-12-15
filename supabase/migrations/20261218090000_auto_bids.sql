-- P4-01: automatic bidding (scope 3.7). A bidder sets the most they will
-- pay; after every bid the automatic bids answer, one increment at a time,
-- up to their max. Only the bidder reads their max. Same steps as
-- autoBidSteps() in lib/features/auctions/domain/auction.dart.

alter table public.bids add column auto boolean not null default false;

create table public.auto_bids (
  auction_id uuid not null references public.auctions (id) on delete cascade,
  bidder_id uuid not null references public.profiles (id) on delete cascade,
  max_millimes integer not null check (max_millimes between 1 and 100000000),
  -- Equal maxes: the one set first wins. Raising a max counts as new.
  seq bigint generated always as identity,
  created_at timestamptz not null default now(),
  primary key (auction_id, bidder_id)
);
alter table public.auto_bids enable row level security;
create policy "auto bid own read" on public.auto_bids
  for select to authenticated using (bidder_id = auth.uid());
revoke insert, update, delete on public.auto_bids from anon, authenticated;

-- Automatic bids are not counted by the bid rate limit; the other checks
-- (blocked, reservation limit) still run on every bid.
create or replace function public.bids_trust()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if not new.auto then
    perform take_rate(new.bidder_id, 'bid', 30, 60);
  end if;
  perform check_reservation(new.bidder_id);
  return new;
end;
$$;

-- Stores a checked bid and moves the auction: price, leader, bidder count
-- and the 10 s extension in standard mode.
create function public.apply_bid(
  p_id uuid, p_auction_id uuid, p_bidder_id uuid, p_amount integer, p_auto boolean
)
returns public.auctions
language plpgsql
security definer
set search_path = public
as $$
declare
  v_new_bidder boolean;
  v_auction public.auctions;
begin
  v_new_bidder := not exists (
    select 1 from public.bids where auction_id = p_auction_id and bidder_id = p_bidder_id);
  insert into public.bids (id, auction_id, bidder_id, amount_millimes, auto)
  values (p_id, p_auction_id, p_bidder_id, p_amount, p_auto);
  update public.auctions set
    highest_bid_millimes = p_amount,
    highest_bidder_id = p_bidder_id,
    bidder_count = bidder_count + case when v_new_bidder then 1 else 0 end,
    ends_at = case
      when mode = 'standard' and ends_at - now() < interval '10 seconds'
      then now() + interval '10 seconds'
      else ends_at end
  where id = p_auction_id
  returning * into v_auction;
  return v_auction;
end;
$$;
revoke execute on function public.apply_bid(uuid, uuid, uuid, integer, boolean)
  from public, anon, authenticated;

-- The automatic bids answer until no other max beats the leader. An
-- automatic bid whose bidder may no longer bid is dropped first.
create function public.resolve_auto_bids(p_auction_id uuid)
returns public.auctions
language plpgsql
security definer
set search_path = public
as $$
declare
  a public.auctions;
  x public.auto_bids;
  c public.auto_bids;
  held public.auto_bids;
  v_next integer;
  v_amount integer;
  v_guard integer := 0;
begin
  select * into a from auctions where id = p_auction_id;
  for x in select * from auto_bids where auction_id = p_auction_id loop
    begin
      perform check_buyer_allowed(a.live_id, x.bidder_id);
      perform check_reservation(x.bidder_id);
    exception when sqlstate 'P0001' then
      delete from auto_bids where auction_id = x.auction_id and bidder_id = x.bidder_id;
    end;
  end loop;

  loop
    v_guard := v_guard + 1;
    exit when v_guard > 100;
    v_next := case when a.highest_bid_millimes is null then a.start_price_millimes
                   else a.highest_bid_millimes + a.min_increment_millimes end;
    select * into c from auto_bids
    where auction_id = p_auction_id
      and bidder_id is distinct from a.highest_bidder_id
      and max_millimes >= v_next
    order by max_millimes desc, seq
    limit 1;
    exit when not found;
    select * into held from auto_bids
    where auction_id = p_auction_id and bidder_id = a.highest_bidder_id;
    if held.bidder_id is null
       or c.max_millimes > held.max_millimes
       or (c.max_millimes = held.max_millimes and c.seq < held.seq) then
      v_amount := case when held.bidder_id is null then v_next
        else greatest(v_next, least(c.max_millimes, held.max_millimes + a.min_increment_millimes)) end;
      a := apply_bid(gen_random_uuid(), p_auction_id, c.bidder_id, v_amount, true);
    elsif c.max_millimes < held.max_millimes then
      perform apply_bid(gen_random_uuid(), p_auction_id, c.bidder_id, c.max_millimes, true);
      a := apply_bid(gen_random_uuid(), p_auction_id, held.bidder_id,
        least(held.max_millimes, c.max_millimes + a.min_increment_millimes), true);
    else
      a := apply_bid(gen_random_uuid(), p_auction_id, held.bidder_id, held.max_millimes, true);
    end if;
    held := null;
  end loop;
  return a;
end;
$$;
revoke execute on function public.resolve_auto_bids(uuid) from public, anon, authenticated;

-- Same checks as before (P1-07), then the automatic bids answer.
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
  perform public.apply_bid(p_id, p_auction_id, p_bidder_id, p_amount, false);
  return public.resolve_auto_bids(p_auction_id);
end;
$$;

-- Sets or raises the bidder's max, then lets the automatic bids answer.
create function public.set_auto_bid(p_auction_id uuid, p_bidder_id uuid, p_max integer)
returns public.auto_bids
language plpgsql
security definer
set search_path = public
as $$
declare
  v_auction public.auctions;
  v_floor integer;
  v_result public.auto_bids;
begin
  select * into v_auction from public.auctions where id = p_auction_id for update;
  if not found then perform public.rule_error('notFound'); end if;
  if v_auction.status <> 'running' or now() >= v_auction.ends_at then
    perform public.rule_error('auctionOver');
  end if;
  if p_bidder_id = v_auction.seller_id then perform public.rule_error('notForSale'); end if;
  if p_max is null or p_max <= 0 or p_max > 100000000 then
    perform public.rule_error('invalidAutoBid');
  end if;
  -- The leader only raises their ceiling above their own price.
  v_floor := case
    when v_auction.highest_bidder_id = p_bidder_id then v_auction.highest_bid_millimes + 1
    when v_auction.highest_bid_millimes is null then v_auction.start_price_millimes
    else v_auction.highest_bid_millimes + v_auction.min_increment_millimes end;
  if p_max < v_floor then perform public.rule_error('bidTooLow'); end if;
  perform public.check_buyer_allowed(v_auction.live_id, p_bidder_id);
  perform public.check_reservation(p_bidder_id);
  insert into public.auto_bids (auction_id, bidder_id, max_millimes)
  values (p_auction_id, p_bidder_id, p_max)
  on conflict (auction_id, bidder_id) do update set max_millimes = excluded.max_millimes,
    seq = default;
  perform public.resolve_auto_bids(p_auction_id);
  select * into v_result from public.auto_bids
  where auction_id = p_auction_id and bidder_id = p_bidder_id;
  return v_result;
end;
$$;
revoke execute on function public.set_auto_bid(uuid, uuid, integer) from public, anon, authenticated;
grant execute on function public.set_auto_bid(uuid, uuid, integer) to service_role;

create function public.cancel_auto_bid(p_auction_id uuid, p_bidder_id uuid)
returns void
language sql
security definer
set search_path = public
as $$
  delete from public.auto_bids where auction_id = p_auction_id and bidder_id = p_bidder_id;
$$;
revoke execute on function public.cancel_auto_bid(uuid, uuid) from public, anon, authenticated;
grant execute on function public.cancel_auto_bid(uuid, uuid) to service_role;
