# supabase/

Backend as code (ADR 0002, FE-26). Nothing here is deployed yet; it is applied
in Milestone 4 when the Supabase projects (`souklive-dev`, `souklive-prod`) and
keys exist.

- `migrations/`: schema, row-level security, the `normalize_arabizi` function
  (same rules as `lib/core/text/arabizi.dart`) and the `search_lives` RPC.
- `functions/`: Edge Functions (Deno). `live-request`, `request-decide`,
  `livekit-token` and `livekit-webhook` are written; `r2-upload-url` and
  `notify` return 501 until their services exist.

Apply later with the Supabase CLI: `supabase link`, `supabase db push`,
`supabase functions deploy <name>`. Secrets go in `supabase secrets set`, never
in the repo.
