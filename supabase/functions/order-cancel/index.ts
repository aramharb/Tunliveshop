// Seller cancels an order with a reason (P1-12, scope 2.15). Each product
// goes to the next buyer in line, or back to stock.
import { adminClient, callerId, corsHeaders, json } from "../_shared/http.ts";
import { callRule } from "../_shared/rpc.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const sellerId = await callerId(req, admin);
  if (!sellerId) return json({ error: "unauthorized" }, 401);

  const { orderId, reason } = await req.json();
  if (!orderId || typeof reason !== "string") return json({ error: "badRequest" }, 400);
  return callRule(admin, "cancel_order", {
    p_order_id: orderId,
    p_seller_id: sellerId,
    p_reason: reason,
  });
});
