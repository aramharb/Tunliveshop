// Audience tools in a live (P3-10). One endpoint:
//   { action: "hide", messageId, hidden }                    (seller)
//   { action: "mute", liveId, userId, minutes: 0|5|15|60 }    (seller)
//   { action: "addWord" | "removeWord", word }                (seller)
//   { action: "verifiedOnly", liveId, on }                    (seller)
//   { action: "startPoll", pollId, liveId, question, options } (seller)
//   { action: "closePoll", pollId }                           (seller)
//   { action: "vote", pollId, option }                        (viewer)
// Every rule (owner, ranges, one open poll, live on air) lives in SQL.
import { adminClient, callerId, corsHeaders, json } from "../_shared/http.ts";
import { callRule } from "../_shared/rpc.ts";

const isString = (v: unknown): v is string => typeof v === "string" && v.length > 0;

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const userId = await callerId(req, admin);
  if (!userId) return json({ error: "unauthorized" }, 401);

  const body = await req.json();
  const bad = () => json({ error: "badRequest" }, 400);
  switch (body.action) {
    case "hide":
      if (!isString(body.messageId) || typeof body.hidden !== "boolean") return bad();
      return callRule(admin, "hide_message", {
        p_user_id: userId,
        p_message_id: body.messageId,
        p_hidden: body.hidden,
      });
    case "mute":
      if (!isString(body.liveId) || !isString(body.userId) || !Number.isInteger(body.minutes)) {
        return bad();
      }
      return callRule(admin, "mute_viewer", {
        p_user_id: userId,
        p_live_id: body.liveId,
        p_target: body.userId,
        p_minutes: body.minutes,
      });
    case "addWord":
    case "removeWord":
      if (!isString(body.word)) return bad();
      return callRule(admin, body.action === "addWord" ? "add_blocked_word" : "remove_blocked_word", {
        p_user_id: userId,
        p_word: body.word,
      });
    case "verifiedOnly":
      if (!isString(body.liveId) || typeof body.on !== "boolean") return bad();
      return callRule(admin, "set_verified_only", {
        p_user_id: userId,
        p_live_id: body.liveId,
        p_on: body.on,
      });
    case "startPoll":
      if (
        !isString(body.pollId) || !isString(body.liveId) || typeof body.question !== "string" ||
        !Array.isArray(body.options) || !body.options.every((o: unknown) => typeof o === "string")
      ) {
        return bad();
      }
      return callRule(admin, "start_poll", {
        p_id: body.pollId,
        p_user_id: userId,
        p_live_id: body.liveId,
        p_question: body.question,
        p_options: body.options,
      });
    case "closePoll":
      if (!isString(body.pollId)) return bad();
      return callRule(admin, "close_poll", { p_user_id: userId, p_poll_id: body.pollId });
    case "vote":
      if (!isString(body.pollId) || !Number.isInteger(body.option)) return bad();
      return callRule(admin, "vote_poll", {
        p_user_id: userId,
        p_poll_id: body.pollId,
        p_option: body.option,
      });
    default:
      return bad();
  }
});
