// Private messages (P3-04, scope 2.20, 3.14). `send`: one message to a buyer
// or seller, optionally pointing at a product or an order between the two.
// `read`: marks a conversation read. Blocks and reports go straight to the
// `blocks` and `reports` tables under their own row-level security.
import { adminClient, callerId, corsHeaders, json } from "../_shared/http.ts";
import { callRule } from "../_shared/rpc.ts";

const optionalId = (v: unknown) => v == null || typeof v === "string";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const userId = await callerId(req, admin);
  if (!userId) return json({ error: "unauthorized" }, 401);

  const body = await req.json();
  switch (body.action) {
    case "send": {
      const { messageId, to, text, itemId, orderId } = body;
      if (
        typeof messageId !== "string" || typeof to !== "string" || typeof text !== "string" ||
        !optionalId(itemId) || !optionalId(orderId)
      ) {
        return json({ error: "badRequest" }, 400);
      }
      return callRule(admin, "send_message", {
        p_id: messageId,
        p_sender: userId,
        p_to: to,
        p_body: text,
        p_item_id: itemId ?? null,
        p_order_id: orderId ?? null,
      });
    }
    case "read": {
      const { conversationId } = body;
      if (typeof conversationId !== "string") return json({ error: "badRequest" }, 400);
      return callRule(admin, "read_conversation", {
        p_user: userId,
        p_conversation: conversationId,
      });
    }
    default:
      return json({ error: "badRequest" }, 400);
  }
});
