// Shared helpers for Edge Functions (Deno). Not deployed until Milestone 4.
import { createClient, type SupabaseClient } from "npm:@supabase/supabase-js@2";

export const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

export function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

/** Stable error codes; the app maps them to Arabizi text (RuleCode). */
export type RuleCode =
  | "notPinnable"
  | "soldOut"
  | "notForSale"
  | "notOwner"
  | "notFound"
  | "liveNotOn"
  | "invalidUsername"
  | "usernameTaken"
  | "invalidPhone"
  | "invalidName"
  | "missingAddressField"
  | "invalidFee"
  | "itemHasSales"
  | "invalidItem"
  | "invalidLive"
  | "scheduleInPast"
  | "liveNotEditable"
  | "invalidAuction"
  | "auctionRunning"
  | "auctionOver"
  | "auctionNotOver"
  | "bidTooLow"
  | "alreadyHighest"
  | "invalidComment"
  | "notPinnableMessage"
  | "orderNotOpen"
  | "emptyOrder"
  | "wrongOrderStatus"
  | "invalidReason"
  | "invalidCash"
  | "lastLine"
  | "invalidShipment"
  | "requestOpen"
  | "returnWindowClosed"
  | "invalidRequest"
  | "alreadySeller"
  | "applicationOpen"
  | "limitReached"
  | "alreadyReviewed"
  | "invalidReview"
  | "blocked"
  | "invalidMessage"
  | "invalidFlashSale"
  | "flashSaleRunning"
  | "invalidCoupon"
  | "couponCodeTaken"
  | "couponNotValid"
  | "couponMinimum"
  | "couponUsedUp"
  | "couponFollowersOnly"
  | "invalidOffer"
  | "offerClosed"
  | "offerAlreadyOpen"
  | "couponReturningOnly"
  | "invalidLoyalty"
  | "muted"
  | "blockedWord"
  | "invalidBlockedWord"
  | "invalidMute"
  | "verifiedBuyersOnly"
  | "invalidPoll"
  | "pollOpen"
  | "pollClosed"
  | "reservationLimit"
  | "accountRestricted"
  | "tooManyRequests"
  | "invalidAppeal"
  | "appealOpen"
  | "invalidAutoBid"
  | "preBiddingOff"
  | "accountFrozen"
  | "priceChanged"
  | "alreadyOrdered"
  | "buyerItemLimit"
  | "notAdmin"
  | "sellerClosed"
  | "alreadyReported";

/** Every code, kept in step with `RuleCode` in lib/core/result.dart. */
export const ruleCodes: ReadonlySet<RuleCode> = new Set<RuleCode>([
  "notPinnable",
  "soldOut",
  "notForSale",
  "notOwner",
  "notFound",
  "liveNotOn",
  "invalidUsername",
  "usernameTaken",
  "invalidPhone",
  "invalidName",
  "missingAddressField",
  "invalidFee",
  "itemHasSales",
  "invalidItem",
  "invalidLive",
  "scheduleInPast",
  "liveNotEditable",
  "invalidAuction",
  "auctionRunning",
  "auctionOver",
  "auctionNotOver",
  "bidTooLow",
  "alreadyHighest",
  "invalidComment",
  "notPinnableMessage",
  "orderNotOpen",
  "emptyOrder",
  "wrongOrderStatus",
  "invalidReason",
  "invalidCash",
  "lastLine",
  "invalidShipment",
  "requestOpen",
  "returnWindowClosed",
  "invalidRequest",
  "alreadySeller",
  "applicationOpen",
  "limitReached",
  "alreadyReviewed",
  "invalidReview",
  "blocked",
  "invalidMessage",
  "invalidFlashSale",
  "flashSaleRunning",
  "invalidCoupon",
  "couponCodeTaken",
  "couponNotValid",
  "couponMinimum",
  "couponUsedUp",
  "couponFollowersOnly",
  "invalidOffer",
  "offerClosed",
  "offerAlreadyOpen",
  "couponReturningOnly",
  "invalidLoyalty",
  "muted",
  "blockedWord",
  "invalidBlockedWord",
  "invalidMute",
  "verifiedBuyersOnly",
  "invalidPoll",
  "pollOpen",
  "pollClosed",
  "reservationLimit",
  "accountRestricted",
  "tooManyRequests",
  "invalidAppeal",
  "appealOpen",
  "invalidAutoBid",
  "preBiddingOff",
  "accountFrozen",
  "priceChanged",
  "alreadyOrdered",
  "buyerItemLimit",
  "notAdmin",
  "sellerClosed",
  "alreadyReported",
]);

export function rule(code: RuleCode, status = 409): Response {
  return json({ error: code }, status);
}

/** Service-role client. The key exists only in function secrets. */
export function adminClient(): SupabaseClient {
  return createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    { auth: { persistSession: false } },
  );
}

/** The signed-in caller, or null. */
export async function callerId(req: Request, admin: SupabaseClient): Promise<string | null> {
  const token = req.headers.get("Authorization")?.replace("Bearer ", "");
  if (!token) return null;
  const { data, error } = await admin.auth.getUser(token);
  return error ? null : data.user.id;
}
