// Seller records how an order travels: carrier, tracking number, number of
// packages (P2-03, scope 2.16).
import { adminClient, callerId, corsHeaders, json } from "../_shared/http.ts";
import { callRule } from "../_shared/rpc.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const sellerId = await callerId(req, admin);
  if (!sellerId) return json({ error: "unauthorized" }, 401);

  const { orderId, carrier, trackingNumber, packages } = await req.json();
  if (!orderId || !Number.isInteger(packages)) return json({ error: "badRequest" }, 400);
  for (const v of [carrier, trackingNumber]) {
    if (v != null && typeof v !== "string") return json({ error: "badRequest" }, 400);
  }
  return callRule(admin, "set_shipment", {
    p_order_id: orderId,
    p_seller_id: sellerId,
    p_carrier: carrier ?? null,
    p_tracking: trackingNumber ?? null,
    p_packages: packages,
  });
});
