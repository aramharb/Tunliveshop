// Seller accepts, holds or rejects a request. Accepting creates a COD order.
import { adminClient, callerId, corsHeaders, json, rule } from "../_shared/http.ts";

const allowed = new Set(["accepted", "held", "rejected"]);

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const sellerId = await callerId(req, admin);
  if (!sellerId) return json({ error: "unauthorized" }, 401);

  const { requestId, status } = await req.json();
  if (!requestId || !allowed.has(status)) return json({ error: "badRequest" }, 400);

  const { data: request } = await admin
    .from("live_requests")
    .select("id, status, buyer_id, item_id, live_id, lives(seller_id), items(price_millimes)")
    .eq("id", requestId)
    .single();
  if (!request) return rule("notFound", 404);
  // deno-lint-ignore no-explicit-any
  const r = request as any;
  if (r.lives.seller_id !== sellerId) return rule("notOwner", 403);

  // Closed requests and repeats are no-ops, like the request itself.
  if (r.status === "accepted" || r.status === "rejected" || r.status === status) {
    return json({ ok: true });
  }

  const { error } = await admin
    .from("live_requests")
    .update({ status, decided_at: new Date().toISOString() })
    .eq("id", requestId)
    .in("status", ["pending", "held"]);
  if (error) return json({ error: "unknown" }, 500);

  if (status === "accepted") {
    const { error: orderError } = await admin.from("orders").upsert(
      {
        request_id: requestId,
        buyer_id: r.buyer_id,
        seller_id: sellerId,
        item_id: r.item_id,
        price_millimes: r.items.price_millimes,
        payment: "cod",
      },
      { onConflict: "request_id", ignoreDuplicates: true },
    );
    if (orderError) return json({ error: "unknown" }, 500);
  }
  return json({ ok: true });
});
