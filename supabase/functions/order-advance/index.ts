// Seller moves an order one step on (P2-01, scope 11): preparing, ready,
// shipped, out for delivery, delivered (with the cash collected), delivery
// failed or refused (with a reason), returning, returned (with restock).
import { adminClient, callerId, corsHeaders, json } from "../_shared/http.ts";
import { callRule } from "../_shared/rpc.ts";

const steps = new Set([
  "preparing", "ready", "shipped", "out_for_delivery", "delivered",
  "delivery_failed", "refused", "returning", "returned",
]);

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const sellerId = await callerId(req, admin);
  if (!sellerId) return json({ error: "unauthorized" }, 401);

  const { orderId, to, note, cashMillimes, collectedBy, restock } = await req.json();
  if (!orderId || !steps.has(to)) return json({ error: "badRequest" }, 400);
  if (note != null && typeof note !== "string") return json({ error: "badRequest" }, 400);
  if (cashMillimes != null && !Number.isInteger(cashMillimes)) {
    return json({ error: "badRequest" }, 400);
  }
  if (collectedBy != null && collectedBy !== "seller" && collectedBy !== "courier") {
    return json({ error: "badRequest" }, 400);
  }
  return callRule(admin, "advance_order", {
    p_order_id: orderId,
    p_seller_id: sellerId,
    p_to: to,
    p_note: note ?? null,
    p_cash_millimes: cashMillimes ?? null,
    p_collected_by: collectedBy ?? null,
    p_restock: restock === true,
  });
});
