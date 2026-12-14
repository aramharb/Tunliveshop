// Returns a presigned PUT URL for one item photo in Cloudflare R2.
// TODO(M4): sign with R2_ACCESS_KEY_ID / R2_SECRET_ACCESS_KEY once the bucket
// exists; limit to image/jpeg or image/webp and about 300 KB (FE-24).
import { corsHeaders, json } from "../_shared/http.ts";

Deno.serve((req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  return json({ error: "notImplemented" }, 501);
});
