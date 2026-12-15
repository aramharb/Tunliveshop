-- P1-09: the whole state of a live in one read, for a phone that joins or
-- comes back after a dropped connection (scope 4.2). Keys match LiveState
-- and LiveEventCodec in lib/features/live/domain/live_sync.dart. Runs with
-- the caller's rights: every part is already readable by signed-in users.
create or replace function public.live_snapshot(p_live_id uuid)
returns jsonb
language sql
stable
set search_path = public
as $$
  select jsonb_build_object(
    'liveId', l.id,
    'asOf', now(),
    'pinnedItemId', l.pinned_item_id,
    'viewerCount', l.viewer_count,
    'items', coalesce((
      select jsonb_object_agg(i.id, jsonb_build_object(
        'priceMillimes', i.price_millimes, 'stock', i.stock))
      from public.items i
      where i.seller_id = l.seller_id and i.status::text = 'active'
    ), '{}'::jsonb),
    'auction', (
      select jsonb_build_object(
        'id', a.id, 'liveId', a.live_id, 'itemId', a.item_id, 'sellerId', a.seller_id,
        'startPriceMillimes', a.start_price_millimes,
        'minIncrementMillimes', a.min_increment_millimes,
        'mode', case when a.mode = 'sudden_death' then 'suddenDeath' else 'standard' end,
        'startedAt', a.started_at, 'endsAt', a.ends_at, 'status', a.status,
        'highestBidMillimes', a.highest_bid_millimes, 'highestBidderId', a.highest_bidder_id,
        'bidderCount', a.bidder_count, 'winnerPurchaseId', a.winner_purchase_id)
      from public.auctions a
      where a.live_id = l.id
      order by (a.status = 'running') desc, a.started_at desc
      limit 1
    ),
    'purchases', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', p.id, 'liveId', p.live_id, 'itemId', p.item_id, 'buyerId', p.buyer_id,
        'sellerId', p.seller_id, 'priceMillimes', p.price_millimes,
        'position', p.position, 'status', p.status, 'createdAt', p.created_at,
        'auctionId', p.auction_id) order by p.created_at)
      from public.purchases p
      where p.live_id = l.id
    ), '[]'::jsonb),
    'chat', coalesce((
      select jsonb_agg(c.line order by c.created_at)
      from (
        select m.created_at, jsonb_build_object(
          'id', m.id, 'liveId', m.live_id, 'authorId', m.author_id,
          'authorName', m.author_name,
          'kind', case when m.kind = 'auction_won' then 'auctionWon' else m.kind::text end,
          'body', m.body, 'itemId', m.item_id, 'itemCode', m.item_code,
          'amountMillimes', m.amount_millimes, 'createdAt', m.created_at) as line
        from public.live_chat_lines m
        where m.live_id = l.id
        order by m.created_at desc
        limit 100
      ) c
    ), '[]'::jsonb),
    'pinnedMessageId', l.pinned_message_id,
    'reactionCount', coalesce(
      (select t.total from public.live_reaction_totals t where t.live_id = l.id), 0)
  )
  from public.lives l
  where l.id = p_live_id;
$$;

revoke all on function public.live_snapshot(uuid) from public, anon;
grant execute on function public.live_snapshot(uuid) to authenticated;
