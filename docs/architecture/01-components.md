# 01 · Components

| Component | Responsibility | Talks to | Interface |
|---|---|---|---|
| **Flutter app** (Android first) | All UI in Arabizi; buyer and seller flows; live room; item check; request queue | Supabase, LiveKit, R2, Firebase | `supabase_flutter`, `livekit_client`, HTTPS to presigned R2 URLs, `firebase_messaging` |
| **Supabase Auth** | Accounts, Google sign-in, JWT sessions | App, Postgres (RLS uses `auth.uid()`) | Supabase Auth API |
| **Supabase Postgres** | Source of truth: profiles, items, lives, item checks, requests, orders, follows, reports | App (through RLS), Edge Functions (service role) | PostgREST via `supabase_flutter`; SQL |
| **Edge Functions** | Trusted server logic: LiveKit tokens, LiveKit webhooks, R2 upload URLs, request decisions, push sending | Postgres, LiveKit, R2, FCM | HTTPS (`supabase.functions.invoke`) |
| **LiveKit SFU** | Seller video/audio publishing; viewer subscriptions; reliable data channel for live events | App, Edge Functions (webhooks) | WebRTC; LiveKit server API; webhooks |
| **Cloudflare R2** | Item photos and thumbnails | App (presigned PUT/GET), Edge Function (signs URLs) | S3-compatible API |
| **Firebase** | Push notifications (FCM); crash reports (Crashlytics) | App, Edge Function (FCM HTTP v1) | Firebase SDKs |
| **GitHub + Actions** | Source, CI (analyze, test, Android build) | Repo | Workflows |
| **Admin** | Moderation and support through the Supabase dashboard | Postgres | Supabase dashboard (no admin app at launch) |

## Main flows

**Seller goes live**
1. Seller prepares a live: picks items and checks each one (photo, price, size,
   condition, stock). Checks are saved in `live_items`.
2. "Ebda el live" stays disabled until at least one item is fully checked (rule FE-20).
3. App calls Edge Function `livekit-token` with the live id. The function checks the
   caller owns the live and at least one checked item exists, then returns a publisher
   token. The live goes to `status = live`.
4. App connects to LiveKit and publishes camera + mic with simulcast.

**Buyer watches and requests**
1. Discovery lists lives from Postgres (server-side filter + search, paginated).
2. Buyer opens a live; `livekit-token` returns a subscribe-only token.
3. Buyer taps "N7eb nechri" on the pinned item. The app creates a request with a
   client UUID, sends it over the data channel (instant for the seller) **and** calls
   Edge Function `live-request` to save it. Same UUID, so no duplicate.
4. Seller taps accept / hold / reject. Edge Function `request-decide` saves the new
   status (only the live's seller may do this), then the app broadcasts it.
5. After reconnect, both sides reload requests from Postgres.

**After the live**
1. LiveKit webhook `room_finished` → Edge Function sets `status = ended`.
2. Seller opens "Talabet testanna fik" (held requests) in the studio and confirms or
   rejects each one. A confirmed request becomes an `order` (cash on delivery).
3. Edge Function `notify` pushes the result to the buyer.
