// Seller pins a product: needs a code, a price and a quantity (FE-31).
import { adminClient, callerId, corsHeaders, json } from "../_shared/http.ts";
import { callRule } from "../_shared/rpc.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const sellerId = await callerId(req, admin);
  if (!sellerId) return json({ error: "unauthorized" }, 401);

  const { liveId, itemId } = await req.json();
  if (!liveId || !itemId) return json({ error: "badRequest" }, 400);
  return callRule(admin, "pin_item", {
    p_live_id: liveId,
    p_item_id: itemId,
    p_seller_id: sellerId,
  });
});
