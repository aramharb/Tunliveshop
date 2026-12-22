# 08 · Costs

Prices read on vendor pages on 14 Dec 2026. List prices, not quotes.

## Monthly cost by stage

| Item | Building + closed test | Public launch (Android) | Becomes paid when |
|---|---|---|---|
| Supabase | $0 (Free) | $0 (Free) | 500 MB DB, 5 GB egress/mo, or 200 realtime connections → Pro $25/mo |
| LiveKit | $0 (Cloud Build) | €6–20 (one EU VPS, traffic included) | More viewers than one server holds → bigger server or second node |
| Cloudflare R2 | $0 (10 GB free) | $0 | Over 10 GB → $0.0185 per GB-month |
| Firebase (FCM, Crashlytics) | $0 | $0 | Never |
| GitHub Actions | $0 (in the $12 included credit) | $0 | Above about 2,000 Linux minutes/mo |
| Search | $0 (Postgres) | $0 | Typesense Cloud ≈ $21.60/mo if ever needed |
| Seller voice commands (ADR 0019) | $0 | $0 (runs on the phone; one 31 MB file on GitHub, later in R2's free tier) | Never per use |
| Payments | $0 (cash on delivery) | $0 | Konnect: about 1.8–2.5% per payment |
| Domain | — | yearly fee (not checked) | — |
| **Total per month** | **$0** | **about €6–20 + domain** | |

## One-time and yearly

| Item | Cost | When |
|---|---|---|
| Google Play developer account | US$25 one-time | Before the closed test |
| Low-end Android test phone | Price not checked | Before testing lives |
| Apple Developer Program | Yearly, not checked | Only when adding iOS |

## Watch monthly

Supabase usage page (DB size, egress, MAU), R2 storage size, LiveKit Cloud minutes
during the closed test (5,000 participant-minutes/month: about 8 one-hour lives with
10 viewers).
