// Tells everyone in a live's LiveKit room what changed (P1-09, scope 4.2).
// Each event carries the whole new value and the server time `at`, so phones
// can apply it twice or late without harm; after a dropped connection they
// read `live_snapshot()` again. Topics and payloads match LiveEventCodec in
// lib/features/live/domain/live_sync.dart. The room name is the live id.
import { DataPacket_Kind, RoomServiceClient } from "npm:livekit-server-sdk@2";
import type { SupabaseClient } from "npm:@supabase/supabase-js@2";

let rooms: RoomServiceClient | null = null;

function roomService(): RoomServiceClient {
  rooms ??= new RoomServiceClient(
    Deno.env.get("LIVEKIT_URL")!,
    Deno.env.get("LIVEKIT_API_KEY")!,
    Deno.env.get("LIVEKIT_API_SECRET")!,
  );
  return rooms;
}

export async function publish(
  liveId: string,
  topic: string,
  payload: Record<string, unknown>,
): Promise<void> {
  const data = new TextEncoder().encode(
    JSON.stringify({ at: new Date().toISOString(), ...payload }),
  );
  await roomService().sendData(liveId, data, DataPacket_Kind.RELIABLE, { topic });
}

export async function publishPinned(admin: SupabaseClient, liveId: string): Promise<void> {
  const { data } = await admin.from("lives").select("pinned_item_id").eq("id", liveId).single();
  await publish(liveId, "item.pinned", { itemId: data?.pinned_item_id ?? null });
}

export async function publishItem(
  admin: SupabaseClient,
  liveId: string,
  itemId: string,
): Promise<void> {
  const { data } = await admin.from("items").select("price_millimes, stock").eq("id", itemId).single();
  if (!data) return;
  await publish(liveId, "item.updated", {
    itemId,
    priceMillimes: data.price_millimes,
    stock: data.stock,
  });
}

/** A sale outside a live: the seller's lives on air show the new stock. */
export async function publishItemToLives(
  admin: SupabaseClient,
  sellerId: string,
  itemId: string,
): Promise<void> {
  const { data } = await admin.from("lives").select("id")
    .eq("seller_id", sellerId).eq("status", "live");
  for (const live of data ?? []) await publishItem(admin, live.id, itemId);
}

/** The line of buyers of one product (up to 3), each as its own event. */
export async function publishPurchasesOf(
  admin: SupabaseClient,
  liveId: string,
  itemId: string,
): Promise<void> {
  const { data } = await admin.from("purchases").select("*")
    .eq("live_id", liveId).eq("item_id", itemId);
  for (const p of data ?? []) {
    await publish(liveId, "purchase.state", {
      id: p.id,
      liveId: p.live_id,
      itemId: p.item_id,
      buyerId: p.buyer_id,
      sellerId: p.seller_id,
      priceMillimes: p.price_millimes,
      position: p.position,
      status: p.status,
      createdAt: p.created_at,
      auctionId: p.auction_id,
    });
  }
}

export async function publishAuction(admin: SupabaseClient, auctionId: string): Promise<void> {
  const { data: a } = await admin.from("auctions").select("*").eq("id", auctionId).single();
  if (!a) return;
  await publish(a.live_id, "auction.state", {
    id: a.id,
    liveId: a.live_id,
    itemId: a.item_id,
    sellerId: a.seller_id,
    startPriceMillimes: a.start_price_millimes,
    minIncrementMillimes: a.min_increment_millimes,
    mode: a.mode === "sudden_death" ? "suddenDeath" : "standard",
    startedAt: a.started_at,
    endsAt: a.ends_at,
    status: a.status,
    highestBidMillimes: a.highest_bid_millimes,
    highestBidderId: a.highest_bidder_id,
    bidderCount: a.bidder_count,
    winnerPurchaseId: a.winner_purchase_id,
  });
}

export async function publishViewers(liveId: string, count: number): Promise<void> {
  await publish(liveId, "live.viewers", { count });
}
