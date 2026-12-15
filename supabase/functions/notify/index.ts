// Sends one FCM push per new `notifications` row (P2-10), called by a database
// webhook on insert. It will read the user's `device_tokens`, send the push and set
// `notifications.pushed_at`.
// TODO(M4): needs the Firebase service account as a function secret.
import { json } from "../_shared/http.ts";

Deno.serve(() => json({ error: "notImplemented" }, 501));
