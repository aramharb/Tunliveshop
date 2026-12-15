// Flash sales in a live (P3-06). One endpoint, two actions:
//   { action: "start", saleId, liveId, itemId, kind: "percent" | "amount",
//     value, quantity, minutes }
//   { action: "end", saleId }
// Rules (one sale at a time, price, sale pieces, deadline) live in SQL. Buy
// Now takes the sale price by itself while the sale runs (buy_now).
import { adminClient, callerId, corsHeaders, json } from "../_shared/http.ts";
import { callRule } from "../_shared/rpc.ts";
import { publishPinned } from "../_shared/live_events.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const userId = await callerId(req, admin);
  if (!userId) return json({ error: "unauthorized" }, 401);

  const body = await req.json();
  switch (body.action) {
    case "start": {
      const { saleId, liveId, itemId, kind, value, quantity, minutes } = body;
      if (!saleId || !liveId || !itemId) return json({ error: "badRequest" }, 400);
      return callRule(admin, "start_flash_sale", {
        p_id: saleId,
        p_seller_id: userId,
        p_live_id: liveId,
        p_item_id: itemId,
        p_kind: kind,
        p_value: value,
        p_quantity: quantity,
        p_minutes: minutes,
      }, () => publishPinned(admin, liveId));
    }
    case "end": {
      if (!body.saleId) return json({ error: "badRequest" }, 400);
      return callRule(admin, "end_flash_sale", {
        p_id: body.saleId,
        p_seller_id: userId,
      });
    }
    default:
      return json({ error: "badRequest" }, 400);
  }
});
