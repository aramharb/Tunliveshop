// LiveKit calls this on room events. Verifies the signature, then keeps
// `lives.status` and `viewer_count` in step with the real room.
import { WebhookReceiver } from "npm:livekit-server-sdk@2";
import { adminClient, json } from "../_shared/http.ts";

const receiver = new WebhookReceiver(
  Deno.env.get("LIVEKIT_API_KEY")!,
  Deno.env.get("LIVEKIT_API_SECRET")!,
);

Deno.serve(async (req) => {
  let event;
  try {
    event = await receiver.receive(await req.text(), req.headers.get("Authorization") ?? "");
  } catch {
    return json({ error: "badSignature" }, 401);
  }
  const liveId = event.room?.name;
  if (!liveId) return json({ ok: true });
  const admin = adminClient();

  switch (event.event) {
    case "room_finished":
      await admin.from("lives")
        .update({ status: "ended", ended_at: new Date().toISOString(), viewer_count: 0 })
        .eq("id", liveId);
      break;
    case "participant_joined":
    case "participant_left":
      await admin.from("lives")
        .update({ viewer_count: Math.max((event.room?.numParticipants ?? 1) - 1, 0) })
        .eq("id", liveId);
      break;
  }
  return json({ ok: true });
});
