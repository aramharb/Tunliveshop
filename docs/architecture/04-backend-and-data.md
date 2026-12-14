# 04 · Backend and data

## Data model (Postgres)

```mermaid
erDiagram
  profiles ||--o{ items : sells
  profiles ||--o{ lives : hosts
  lives ||--o{ live_items : includes
  items ||--o{ live_items : "checked for"
  lives ||--o{ live_requests : receives
  items ||--o{ live_requests : "asked for"
  profiles ||--o{ live_requests : makes
  live_requests ||--o| orders : becomes
  profiles ||--o{ follows : follows
  profiles ||--o{ reports : files
  profiles ||--o{ device_tokens : owns
```

| Table | Key columns |
|---|---|
| `profiles` | `id` (= auth user), `display_name`, `avatar_path`, `city`, `is_seller`, `bio`, `created_at` |
| `items` | `id`, `seller_id`, `title`, `description`, `category`, `price_millimes` (int), `stock`, `size`, `color`, `condition`, `photo_paths[]`, `search` (tsvector), `created_at` |
| `lives` | `id`, `seller_id`, `title`, `category`, `status` (`scheduled`/`live`/`ended`), `scheduled_at`, `started_at`, `ended_at`, `viewer_count` |
| `live_items` | `live_id`, `item_id`, `photo_ok`, `price_ok`, `size_ok`, `condition_ok`, `stock_ok`, `checked_at`, `pinned_at` |
| `live_requests` | `id` (client UUID, PK), `live_id`, `item_id`, `buyer_id`, `status` (`pending`/`held`/`accepted`/`rejected`), `note`, `created_at`, `decided_at` |
| `orders` | `id`, `request_id`, `buyer_id`, `seller_id`, `item_id`, `price_millimes`, `payment` (`cod`), `status` (`confirmed`/`shipped`/`delivered`/`cancelled`), `address`, `phone` |
| `follows` | `follower_id`, `seller_id` |
| `reports` / `blocks` | reporter, target (user/live/item), reason |
| `device_tokens` | `user_id`, `fcm_token`, `updated_at` |

Money is stored as **integer millimes** (1 TND = 1000 millimes). Never floats.

## Security (row-level security)

- Everyone signed in can read public `profiles`, `items`, `lives`.
- Only the owner writes their `profiles` row, `items` and `lives`.
- `live_items`: only the live's seller writes.
- `live_requests`: a buyer can insert their own (`buyer_id = auth.uid()`) and read
  their own; the live's seller reads all requests of their lives. **Status changes go
  only through the Edge Function `request-decide`.**
- `orders`: buyer and seller of the order can read; created only by Edge Functions.
- The service-role key lives only in Edge Function secrets, never in the app.

## Edge Functions

| Function | Does | Called by |
|---|---|---|
| `livekit-token` | Checks the user and the live; seller gets publish rights only if the live has ≥ 1 fully checked item; returns a room token (TTL ≈ 2 h) | App |
| `livekit-webhook` | Verifies LiveKit's signature; updates `lives.status`, `viewer_count` | LiveKit |
| `live-request` | Inserts a request idempotently (`on conflict (id) do nothing`) | App (buyer) |
| `request-decide` | Seller accepts / holds / rejects; accepted → creates an `order` (COD) | App (seller) |
| `r2-upload-url` | Returns a presigned PUT URL for one photo (size and type limited) | App (seller) |
| `notify` | Sends FCM pushes (live started for followers, request decided) | Other functions |

## Search and filtering

- `items.search` and a `lives` search column are `tsvector` (config `simple`, so
  Arabizi and French words are not stemmed wrongly), plus `pg_trgm` indexes on titles.
- An Arabizi normaliser (SQL function) maps common spelling variants before matching,
  for example `7`↔`h`, `3`↔`a`, `9`↔`k`/`q`, `ch`↔`sh`, doubled letters, so
  `a7mar` finds `ahmar`.
- Filters: text, category, price range, status (live now / upcoming), seller; sort by
  viewers or newest; keyset pagination (20 per page). The app debounces typing (300 ms).

## Code as files

Migrations, RLS policies and Edge Functions live in the repo under `supabase/`
(`supabase/migrations`, `supabase/functions`) and are applied with the Supabase CLI.
Nothing is changed by hand in the production dashboard.
