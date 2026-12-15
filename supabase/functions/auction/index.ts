// Live auctions (P1-07, P4-01, P4-02). One endpoint, seven actions:
//   { action: "start", liveId, itemId, startPrice, increment, durationSeconds, mode }
//   { action: "bid", bidId, auctionId, amount }
//   { action: "close", auctionId }
//   { action: "autoBid", auctionId, max }      (automatic bid up to max)
//   { action: "cancelAutoBid", auctionId }
//   { action: "preBid", liveId, itemId, max }  (pre-bid before the auction)
//   { action: "cancelPreBid", liveId, itemId }
// The seller opens pre-bidding by writing live_items.pre_bidding (RLS).
// Rules (who may start, minimum bid, 10 s extension, winner reservation) live
// in SQL; the database clock decides the deadline.
import { adminClient, callerId, corsHeaders, json } from "../_shared/http.ts";
import { callRule } from "../_shared/rpc.ts";
import {
  publishAuction,
  publishItem,
  publishPinned,
  publishPurchasesOf,
} from "../_shared/live_events.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const userId = await callerId(req, admin);
  if (!userId) return json({ error: "unauthorized" }, 401);

  const body = await req.json();
  switch (body.action) {
    case "start": {
      const { liveId, itemId, startPrice, increment, durationSeconds, mode } = body;
      if (!liveId || !itemId) return json({ error: "badRequest" }, 400);
      return callRule(admin, "start_auction", {
        p_live_id: liveId,
        p_item_id: itemId,
        p_seller_id: userId,
        p_start_price: startPrice,
        p_increment: increment,
        p_duration_seconds: durationSeconds,
        p_mode: mode === "suddenDeath" ? "sudden_death" : "standard",
      }, async (data) => {
        await publishAuction(admin, (data as { id: string }).id);
        await publishPinned(admin, liveId);
      });
    }
    case "bid": {
      const { bidId, auctionId, amount } = body;
      if (!bidId || !auctionId) return json({ error: "badRequest" }, 400);
      return callRule(admin, "place_bid", {
        p_id: bidId,
        p_auction_id: auctionId,
        p_bidder_id: userId,
        p_amount: amount,
      }, () => publishAuction(admin, auctionId));
    }
    case "autoBid": {
      const { auctionId, max } = body;
      if (!auctionId) return json({ error: "badRequest" }, 400);
      return callRule(admin, "set_auto_bid", {
        p_auction_id: auctionId,
        p_bidder_id: userId,
        p_max: max,
      }, () => publishAuction(admin, auctionId));
    }
    case "cancelAutoBid": {
      if (!body.auctionId) return json({ error: "badRequest" }, 400);
      return callRule(admin, "cancel_auto_bid", {
        p_auction_id: body.auctionId,
        p_bidder_id: userId,
      });
    }
    case "preBid": {
      const { liveId, itemId, max } = body;
      if (!liveId || !itemId) return json({ error: "badRequest" }, 400);
      return callRule(admin, "place_pre_bid", {
        p_live_id: liveId,
        p_item_id: itemId,
        p_bidder_id: userId,
        p_max: max,
      });
    }
    case "cancelPreBid": {
      const { liveId, itemId } = body;
      if (!liveId || !itemId) return json({ error: "badRequest" }, 400);
      return callRule(admin, "cancel_pre_bid", {
        p_live_id: liveId,
        p_item_id: itemId,
        p_bidder_id: userId,
      });
    }
    case "close": {
      if (!body.auctionId) return json({ error: "badRequest" }, 400);
      return callRule(
        admin,
        "close_auction",
        { p_auction_id: body.auctionId },
        async (data) => {
          const a = data as { id: string; live_id: string; item_id: string };
          await publishAuction(admin, a.id);
          await publishPurchasesOf(admin, a.live_id, a.item_id);
          await publishItem(admin, a.live_id, a.item_id);
        },
      );
    }
    default:
      return json({ error: "badRequest" }, 400);
  }
});
