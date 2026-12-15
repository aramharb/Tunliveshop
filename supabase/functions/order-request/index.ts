// Buyer side of a request on an order (P2-06, scope 3.11): open one (cancel
// the order or a product before shipment, or report a problem after
// delivery), withdraw it while unanswered, or escalate a refusal to a
// dispute the owner handles by hand.
import { adminClient, callerId, corsHeaders, json } from "../_shared/http.ts";
import { callRule } from "../_shared/rpc.ts";

const kinds = new Set(["cancel_order", "cancel_line", "report"]);

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const buyerId = await callerId(req, admin);
  if (!buyerId) return json({ error: "unauthorized" }, 401);

  const body = await req.json();
  const { action, requestId } = body;
  if (typeof requestId !== "string") return json({ error: "badRequest" }, 400);
  switch (action) {
    case "open": {
      const { orderId, kind, reason, purchaseId, details, photoUrls, wantsReturn } = body;
      if (
        typeof orderId !== "string" || !kinds.has(kind) || typeof reason !== "string" ||
        typeof details !== "string" ||
        (photoUrls != null && (!Array.isArray(photoUrls) ||
          photoUrls.some((p: unknown) => typeof p !== "string")))
      ) {
        return json({ error: "badRequest" }, 400);
      }
      return callRule(admin, "open_order_request", {
        p_request_id: requestId,
        p_order_id: orderId,
        p_buyer_id: buyerId,
        p_kind: kind,
        p_reason: reason,
        p_purchase_id: purchaseId ?? null,
        p_details: details,
        p_photo_urls: photoUrls ?? [],
        p_wants_return: wantsReturn === true,
      });
    }
    case "withdraw":
      return callRule(admin, "withdraw_order_request", {
        p_request_id: requestId,
        p_buyer_id: buyerId,
      });
    case "escalate":
      return callRule(admin, "escalate_order_request", {
        p_request_id: requestId,
        p_buyer_id: buyerId,
      });
    default:
      return json({ error: "badRequest" }, 400);
  }
});
