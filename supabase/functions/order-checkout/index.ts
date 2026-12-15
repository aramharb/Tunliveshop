// Buyer confirms a cash-on-delivery order (P1-11, scope 3.9). The app sends
// only the order and a saved address id; `checkout_order` reads the address
// and the shop's delivery fee on the server and sends the order to the seller.
// An optional discount code is checked and applied there too (P3-07).
import { adminClient, callerId, corsHeaders, json } from "../_shared/http.ts";
import { callRule } from "../_shared/rpc.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const buyerId = await callerId(req, admin);
  if (!buyerId) return json({ error: "unauthorized" }, 401);

  const { orderId, addressId, couponCode } = await req.json();
  if (!orderId || !addressId) return json({ error: "badRequest" }, 400);
  return callRule(admin, "checkout_order", {
    p_order_id: orderId,
    p_buyer_id: buyerId,
    p_address_id: addressId,
    p_coupon_code: couponCode ?? null,
  });
});
