// Buyer price offers, in a live (P3-07) and outside one (ADR 0021):
//   { action: "make", offerId, liveId, itemId, amountMillimes }   (buyer)
//   { action: "makeDirect", offerId, itemId, amountMillimes,
//     expectedPriceMillimes }                    (buyer, outside a live)
//   { action: "answer", offerId, answer: "accept" | "reject" | "counter"
//     | "withdraw", counterMillimes? }                             (either side)
// Rules (range, one open offer, 24 hours, live on air, stock) live in SQL.
// An accepted offer holds one piece at the agreed price, like Buy now.
import { adminClient, callerId, corsHeaders, json } from "../_shared/http.ts";
import { publishItemToLives } from "../_shared/live_events.ts";
import { callRule } from "../_shared/rpc.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const userId = await callerId(req, admin);
  if (!userId) return json({ error: "unauthorized" }, 401);

  const body = await req.json();
  switch (body.action) {
    case "make": {
      const { offerId, liveId, itemId, amountMillimes } = body;
      if (!offerId || !liveId || !itemId || !Number.isInteger(amountMillimes)) {
        return json({ error: "badRequest" }, 400);
      }
      return callRule(admin, "make_offer", {
        p_id: offerId,
        p_buyer_id: userId,
        p_live_id: liveId,
        p_item_id: itemId,
        p_amount: amountMillimes,
      });
    }
    case "makeDirect": {
      const { offerId, itemId, amountMillimes, expectedPriceMillimes } = body;
      if (!offerId || !itemId || !Number.isInteger(amountMillimes) ||
        !Number.isInteger(expectedPriceMillimes)) {
        return json({ error: "badRequest" }, 400);
      }
      return callRule(admin, "make_direct_offer", {
        p_id: offerId,
        p_buyer_id: userId,
        p_item_id: itemId,
        p_amount: amountMillimes,
        p_expected_price: expectedPriceMillimes,
      });
    }
    case "answer": {
      const { offerId, answer, counterMillimes } = body;
      if (!offerId || !["accept", "reject", "counter", "withdraw"].includes(answer)) {
        return json({ error: "badRequest" }, 400);
      }
      return callRule(admin, "answer_offer", {
        p_offer_id: offerId,
        p_user_id: userId,
        p_action: answer,
        p_counter: answer === "counter" ? counterMillimes ?? null : null,
      }, async (data) => {
        const offer = data as {
          live_id: string | null;
          status: string;
          seller_id: string;
          item_id: string;
        };
        if (offer.live_id === null && offer.status === "accepted") {
          await publishItemToLives(admin, offer.seller_id, offer.item_id);
        }
      });
    }
    default:
      return json({ error: "badRequest" }, 400);
  }
});
