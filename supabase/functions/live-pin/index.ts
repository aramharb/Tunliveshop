// Seller pins a product (needs a code, a price and a quantity, FE-31), or
// unpins with `itemId: null` (P1-06).
import { adminClient, callerId, corsHeaders, json } from "../_shared/http.ts";
import { callRule } from "../_shared/rpc.ts";
import { publishPinned } from "../_shared/live_events.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const sellerId = await callerId(req, admin);
  if (!sellerId) return json({ error: "unauthorized" }, 401);

  const { liveId, itemId } = await req.json();
  if (!liveId || itemId === undefined) return json({ error: "badRequest" }, 400);
  if (itemId === null) {
    return callRule(
      admin,
      "unpin_item",
      { p_live_id: liveId, p_seller_id: sellerId },
      () => publishPinned(admin, liveId),
    );
  }
  return callRule(admin, "pin_item", {
    p_live_id: liveId,
    p_item_id: itemId,
    p_seller_id: sellerId,
  }, () => publishPinned(admin, liveId));
});
