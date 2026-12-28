// "Echri taw" outside a live (ADR 0021). Holds the piece and sends the order
// in one transaction (`buy_direct`); idempotent on `id`, made when the
// confirm page opens. The prices the buyer saw come along: if they went up,
// the answer is `priceChanged` and nothing is held.
import { adminClient, callerId, corsHeaders, json } from "../_shared/http.ts";
import { publishItemToLives } from "../_shared/live_events.ts";
import { callRule } from "../_shared/rpc.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const buyerId = await callerId(req, admin);
  if (!buyerId) return json({ error: "unauthorized" }, 401);

  const { id, itemId, addressId, expectedPriceMillimes, expectedTotalMillimes, couponCode } =
    await req.json();
  if (!id || !itemId || !addressId || !Number.isInteger(expectedPriceMillimes) ||
    !Number.isInteger(expectedTotalMillimes)) {
    return json({ error: "badRequest" }, 400);
  }
  return callRule(admin, "buy_direct", {
    p_id: id,
    p_buyer_id: buyerId,
    p_item_id: itemId,
    p_address_id: addressId,
    p_expected_price: expectedPriceMillimes,
    p_expected_total: expectedTotalMillimes,
    p_coupon_code: couponCode ?? null,
  }, async (order) => {
    await publishItemToLives(admin, (order as { seller_id: string }).seller_id, itemId);
  });
});
