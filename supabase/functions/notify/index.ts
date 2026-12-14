// Sends FCM pushes: "live started" to followers, "request decided" to buyers.
// TODO(M4): needs the Firebase service account as a function secret.
import { json } from "../_shared/http.ts";

Deno.serve(() => json({ error: "notImplemented" }, 501));
