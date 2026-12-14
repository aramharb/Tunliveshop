# Souk Live · Architecture options (Phase 1)

Every decision below is **pending your validation**. Nothing here is final and
development does not start on any of it until you say OK or pick another option.

- Prices, free tiers and limits were read on the vendors' own pages on **14 Dec 2026**.
  They are list prices, not quotes. "Not checked" means I could not read a current
  vendor page for that figure.
- Cost examples use one **launch scenario**: 30 lives a month, 1 hour each, about
  50 viewers per live. "10x" means ten times the viewer-minutes.
- Bandwidth assumption: a phone viewer on adaptive video uses about 0.8 Mbit/s,
  so about **0.36 GB per viewer per hour**. This is my estimate, not a vendor figure.

## Summary of recommendations

| # | Decision | Recommendation |
|---|---|---|
| D-01 | Client architecture | Feature-first layered MVVM with Riverpod (already in the repo) |
| D-02 | Live video | LiveKit Cloud at launch, self-hosted LiveKit when the bill grows |
| D-03 | Backend platform | Supabase (managed Postgres, auth, storage, realtime, functions) |
| D-04 | Database | PostgreSQL |
| D-05 | Realtime live events | LiveKit data channel in the live + Postgres as source of truth |
| D-06 | Auth | Supabase Auth: phone OTP + Google + Apple |
| D-07 | Storage and CDN | Supabase Storage at launch, Cloudflare R2 when photo traffic grows |
| D-08 | Search and filtering | Postgres full-text + trigram search, Typesense later |
| D-09 | Payments (Tunisia) | Cash on delivery at launch, then Konnect |
| D-10 | Hosting and region | Managed services in an EU region, Hetzner for any own server |
| D-11 | Push notifications | Firebase Cloud Messaging |
| D-12 | Custom server code | Supabase Edge Functions; a small Go service only if needed |
| D-13 | Recording and replays | None at launch |
| D-14 | Moderation | Report + block + admin panel in Supabase at launch |
| D-15 | Observability | Firebase Crashlytics + Supabase logs |
| D-16 | CI/CD and release | GitHub Actions + fastlane |
| D-17 | Hardware and devices | 1 Mac, 3 test phones, a simple seller kit |

---

## D-01 · Client app architecture (Flutter)
Status: pending your validation

| Option | Benefits | Drawbacks |
|---|---|---|
| **Feature-first layered MVVM + Riverpod** (in the repo now) | Each feature is one folder; compile-safe DI; rebuilds can be scoped tightly, which protects the video widget; easy to test | Riverpod codegen adds a build step |
| Full Clean Architecture (entities, use cases, repositories per feature) | Very strict separation, common in large teams | Many files per feature; slow for a small team; little gain at this size |
| BLoC / Cubit | Explicit events and states, well known, good tooling | More boilerplate; streams of events for every small UI change |
| GetX or Provider | Fast to start | GetX mixes routing, DI and state with weak typing; Provider is the older Riverpod and lacks its safety |

**Recommendation:** Feature-first layered MVVM with Riverpod, because it is already set
up, keeps rebuilds away from the live video, and stays light for a small team.

## D-02 · Live video (media server and delivery)
Status: pending your validation

Launch-scenario cost = 30 lives × 51 participants × 60 min ≈ 91,800 participant-minutes
and ≈ 540 GB of viewer traffic a month.

| Option | Benefits | Drawbacks | Cost |
|---|---|---|---|
| **LiveKit Cloud** | WebRTC, under 1 s delay; simulcast, adaptive stream, auto-reconnect; Flutter SDK already wired; same SDK if you self-host later | Bandwidth is billed per GB and dominates at scale; free plan capped at 100 connections per project; regions not shown on the pricing page | Build $0 (5,000 min, 50 GB, 100 connections). Ship from $50/mo: 150,000 min + 250 GB, then $0.0005/min and $0.12/GB, 1,000 connections. Scale from $500/mo: 1.5M min + 3 TB, then $0.0004/min and $0.10/GB. Launch ≈ **$85/mo** on Ship; 10x ≈ **$740/mo** on Scale |
| **Self-hosted LiveKit** (open source, on Hetzner) | Same SDK and features; traffic included with the server (20 TB/mo per Hetzner EU server), so very cheap at scale; full control | You run it: TURN/TLS, ports, Redis for multi-node, upgrades, monitoring, on-call; outages are yours | Hetzner CPX32 (4 vCPU, 8 GB) €35.99/mo in Nuremberg, 20 TB traffic. Launch ≈ **€36–72/mo** (1–2 servers) + your time; 10x ≈ **€110–220/mo** |
| **Agora** | Mature SDK, global network, Flutter SDK, ultra-low latency | Per-minute price is charged for every viewer, so cost grows fastest; vendor lock-in | 10,000 free min/mo. Ultra-low latency HD $3.99 per 1,000 min; low-latency audience-only HD $1.99 per 1,000 min. Launch ≈ **$165–330/mo**; 10x ≈ **$1,800–3,600/mo** |
| **Amazon IVS Real-Time** | WebRTC, sub-second; AWS reliability; simple per-hour price | AWS setup heavier; Flutter SDK support not checked; lock-in | $0.072 per participant-hour (Europe/North America, first 10,000 h); $0.092 Middle East & Africa. Launch ≈ **$110/mo**; 10x ≈ **$1,070/mo** |
| **Amazon IVS Low-Latency (HLS)** | Cheap delivery at large audiences; managed | A few seconds of delay, so buyers react late; no two-way | Input $2.00/h (standard); HD output $0.072 per viewer-hour (Europe). Launch ≈ **$170/mo** |
| **Mux Live** | Very simple API, good players, 100,000 free delivery min/mo | Delay of about 5 s at best (12–30 s standard); RTMP in, HLS out only | Encoding $0.025/min (720p, Plus); delivery $0.0008/min. Launch ≈ **$45/mo**, but too slow for live selling |
| Others (ZEGOCLOUD, 100ms, Ant Media) | Real-time WebRTC offers exist | Not checked | Not checked |

**Recommendation:** LiveKit Cloud on the Ship plan at launch, because it gives
sub-second delay with no servers to run and the SDK is already in the app. Move to
self-hosted LiveKit on Hetzner when the monthly bill passes about $300, since the same
code keeps working and traffic is then almost free.
**Your call:** the budget ceiling that triggers the move to self-hosting.

## D-03 · Backend platform
Status: pending your validation

| Option | Benefits | Drawbacks | Cost |
|---|---|---|---|
| **Supabase** | Postgres + auth + storage + realtime + edge functions in one; row-level security fits buyer/seller roles; open source, so you can self-host later | Free projects pause after 1 week idle (not for production); realtime capped at 500 concurrent on Pro (fine because live events use LiveKit) | Free $0 (500 MB DB, 1 GB files, 50,000 MAU). Pro from $25/mo: 8 GB DB, 100 GB files, 250 GB egress, 100,000 MAU, 500 realtime connections, 5M messages |
| **Firebase** | Mature, great Flutter support, FCM and Crashlytics in the same project | NoSQL (Firestore) makes orders, stock and reports harder; pay per read can spike with live traffic; lock-in to Google | Firestore free 50,000 reads + 20,000 writes per day; then $0.03 per 100,000 reads, $0.09 per 100,000 writes |
| **Custom NestJS (TypeScript) + Postgres** | Full control, any logic, large hiring pool | You build auth, storage, realtime, admin; more time before launch | Server cost only (Hetzner from €5.49/mo) + your time |
| **Custom Go + Postgres** | Very fast, low memory, ideal for realtime and high load | Slower to build features; smaller hiring pool in Tunisia (not checked) | Server cost only + your time |
| **Serverpod (Dart)** | Backend in Dart, shares models with Flutter | Smaller ecosystem; fewer hosting guides | Server cost only (not checked) |
| Appwrite / PocketBase | Open-source backend-in-a-box | Smaller ecosystems; PocketBase is single-node SQLite | Not checked |

**Recommendation:** Supabase Pro, because the data is relational (items, requests,
orders, stock) and it gives auth, storage and realtime without writing a server,
for $25/mo at launch.

## D-04 · Database
Status: pending your validation

| Option | Benefits | Drawbacks |
|---|---|---|
| **PostgreSQL** | Transactions for stock and orders; joins for reports; full-text search; row-level security | Needs schema design up front |
| Firestore (NoSQL) | Realtime listeners built in; no schema | No joins or transactions across many documents; cost per read |
| MongoDB Atlas | Flexible documents | Transactions and reports harder than Postgres; pricing not checked |

**Recommendation:** PostgreSQL, because selling needs exact stock and order
transactions, and it comes with Supabase.

## D-05 · Realtime for live events (requests, pinned item, chat, bids if added)
Status: pending your validation

| Option | Benefits | Drawbacks |
|---|---|---|
| **LiveKit data channel + Postgres as source of truth** | Same connection as the video, so no extra socket; reliable mode; events reach viewers with the video; re-sync from DB after reconnect | Two lanes to keep in step (handled by idempotent request ids) |
| Supabase Realtime | Listens to DB changes directly | Pro caps at 500 concurrent connections; a second socket during the live |
| Firebase Realtime DB / Firestore listeners | Simple, mature | Cost per read with hundreds of viewers; second socket |
| Own WebSocket server (Centrifugo, Socket.IO) | Full control, scales well | One more server to run |
| Ably / Pusher | Managed pub/sub | Pricing not checked; another vendor |

**Recommendation:** LiveKit data channel during the live, with every request written to
Postgres, because viewers already hold that connection and the DB keeps requests safe.
Supabase Realtime only for the seller's studio outside a live.
If you add auctions later, bids must be accepted by the server, never by the app.

## D-06 · Authentication
Status: pending your validation

| Option | Benefits | Drawbacks | Cost |
|---|---|---|---|
| **Supabase Auth** | Comes with Supabase; email, phone OTP, Google, Apple; roles in the same DB | Phone OTP needs an SMS provider you pay | Included in Pro (100,000 MAU) |
| Firebase Auth | Very mature, phone auth built in | Separate from a Postgres backend | 50,000 MAU free; phone SMS billed per message |
| Custom JWT auth | Full control | Security risk and work | Your time |
| Auth0 / Clerk | Polished | Pricing not checked; extra vendor | Not checked |

**Recommendation:** Supabase Auth with phone number (OTP) plus Google and Apple, because
most Tunisian buyers know their number better than an email.
**Your call:** which SMS provider sends the codes (price per SMS to Tunisia not checked).

## D-07 · File storage and CDN (item photos, thumbnails)
Status: pending your validation

| Option | Benefits | Drawbacks | Cost |
|---|---|---|---|
| **Supabase Storage** | Same project, same permissions | Egress beyond 250 GB billed | 100 GB in Pro, then $0.0213/GB; egress $0.09/GB after 250 GB |
| **Cloudflare R2** | No egress fees; S3-compatible | Separate account and permissions | $0.0185/GB-month from 1 Jan 2027 (new accounts); 10 GB free; egress free |
| Firebase Storage | Easy with Firebase | Free quota only in US regions | 5 GB free (Blaze), US only |
| AWS S3 + CloudFront | Industry standard | Egress costs; more setup | Not checked |

**Recommendation:** Supabase Storage at launch, then move photos to Cloudflare R2 when
egress passes the 250 GB included, because R2 charges nothing for downloads.

## D-08 · Search and filtering of lives
Status: pending your validation

| Option | Benefits | Drawbacks | Cost |
|---|---|---|---|
| **Postgres full-text + trigram (pg_trgm)** | No extra service; filters and search in one query; trigram matching helps Arabizi spelling variants (a7mar / ahmar) | Less relevance tuning than a search engine | Included |
| Typesense | Open source, typo tolerance, facets, free to self-host with HA | One more service to sync | Cloud ≈ $21.60/mo for a small node (per Typesense's page) |
| Meilisearch | Easy, typo tolerance | HA and sharding need Enterprise | Cloud from $20/mo |
| Algolia | Best-in-class hosted search | Usage pricing grows fast; not checked | Not checked |
| Elasticsearch / OpenSearch | Very powerful | Heavy to run | Not checked |

**Recommendation:** Postgres full-text plus trigram search at launch, with an Arabizi
spelling normaliser, because it costs nothing extra. Add Typesense when search gets slow
or needs ranking.

## D-09 · Payments available in Tunisia
Status: pending your validation (owner decision: money and contracts)

| Option | Benefits | Drawbacks | Cost |
|---|---|---|---|
| **Cash on delivery** | What many Tunisian buyers already use; no contract; fits "confirm later" | Refused parcels; cash handling by the delivery partner | Delivery partner fees (not checked) |
| **Konnect** | One API for Tunisian cards, e-DINAR and wallets; sandbox; plugins | Contract and company papers needed | About 1.8–2.5%, often no fixed fee; 1–3 weeks onboarding; payout D+1 to D+7 (third-party comparison, confirm with Konnect) |
| **Flouci** | Hosted checkout, signed webhooks, payment links; Flouci wallet, other wallets, bank and post-office cards; sandbox before verification | Needs RNE (business register); fees not on their docs | Not checked |
| **ClicToPay (SMT, through your bank)** | Bank-backed, Tunisian and some international cards | Contract through your bank, 3–6 weeks; more formal testing | About 1.5–2.5%, possible setup fee (third-party comparison) |
| Paymee | Local gateway with Shopify app | Not checked | Not checked |

Marketplace payouts (holding the buyer's money and paying sellers) may need specific
permission under Tunisian rules. That is a legal question for a lawyer or your bank,
not something I can settle.

**Recommendation:** Cash on delivery at launch, because it needs no contract and matches
how held requests are confirmed after the live. Add Konnect next, because one
integration covers cards, e-DINAR and wallets.
**Your call:** company registration status, and who collects the money (you or each seller).

## D-10 · Hosting and region
Status: pending your validation (owner decision: personal data location)

| Option | Benefits | Drawbacks | Cost |
|---|---|---|---|
| **Managed services in an EU region** (Supabase + LiveKit Cloud) | Close to Tunisia (low delay); no servers to run | Personal data stored outside Tunisia | Per D-02, D-03 |
| **Hetzner Cloud (Germany / Finland)** for own servers | Very cheap, 20 TB traffic included | You run the servers; EU locations only (no Africa or Middle East site) | CPX22 (2 vCPU, 4 GB) €19.99/mo in Nuremberg, €16.99 in Helsinki |
| AWS / Google Cloud (Paris, Milan, Frankfurt) | Every managed service, many regions | Costlier; more complex | Not checked |
| Hosting in Tunisia (local data centres) | Data stays in the country | Fewer managed services; prices not checked | Not checked |

Tunisia's personal data law (INPDP) may require authorisation to store personal data
abroad. I could not confirm the current rule, so please check it with a lawyer or INPDP.

**Recommendation:** Managed services in an EU region close to Tunisia, plus Hetzner for
any own server, because it keeps delay low and cost small.
**Your call:** confirm that storing user data in the EU is acceptable for you legally.

## D-11 · Push notifications
Status: pending your validation

| Option | Benefits | Drawbacks | Cost |
|---|---|---|---|
| **Firebase Cloud Messaging** | Free; Android and iOS (through APNs); Flutter plugin | Needs a Firebase project next to Supabase | Free on Spark and Blaze |
| OneSignal | Dashboard and segments built in | Pricing not checked; extra vendor | Not checked |
| Direct APNs + FCM from own server | No middleman | More work | Free |

**Recommendation:** Firebase Cloud Messaging, because it is free and covers both platforms.

## D-12 · Custom server code (token minting, webhooks, payments)
Status: pending your validation

| Option | Benefits | Drawbacks |
|---|---|---|
| **Supabase Edge Functions (TypeScript)** | No server to run; close to the DB | Short-lived functions; not for long jobs |
| Go service on Hetzner | Fast, cheap; good for heavy realtime later | One more deployable to maintain |
| NestJS service | Structured, large ecosystem | More memory, more code |
| Serverpod (Dart) | Same language as the app | Smaller ecosystem |

**Recommendation:** Supabase Edge Functions for LiveKit tokens, LiveKit webhooks and
payment webhooks, because these are short tasks. Add a Go service only if a long-running
job appears. Edge Function invocations: 2M/mo in Pro, then $2 per million.

## D-13 · Recording and replays
Status: pending your validation

| Option | Benefits | Drawbacks |
|---|---|---|
| **No recording at launch** | No storage or encoding cost | No replays |
| LiveKit Egress to R2 | Replays and proof in disputes | Egress minutes billed (Build: 60 track-egress min/mo); storage cost |
| Record only flagged lives | Evidence for disputes at low cost | Extra logic |

**Recommendation:** No recording at launch, then record flagged lives once moderation exists.

## D-14 · Moderation and trust
Status: pending your validation

| Option | Benefits | Drawbacks |
|---|---|---|
| **Report + block + simple admin (Supabase dashboard / small admin app)** | Cheap, quick | Manual review |
| AI moderation of video and chat | Scales | Cost and false positives; not checked |
| Seller verification (ID check) | Fewer scams | Onboarding friction; ID data is sensitive |

**Recommendation:** Report, block and a small admin view at launch, because volume will
be low. Decide on seller verification once you see real sellers.

## D-15 · Observability (crashes, logs, monitoring)
Status: pending your validation

| Option | Benefits | Drawbacks |
|---|---|---|
| **Firebase Crashlytics + Supabase logs** | Same Firebase project as push; crash reports per device | Two dashboards |
| Sentry | Errors and performance in one place | Pricing not checked |
| Grafana stack (self-hosted) | Full control | Work to run |

**Recommendation:** Crashlytics plus Supabase logs, because the Firebase project exists
anyway for push notifications.

## D-16 · CI/CD and store release
Status: pending your validation

| Option | Benefits | Drawbacks |
|---|---|---|
| **GitHub Actions + fastlane** | Repo is already on GitHub; analyze, test and build on every push | iOS builds need macOS runners (billed minutes, not checked) |
| Codemagic | Built for Flutter, easy store upload | Pricing not checked |
| Manual builds | No setup | Slow, error-prone |

**Recommendation:** GitHub Actions for analyze and tests on every push, fastlane for
store uploads, because the code already lives on GitHub.

## D-17 · Hardware and devices
Status: pending your validation

| Need | Options | Recommendation |
|---|---|---|
| Developer machine | Mac (builds Android and iOS) / Windows or Linux (Android only) | At least one Mac, because iOS builds and App Store uploads require macOS |
| Test phones | Low-end Android (2–3 GB RAM), mid Android, one iPhone | All three, because many buyers use low-end Android on mobile data |
| Seller streaming kit | Phone only / phone + tripod + ring light + clip-on mic / dedicated camera + encoder | Phone + tripod + ring light + clip-on mic, because image and voice sell the item |
| Store accounts | Google Play developer, Apple Developer Program | Both, owned by the company (fees not checked) |

---

## Next step

Reply per decision with **OK** or the option you prefer. After that, the architect
writes the full architecture (Phase 2) from your validated choices only.
