// Seller side of a request on an order (P2-06, scope 2.15): accept or refuse
// with a reason, then record the refund agreed and paid outside the app.
import { adminClient, callerId, corsHeaders, json } from "../_shared/http.ts";
import { callRule } from "../_shared/rpc.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const sellerId = await callerId(req, admin);
  if (!sellerId) return json({ error: "unauthorized" }, 401);

  const { action, requestId, accept, note, refundMillimes } = await req.json();
  if (typeof requestId !== "string" || (note != null && typeof note !== "string")) {
    return json({ error: "badRequest" }, 400);
  }
  if (action === "answer" && typeof accept === "boolean") {
    return callRule(admin, "answer_order_request", {
      p_request_id: requestId,
      p_seller_id: sellerId,
      p_accept: accept,
      p_note: note ?? null,
    });
  }
  if (action === "resolve" && Number.isInteger(refundMillimes)) {
    return callRule(admin, "resolve_order_request", {
      p_request_id: requestId,
      p_seller_id: sellerId,
      p_refund_millimes: refundMillimes,
      p_note: note ?? null,
    });
  }
  return json({ error: "badRequest" }, 400);
});
