// Mints a LiveKit room token. Only the live's seller gets publish rights
// (no item check since scope 18.2). Secrets: LIVEKIT_API_KEY,
// LIVEKIT_API_SECRET (function secrets only, never in the app).
import { AccessToken } from "npm:livekit-server-sdk@2";
import { adminClient, callerId, corsHeaders, json, rule } from "../_shared/http.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const userId = await callerId(req, admin);
  if (!userId) return json({ error: "unauthorized" }, 401);

  const { liveId } = await req.json();
  const { data: live } = await admin.from("lives").select("id, seller_id, status").eq("id", liveId).single();
  if (!live) return rule("notFound", 404);

  const isSeller = live.seller_id === userId;
  if (!isSeller && live.status !== "live") {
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
