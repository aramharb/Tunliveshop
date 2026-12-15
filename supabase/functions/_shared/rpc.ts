// Calls a database function and maps its rule errors (raised with SQLSTATE
// P0001 and the code as message) to the app's RuleCode.
import type { SupabaseClient } from "npm:@supabase/supabase-js@2";
import { json, rule, type RuleCode } from "./http.ts";

const ruleCodes = new Set<RuleCode>([
  "notPinnable",
  "soldOut",
  "notForSale",
  "notOwner",
  "notFound",
  "liveNotOn",
]);

export async function callRule(
  admin: SupabaseClient,
  fn: string,
  args: Record<string, unknown>,
): Promise<Response> {
  const { data, error } = await admin.rpc(fn, args);
  if (!error) return json({ ok: true, data });
  if (error.code === "P0001" && ruleCodes.has(error.message as RuleCode)) {
    return rule(error.message as RuleCode);
  }
  return json({ error: "unknown" }, 500);
}
