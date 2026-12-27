# 01 · Components

| Component | Responsibility | Talks to | Interface |
|---|---|---|---|
| **Flutter app** (Android and iOS) | All UI in Arabizi; buyer and seller flows; live room; Buy Now and the line of buyers | Supabase, LiveKit, R2, Firebase | `supabase_flutter`, `livekit_client`, HTTPS to presigned R2 URLs, `firebase_messaging` |
| **Supabase Auth** | Accounts, Google sign-in, JWT sessions | App, Postgres (RLS uses `auth.uid()`) | Supabase Auth API |
| **Supabase Postgres** | Source of truth: profiles, items, lives, purchases, orders, follows, reports | App (through RLS), Edge Functions (service role) | PostgREST via `supabase_flutter`; SQL |
| **Edge Functions** | Trusted server logic: LiveKit tokens, LiveKit webhooks, R2 upload URLs, Buy Now and pinning, push sending | Postgres, LiveKit, R2, FCM | HTTPS (`supabase.functions.invoke`) |
| **LiveKit SFU** | Seller video/audio publishing; viewer subscriptions; reliable data channel for live events | App, Edge Functions (webhooks) | WebRTC; LiveKit server API; webhooks |
| **Cloudflare R2** | Item photos and thumbnails | App (presigned PUT/GET), Edge Function (signs URLs) | S3-compatible API |
| **Firebase** | Push notifications (FCM); crash reports (Crashlytics) | App, Edge Function (FCM HTTP v1) | Firebase SDKs |
| **GitHub + Actions** | Source, CI (analyze, test, Android build) | Repo | Workflows |
| **Voice commands** (inside the app, seller only, Android and iOS; opens after the P4-10 test, ADR 0019) | Turns "code, prix, quantité", "suivant" and "annuler" in French into seller actions, on the phone | LiveKit microphone track (audio in), model host (one download), the existing seller actions | `sherpa_onnx`; HTTPS download |
| **Admin** | Moderation and support through the Supabase dashboard | Postgres | Supabase dashboard (no admin app at launch) |

## Main flows

**Seller goes live**
1. Seller prepares a live and its products. Each product has an automatic code, a
   selling method, a price and a quantity (no item check since scope 18.2).
2. App calls Edge Function `livekit-token` with the live id. The function checks the
   caller owns the live, then returns a publisher token. The live goes to
   `status = live`.
3. Seller pins a product through `live-pin`, which refuses one without a code, a price
   and a quantity (FE-31).
4. App connects to LiveKit and publishes camera + mic with simulcast.

**Buyer watches and buys (Buy Now)**
1. Discovery lists lives from Postgres (server-side filter + search, paginated).
2. Buyer opens a live; `livekit-token` returns a subscribe-only token.
3. Buyer taps "Echri taw" on the pinned product. The app calls Edge Function
   `buy-now` with a client UUID; the `buy_now` database function locks the product
   row and either reserves a unit, puts the buyer in line as one of up to 2 backups,
   or answers sold out (FE-32). Same UUID, so no duplicate.
4. The seller sees the buyers per product in pressing order. If the first does not
   confirm, `purchase-pass` releases them and the next backup gets the unit.
5. After reconnect, both sides reload purchases from Postgres.

**After the live**
1. LiveKit webhook `room_finished` → Edge Function sets `status = ended`.
2. The studio keeps every product's line of buyers, so the seller can still pass to
   the next buyer after the live. Orders, bundling and COD checkout come with P1-10
   and P1-11 (`docs/backlog.md`).
3. Edge Function `notify` pushes the result to the buyer.
