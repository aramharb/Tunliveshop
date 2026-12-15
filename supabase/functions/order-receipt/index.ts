// Buyer confirms the package arrived (P2-01, scope 3.10).
import { adminClient, callerId, corsHeaders, json } from "../_shared/http.ts";
import { callRule } from "../_shared/rpc.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const buyerId = await callerId(req, admin);
  if (!buyerId) return json({ error: "unauthorized" }, 401);

  const { orderId } = await req.json();
  if (!orderId) return json({ error: "badRequest" }, 400);
  return callRule(admin, "confirm_receipt", { p_order_id: orderId, p_buyer_id: buyerId });
});
