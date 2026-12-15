// The seller's loyalty program (P3-09):
//   { action: "setProgram", ordersNeeded, kind: "percent" | "amount", value,
//     days, active }
// Points and reward codes are written by the database when orders complete;
// the app reads them directly (row-level security), and the seller's
// returning-buyer numbers come from the seller_loyalty_stats() RPC.
import { adminClient, callerId, corsHeaders, json } from "../_shared/http.ts";
import { callRule } from "../_shared/rpc.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const userId = await callerId(req, admin);
  if (!userId) return json({ error: "unauthorized" }, 401);

  const body = await req.json();
  if (body.action !== "setProgram") return json({ error: "badRequest" }, 400);
  return callRule(admin, "set_loyalty_program", {
    p_seller_id: userId,
    p_orders_needed: body.ordersNeeded,
    p_kind: body.kind,
    p_value: body.value,
    p_days: body.days,
    p_active: body.active ?? true,
  });
});
