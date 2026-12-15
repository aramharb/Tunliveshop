// Reviews (P3-05, scope 3.12, 2.19). `submit`: the buyer rates a delivered
// order once (stars 1 to 5, optional detail marks, text, up to 3 photos already
// uploaded). `reply`: the seller answers a review of their shop. Reports go
// straight to the `reports` table under its own row-level security.
import { adminClient, callerId, corsHeaders, json } from "../_shared/http.ts";
import { callRule } from "../_shared/rpc.ts";

const mark = (v: unknown) => v == null || (Number.isInteger(v) && (v as number) >= 1 && (v as number) <= 5);

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const userId = await callerId(req, admin);
  if (!userId) return json({ error: "unauthorized" }, 401);

  const body = await req.json();
  switch (body.action) {
    case "submit": {
      const { reviewId, orderId, stars, quality, communication, packaging, accuracy, text, photoUrls } =
        body;
      if (
        typeof reviewId !== "string" || typeof orderId !== "string" || !Number.isInteger(stars) ||
        ![quality, communication, packaging, accuracy].every(mark) ||
        !(text == null || typeof text === "string") ||
        !(photoUrls == null || (Array.isArray(photoUrls) && photoUrls.every((p) => typeof p === "string")))
      ) {
        return json({ error: "badRequest" }, 400);
      }
      return callRule(admin, "submit_review", {
        p_id: reviewId,
        p_buyer_id: userId,
        p_order_id: orderId,
        p_stars: stars,
        p_quality: quality ?? null,
        p_communication: communication ?? null,
        p_packaging: packaging ?? null,
        p_accuracy: accuracy ?? null,
        p_body: text ?? null,
        p_photo_urls: photoUrls ?? [],
      });
    }
    case "reply": {
      const { reviewId, reply } = body;
      if (typeof reviewId !== "string" || typeof reply !== "string") {
        return json({ error: "badRequest" }, 400);
      }
      return callRule(admin, "reply_review", {
        p_review_id: reviewId,
        p_seller_id: userId,
        p_reply: reply,
      });
    }
    default:
      return json({ error: "badRequest" }, 400);
  }
});
