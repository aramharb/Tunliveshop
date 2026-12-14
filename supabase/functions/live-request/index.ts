// Buyer sends "N7eb nechri". Idempotent on the client UUID (FE-15).
import { adminClient, callerId, corsHeaders, json, rule } from "../_shared/http.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const buyerId = await callerId(req, admin);
  if (!buyerId) return json({ error: "unauthorized" }, 401);

  const { id, liveId, itemId, note } = await req.json();
  if (!id || !liveId || !itemId) return json({ error: "badRequest" }, 400);

  const { data: live } = await admin.from("lives").select("id, seller_id, status").eq("id", liveId).single();
  if (!live) return rule("notFound", 404);
  if (live.status !== "live") return rule("liveNotOn");

  const { data: item } = await admin.from("items").select("id, seller_id").eq("id", itemId).single();
  if (!item || item.seller_id !== live.seller_id) return rule("notFound", 404);

  const { error } = await admin.from("live_requests").upsert(
    { id, live_id: liveId, item_id: itemId, buyer_id: buyerId, note: note ?? null },
    { onConflict: "id", ignoreDuplicates: true },
  );
  if (error) return json({ error: "unknown" }, 500);
  // The seller's app also gets it live over the LiveKit data channel
  // (topic `request.new`); this row is the source of truth after a reconnect.
  return json({ ok: true });
});
