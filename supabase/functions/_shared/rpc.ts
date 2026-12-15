// Calls a database function and maps its rule errors (raised with SQLSTATE
// P0001 and the code as message) to the app's RuleCode.
import type { SupabaseClient } from "npm:@supabase/supabase-js@2";
import { json, rule, ruleCodes, type RuleCode } from "./http.ts";

// [after] runs once the rule passed, for example to tell the live's room
// (P1-09). Its failure never turns a passed rule into an error.
export async function callRule(
  admin: SupabaseClient,
  fn: string,
  args: Record<string, unknown>,
  after?: (data: unknown) => Promise<void>,
): Promise<Response> {
  const { data, error } = await admin.rpc(fn, args);
  if (!error) {
    if (after) {
      try {
        await after(data);
      } catch (e) {
        console.error("after rule", fn, e);
      }
    }
    return json({ ok: true, data });
  }
  if (error.code === "P0001" && ruleCodes.has(error.message as RuleCode)) {
    return rule(error.message as RuleCode);
  }
  return json({ error: "unknown" }, 500);
}
