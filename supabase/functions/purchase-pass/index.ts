// Seller passes a buyer who did not confirm to the next one in line.
import { adminClient, callerId, corsHeaders, json } from "../_shared/http.ts";
import { callRule } from "../_shared/rpc.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const sellerId = await callerId(req, admin);
  if (!sellerId) return json({ error: "unauthorized" }, 401);

  const { purchaseId } = await req.json();
  if (!purchaseId) return json({ error: "badRequest" }, 400);
  return callRule(admin, "pass_to_next", {
    p_purchase_id: purchaseId,
    p_seller_id: sellerId,
  });
});
