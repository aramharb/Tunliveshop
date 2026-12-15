// Seller confirms an order the buyer sent (P1-12, scope 11 step 3).
import { adminClient, callerId, corsHeaders, json } from "../_shared/http.ts";
import { callRule } from "../_shared/rpc.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const sellerId = await callerId(req, admin);
  if (!sellerId) return json({ error: "unauthorized" }, 401);

  const { orderId } = await req.json();
  if (!orderId) return json({ error: "badRequest" }, 400);
  return callRule(admin, "confirm_order", { p_order_id: orderId, p_seller_id: sellerId });
});
