// Mints a LiveKit room token. The seller gets publish rights only when the
// live has at least one fully checked item (FE-20). Secrets: LIVEKIT_API_KEY,
// LIVEKIT_API_SECRET (function secrets only, never in the app).
import { AccessToken } from "npm:livekit-server-sdk@2";
import { adminClient, callerId, corsHeaders, isFullyChecked, json, rule } from "../_shared/http.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const userId = await callerId(req, admin);
  if (!userId) return json({ error: "unauthorized" }, 401);

  const { liveId } = await req.json();
  const { data: live } = await admin.from("lives").select("id, seller_id, status").eq("id", liveId).single();
  if (!live) return rule("notFound", 404);

  const isSeller = live.seller_id === userId;
  if (isSeller) {
    const { data: checks } = await admin.from("live_items").select("*").eq("live_id", liveId);
    if (!(checks ?? []).some(isFullyChecked)) return rule("noCheckedItem");
  } else if (live.status !== "live") {
    return rule("liveNotOn");
  }

  const token = new AccessToken(
    Deno.env.get("LIVEKIT_API_KEY")!,
    Deno.env.get("LIVEKIT_API_SECRET")!,
    { identity: userId, ttl: "2h" },
  );
  token.addGrant({
    room: liveId,
    roomJoin: true,
    canPublish: isSeller,
    canPublishData: true,
    canSubscribe: true,
  });
  return json({ token: await token.toJwt(), url: Deno.env.get("LIVEKIT_URL") });
});
