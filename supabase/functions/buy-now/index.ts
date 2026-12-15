// Buyer presses "Echri taw". Atomic reservation in `buy_now` (FE-32);
// idempotent on the client UUID (FE-15).
import { adminClient, callerId, corsHeaders, json } from "../_shared/http.ts";
import { callRule } from "../_shared/rpc.ts";
import { publishItem, publishPurchasesOf } from "../_shared/live_events.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const buyerId = await callerId(req, admin);
  if (!buyerId) return json({ error: "unauthorized" }, 401);

  const { id, liveId, itemId } = await req.json();
  if (!id || !liveId || !itemId) return json({ error: "badRequest" }, 400);
  // Everyone in the room gets the line of buyers and the new quantity over
  // the data channel (P1-09); the rows are the source of truth after a
  // reconnect.
  return callRule(admin, "buy_now", {
    p_id: id,
    p_live_id: liveId,
    p_item_id: itemId,
    p_buyer_id: buyerId,
  }, async () => {
    await publishPurchasesOf(admin, liveId, itemId);
    await publishItem(admin, liveId, itemId);
  });
});
