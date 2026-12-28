// Seller discount codes (P3-07). One endpoint, four actions:
//   { action: "create", couponId, code, kind: "percent" | "amount", value,
//     minSubtotal, maxUses, oncePerBuyer, followersOnly, returningOnly,
//     days }                                                     (seller)
//   { action: "setActive", couponId, active }                     (seller)
//   { action: "preview", orderId, code }                          (buyer)
//   { action: "previewDirect", itemId, code }   (buyer, outside a live)
// Every condition is checked in SQL; checkout applies the code again
// (order-checkout), so the preview only informs the buyer.
import { adminClient, callerId, corsHeaders, json } from "../_shared/http.ts";
import { callRule } from "../_shared/rpc.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const userId = await callerId(req, admin);
  if (!userId) return json({ error: "unauthorized" }, 401);

  const body = await req.json();
  switch (body.action) {
    case "create": {
      if (!body.couponId) return json({ error: "badRequest" }, 400);
      return callRule(admin, "create_coupon", {
        p_id: body.couponId,
        p_seller_id: userId,
        p_code: body.code,
        p_kind: body.kind,
        p_value: body.value,
        p_min_subtotal: body.minSubtotal ?? 0,
        p_max_uses: body.maxUses ?? null,
        p_once_per_buyer: body.oncePerBuyer ?? true,
        p_followers_only: body.followersOnly ?? false,
        p_returning_only: body.returningOnly ?? false,
        p_days: body.days,
      });
    }
    case "setActive": {
      if (!body.couponId) return json({ error: "badRequest" }, 400);
      return callRule(admin, "set_coupon_active", {
        p_id: body.couponId,
        p_seller_id: userId,
        p_active: body.active === true,
      });
    }
    case "preview": {
      if (!body.orderId) return json({ error: "badRequest" }, 400);
      return callRule(admin, "preview_coupon", {
        p_buyer_id: userId,
        p_order_id: body.orderId,
        p_code: body.code ?? "",
      });
    }
    case "previewDirect": {
      if (!body.itemId) return json({ error: "badRequest" }, 400);
      return callRule(admin, "preview_coupon_direct", {
        p_buyer_id: userId,
        p_item_id: body.itemId,
        p_code: body.code ?? "",
      });
    }
    default:
      return json({ error: "badRequest" }, 400);
  }
});
