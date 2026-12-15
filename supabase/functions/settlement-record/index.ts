// Seller records the cash a delivery company handed over for some orders
// (P2-03, scope 2.16 "record external cash settlements").
import { adminClient, callerId, corsHeaders, json } from "../_shared/http.ts";
import { callRule } from "../_shared/rpc.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const sellerId = await callerId(req, admin);
  if (!sellerId) return json({ error: "unauthorized" }, 401);

  const { orderIds, reference } = await req.json();
  if (!Array.isArray(orderIds) || orderIds.length === 0 || orderIds.length > 500 ||
      !orderIds.every((id) => typeof id === "string")) {
    return json({ error: "badRequest" }, 400);
  }
  if (reference != null && typeof reference !== "string") return json({ error: "badRequest" }, 400);
  return callRule(admin, "record_settlement", {
    p_seller_id: sellerId,
    p_order_ids: orderIds,
    p_reference: reference ?? null,
  });
});
