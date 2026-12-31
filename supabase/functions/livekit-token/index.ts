// Mints a LiveKit room token. Only the live's seller gets publish rights, and
// only while the account is a seller (ADR 0022: a buyer never goes live). No
// item check since scope 18.2. Secrets: LIVEKIT_API_KEY,
// LIVEKIT_API_SECRET (function secrets only, never in the app).
// { liveId, role: "control" } is the seller's second phone (P4-04): its own
// identity, so it never replaces the camera phone, no publishing, and hidden
// from viewers and from the viewer count.
import { AccessToken } from "npm:livekit-server-sdk@2";
import { adminClient, callerId, corsHeaders, json, rule } from "../_shared/http.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const userId = await callerId(req, admin);
  if (!userId) return json({ error: "unauthorized" }, 401);

  const { liveId, role } = await req.json();
  const { data: live } = await admin.from("lives").select("id, seller_id, status").eq("id", liveId).single();
  if (!live) return rule("notFound", 404);

  const isSeller = live.seller_id === userId;
  if (isSeller) {
    const { data: profile } = await admin.from("profiles").select("is_seller").eq("id", userId)
      .single();
    if (!profile?.is_seller) return rule("notOwner", 403);
  }
  if (!isSeller && live.status !== "live") {
    return rule("liveNotOn");
  }
  const control = role === "control";
  if (control && !isSeller) return rule("notOwner", 403);

  const token = new AccessToken(
    Deno.env.get("LIVEKIT_API_KEY")!,
    Deno.env.get("LIVEKIT_API_SECRET")!,
    { identity: control ? `${userId}:control` : userId, ttl: "2h" },
  );
  token.addGrant({
    room: liveId,
    roomJoin: true,
    canPublish: isSeller && !control,
    canPublishData: true,
    canSubscribe: true,
    hidden: control,
  });
  return json({ token: await token.toJwt(), url: Deno.env.get("LIVEKIT_URL") });
});
