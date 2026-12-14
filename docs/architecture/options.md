# Souk Live · Architecture options (Phase 1)

**Validated on 14 Dec 2026:** you answered "OK to all" to the minimum-cost plan. Each
decision is recorded as an ADR in `adr/`. The only open point is the INPDP check on
storing user data in the EU (D-10).

- Prices, free tiers and limits were read on the vendors' own pages on **14 Dec 2026**.
  They are list prices, not quotes. "Not checked" means I could not read a current
  vendor page for that figure.
- Cost examples use one **launch scenario**: 30 lives a month, 1 hour each, about
  50 viewers per live. "10x" means ten times the viewer-minutes.
- Bandwidth assumption: a phone viewer on adaptive video uses about 0.8 Mbit/s,
  so about **0.36 GB per viewer per hour**. This is my estimate, not a vendor figure.

## Revised plan: minimum cost (14 Dec 2026, after your answer)

You asked for the lowest possible cost and reminded me it is a Flutter app, so every
pick below has a maintained Flutter package (latest version on pub.dev, read
14 Dec 2026). The first recommendations stay further down in each decision, marked
superseded.

**Monthly total**
- **Now (building + closed test on Android): $0 a month.** One-time: Google Play
  developer account, US$25.
- **Public launch, Android only: about €6–20 a month** for one small server that runs
  LiveKit, plus a domain name (yearly, price not checked). Everything else stays on
  free tiers until the "becomes paid when" point in the table.

| # | Decision | Minimum-cost pick | Flutter package | Cost now | Becomes paid when |
|---|---|---|---|---|---|
| D-01 | Client architecture | Feature-first MVVM + Riverpod (in repo) | flutter_riverpod 3.5.0 | $0 | Never |
| D-02 | Live video | LiveKit Cloud free plan while building; self-hosted LiveKit on one small VPS at public launch | livekit_client 2.15.0 (official, livekit.io) | $0 | Public launch: VPS €6–20/mo; a 2nd server when one can't hold the viewers |
| D-03 | Backend | Supabase Free | supabase_flutter 2.18.5 (official, supabase.io) | $0 | DB over 500 MB, API egress over 5 GB/mo, over 200 realtime connections, or you need it never to pause: Pro $25/mo |
| D-04 | Database | PostgreSQL (in Supabase) | via supabase_flutter | $0 | With D-03 |
| D-05 | Live events | LiveKit data channel + saved in Postgres | livekit_client + supabase_flutter | $0 | Never on its own |
| D-06 | Login | Google sign-in only at launch; email code later with a free SMTP; phone code later | google_sign_in 7.2.0 (flutter.dev) | $0 | Phone login: you pay per SMS; email codes need your own SMTP (built-in limit is 2 emails/hour) |
| D-07 | Photos | Cloudflare R2 free tier from day one, photos compressed on the phone | image_picker 1.2.4, flutter_image_compress 2.5.1; upload through a signed URL from the backend | $0 (10 GB free, downloads free) | Over 10 GB stored: $0.0185 per GB-month |
| D-08 | Search | Postgres full-text + trigram (Arabizi spellings) | via supabase_flutter | $0 | Typesense only if search gets slow (typesense 0.6.0, official) |
| D-09 | Payments | Cash on delivery | none needed | $0 | Konnect when you have a company contract (about 1.8–2.5% per payment); opened from Flutter as a hosted payment page (url_launcher) |
| D-10 | Hosting | Supabase free in its closest EU region + one EU VPS for LiveKit | n/a | $0 now | With D-02 |
| D-11 | Push | Firebase Cloud Messaging (Spark plan, no card) | firebase_messaging 17.1.0 | $0 | Never (free on both plans) |
| D-12 | Server code | Supabase Edge Functions (LiveKit tokens, R2 upload URLs, webhooks) | called with supabase_flutter | $0 (500,000 calls/mo) | Over 500,000 calls/mo: with Pro |
| D-13 | Recording | None | n/a | $0 | When you want replays |
| D-14 | Moderation | Report + block; Supabase dashboard as admin | n/a | $0 | Never |
| D-15 | Crash reports | Firebase Crashlytics | firebase_crashlytics 6.1.0 | $0 | Never (free on both plans) |
| D-16 | CI/CD | GitHub Actions, Linux runners, Android only | n/a | $0 (private repo: $12/mo included credit, about 2,000 Linux minutes) | Above the credit, or iOS builds ($0.062/min on macOS) |
| D-17 | Hardware | No Mac; Android-only launch; your phone + 1 cheap low-end Android; sellers use their own phone + tripod | n/a | One cheap test phone (price not checked) | iOS launch: Apple Developer fee (yearly, not checked) and a Mac or cloud Mac builds |

**Android-only launch: what you give up.** iPhone users can't install the app until
you add iOS. iOS can't be built, signed or debugged without macOS. You can later build
iOS on GitHub's macOS runners without buying a Mac, but debugging is slow that way. Apple
sign-in only matters once iOS exists. The Flutter code stays the same, so adding iOS
later is a build and store step, not a rewrite.

**Flagged for weak Flutter support (dropped from the minimum plan):** Amazon IVS has no
Flutter SDK on pub.dev (searched 14 Dec 2026), and Mux only does HLS playback through a
generic video player, with 5 s or more of delay. Agora has an official Flutter SDK
(agora_rtc_engine 6.6.4) but costs the most per viewer.

**Watch out:** the cheapest Hetzner servers (2 vCPU / 4 GB from €5.99, 20 TB traffic)
showed "currently unavailable" on 14 Dec 2026. A similar EU VPS from another provider
works the same way (prices not checked). Self-hosted LiveKit also needs a domain, a free
Let's Encrypt certificate and open ports 7880, 7881, 50000–60000/UDP and 443 or 5349
for TURN. That costs a few hours of setup instead of money.

Google Play personal accounts must run a closed test with testers before going public
(details on Google's testing rules page).

### First recommendations (superseded by the plan above)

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
Status: validated 14 Dec 2026 (minimum-cost recommendation)

| Option | Benefits | Drawbacks |
|---|---|---|
| **Feature-first layered MVVM + Riverpod** (in the repo now) | Each feature is one folder; compile-safe DI; rebuilds can be scoped tightly, which protects the video widget; easy to test | Riverpod codegen adds a build step |
| Full Clean Architecture (entities, use cases, repositories per feature) | Very strict separation, common in large teams | Many files per feature; slow for a small team; little gain at this size |
| BLoC / Cubit | Explicit events and states, well known, good tooling | More boilerplate; streams of events for every small UI change |
| GetX or Provider | Fast to start | GetX mixes routing, DI and state with weak typing; Provider is the older Riverpod and lacks its safety |

**Recommendation (minimum cost, 14 Dec):** Unchanged: feature-first MVVM with Riverpod. Flutter: flutter_riverpod 3.5.0. Cost $0.

**First recommendation (superseded):** Feature-first layered MVVM with Riverpod, because it is already set
up, keeps rebuilds away from the live video, and stays light for a small team.

## D-02 · Live video (media server and delivery)
Status: validated 14 Dec 2026 (minimum-cost recommendation)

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

**Recommendation (minimum cost, 14 Dec):** LiveKit Cloud **Build (free)** while building and testing: 5,000 participant-minutes, 50 GB and 100 connections a month (for example about 8 one-hour lives with 10 viewers). At public launch, **self-hosted LiveKit on one small EU VPS** (about €6–20/mo, traffic included), because LiveKit Cloud Ship starts at $50/mo and bills traffic. Same Flutter SDK (livekit_client 2.15.0, official) on both, so nothing changes in the app.

**First recommendation (superseded):** LiveKit Cloud on the Ship plan at launch, because it gives
sub-second delay with no servers to run and the SDK is already in the app. Move to
self-hosted LiveKit on Hetzner when the monthly bill passes about $300, since the same
code keeps working and traffic is then almost free.
**Your call:** the budget ceiling that triggers the move to self-hosting.

## D-03 · Backend platform
Status: validated 14 Dec 2026 (minimum-cost recommendation)

| Option | Benefits | Drawbacks | Cost |
|---|---|---|---|
| **Supabase** | Postgres + auth + storage + realtime + edge functions in one; row-level security fits buyer/seller roles; open source, so you can self-host later | Free projects pause after 1 week idle (not for production); realtime capped at 500 concurrent on Pro (fine because live events use LiveKit) | Free $0 (500 MB DB, 1 GB files, 50,000 MAU). Pro from $25/mo: 8 GB DB, 100 GB files, 250 GB egress, 100,000 MAU, 500 realtime connections, 5M messages |
| **Firebase** | Mature, great Flutter support, FCM and Crashlytics in the same project | NoSQL (Firestore) makes orders, stock and reports harder; pay per read can spike with live traffic; lock-in to Google | Firestore free 50,000 reads + 20,000 writes per day; then $0.03 per 100,000 reads, $0.09 per 100,000 writes |
| **Custom NestJS (TypeScript) + Postgres** | Full control, any logic, large hiring pool | You build auth, storage, realtime, admin; more time before launch | Server cost only (Hetzner from €5.49/mo) + your time |
| **Custom Go + Postgres** | Very fast, low memory, ideal for realtime and high load | Slower to build features; smaller hiring pool in Tunisia (not checked) | Server cost only + your time |
| **Serverpod (Dart)** | Backend in Dart, shares models with Flutter | Smaller ecosystem; fewer hosting guides | Server cost only (not checked) |
| Appwrite / PocketBase | Open-source backend-in-a-box | Smaller ecosystems; PocketBase is single-node SQLite | Not checked |

**Recommendation (minimum cost, 14 Dec):** **Supabase Free** ($0): 500 MB database, 50,000 monthly users, 200 realtime connections, 5 GB egress. Projects pause after 1 week with no activity, which only matters while nobody uses it. Move to Pro ($25/mo) at the first of those limits. Flutter: supabase_flutter 2.18.5 (official).

**First recommendation (superseded):** Supabase Pro, because the data is relational (items, requests,
orders, stock) and it gives auth, storage and realtime without writing a server,
for $25/mo at launch.

## D-04 · Database
Status: validated 14 Dec 2026 (minimum-cost recommendation)

| Option | Benefits | Drawbacks |
|---|---|---|
| **PostgreSQL** | Transactions for stock and orders; joins for reports; full-text search; row-level security | Needs schema design up front |
| Firestore (NoSQL) | Realtime listeners built in; no schema | No joins or transactions across many documents; cost per read |
| MongoDB Atlas | Flexible documents | Transactions and reports harder than Postgres; pricing not checked |

**Recommendation (minimum cost, 14 Dec):** Unchanged: PostgreSQL, inside Supabase Free. $0.

**First recommendation (superseded):** PostgreSQL, because selling needs exact stock and order
transactions, and it comes with Supabase.

## D-05 · Realtime for live events (requests, pinned item, chat, bids if added)
Status: validated 14 Dec 2026 (minimum-cost recommendation)

| Option | Benefits | Drawbacks |
|---|---|---|
| **LiveKit data channel + Postgres as source of truth** | Same connection as the video, so no extra socket; reliable mode; events reach viewers with the video; re-sync from DB after reconnect | Two lanes to keep in step (handled by idempotent request ids) |
| Supabase Realtime | Listens to DB changes directly | Pro caps at 500 concurrent connections; a second socket during the live |
| Firebase Realtime DB / Firestore listeners | Simple, mature | Cost per read with hundreds of viewers; second socket |
| Own WebSocket server (Centrifugo, Socket.IO) | Full control, scales well | One more server to run |
| Ably / Pusher | Managed pub/sub | Pricing not checked; another vendor |

**Recommendation (minimum cost, 14 Dec):** Unchanged: LiveKit data channel in the live, every request saved in Postgres. $0 extra.

**First recommendation (superseded):** LiveKit data channel during the live, with every request written to
Postgres, because viewers already hold that connection and the DB keeps requests safe.
Supabase Realtime only for the seller's studio outside a live.
If you add auctions later, bids must be accepted by the server, never by the app.

## D-06 · Authentication
Status: validated 14 Dec 2026 (minimum-cost recommendation)

| Option | Benefits | Drawbacks | Cost |
|---|---|---|---|
| **Supabase Auth** | Comes with Supabase; email, phone OTP, Google, Apple; roles in the same DB | Phone OTP needs an SMS provider you pay | Included in Pro (100,000 MAU) |
| Firebase Auth | Very mature, phone auth built in | Separate from a Postgres backend | 50,000 MAU free; phone SMS billed per message |
| Custom JWT auth | Full control | Security risk and work | Your time |
| Auth0 / Clerk | Polished | Pricing not checked; extra vendor | Not checked |

**Recommendation (minimum cost, 14 Dec):** **Google sign-in only at launch** ($0): every Android user has a Google account. Supabase's built-in email sender allows only 2 emails an hour, so email codes wait for a free SMTP service; phone codes wait until you accept paying per SMS. Flutter: google_sign_in 7.2.0 with supabase_flutter native sign-in. Apple sign-in (sign_in_with_apple 8.2.0) comes with iOS.

**First recommendation (superseded):** Supabase Auth with phone number (OTP) plus Google and Apple, because
most Tunisian buyers know their number better than an email.
**Your call:** which SMS provider sends the codes (price per SMS to Tunisia not checked).

## D-07 · File storage and CDN (item photos, thumbnails)
Status: validated 14 Dec 2026 (minimum-cost recommendation)

| Option | Benefits | Drawbacks | Cost |
|---|---|---|---|
| **Supabase Storage** | Same project, same permissions | Egress beyond 250 GB billed | 100 GB in Pro, then $0.0213/GB; egress $0.09/GB after 250 GB |
| **Cloudflare R2** | No egress fees; S3-compatible | Separate account and permissions | $0.0185/GB-month from 1 Jan 2027 (new accounts); 10 GB free; egress free |
| Firebase Storage | Easy with Firebase | Free quota only in US regions | 5 GB free (Blaze), US only |
| AWS S3 + CloudFront | Industry standard | Egress costs; more setup | Not checked |

**Recommendation (minimum cost, 14 Dec):** **Cloudflare R2 free tier from day one** (10 GB stored, downloads free), with photos compressed on the phone, because Supabase Free gives only 1 GB of files and 5 GB of downloads. The app gets a signed upload URL from an Edge Function. Flutter: image_picker 1.2.4 + flutter_image_compress 2.5.1 + dio. $0 until 10 GB.

**First recommendation (superseded):** Supabase Storage at launch, then move photos to Cloudflare R2 when
egress passes the 250 GB included, because R2 charges nothing for downloads.

## D-08 · Search and filtering of lives
Status: validated 14 Dec 2026 (minimum-cost recommendation)

| Option | Benefits | Drawbacks | Cost |
|---|---|---|---|
| **Postgres full-text + trigram (pg_trgm)** | No extra service; filters and search in one query; trigram matching helps Arabizi spelling variants (a7mar / ahmar) | Less relevance tuning than a search engine | Included |
| Typesense | Open source, typo tolerance, facets, free to self-host with HA | One more service to sync | Cloud ≈ $21.60/mo for a small node (per Typesense's page) |
| Meilisearch | Easy, typo tolerance | HA and sharding need Enterprise | Cloud from $20/mo |
| Algolia | Best-in-class hosted search | Usage pricing grows fast; not checked | Not checked |
| Elasticsearch / OpenSearch | Very powerful | Heavy to run | Not checked |

**Recommendation (minimum cost, 14 Dec):** Unchanged: Postgres full-text + trigram. $0. Typesense later has an official Flutter/Dart package (typesense 0.6.0).

**First recommendation (superseded):** Postgres full-text plus trigram search at launch, with an Arabizi
spelling normaliser, because it costs nothing extra. Add Typesense when search gets slow
or needs ranking.

## D-09 · Payments available in Tunisia
Status: validated 14 Dec 2026 (minimum-cost recommendation)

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

**Recommendation (minimum cost, 14 Dec):** Unchanged: **cash on delivery** at launch ($0). Konnect later through a hosted payment page opened with url_launcher; no Flutter SDK is needed because the backend creates the payment.

**First recommendation (superseded):** Cash on delivery at launch, because it needs no contract and matches
how held requests are confirmed after the live. Add Konnect next, because one
integration covers cards, e-DINAR and wallets.
**Your call:** company registration status, and who collects the money (you or each seller).

## D-10 · Hosting and region
Status: validated 14 Dec 2026 (minimum-cost recommendation). Open note: you still need to confirm the INPDP rule on storing user data in the EU.

| Option | Benefits | Drawbacks | Cost |
|---|---|---|---|
| **Managed services in an EU region** (Supabase + LiveKit Cloud) | Close to Tunisia (low delay); no servers to run | Personal data stored outside Tunisia | Per D-02, D-03 |
| **Hetzner Cloud (Germany / Finland)** for own servers | Very cheap, 20 TB traffic included | You run the servers; EU locations only (no Africa or Middle East site) | CPX22 (2 vCPU, 4 GB) €19.99/mo in Nuremberg, €16.99 in Helsinki |
| AWS / Google Cloud (Paris, Milan, Frankfurt) | Every managed service, many regions | Costlier; more complex | Not checked |
| Hosting in Tunisia (local data centres) | Data stays in the country | Fewer managed services; prices not checked | Not checked |

Tunisia's personal data law (INPDP) may require authorisation to store personal data
abroad. I could not confirm the current rule, so please check it with a lawyer or INPDP.

**Recommendation (minimum cost, 14 Dec):** Supabase Free in its EU region closest to Tunisia + one EU VPS for LiveKit at public launch. The INPDP question about storing data in the EU still needs your check.

**First recommendation (superseded):** Managed services in an EU region close to Tunisia, plus Hetzner for
any own server, because it keeps delay low and cost small.
**Your call:** confirm that storing user data in the EU is acceptable for you legally.

## D-11 · Push notifications
Status: validated 14 Dec 2026 (minimum-cost recommendation)

| Option | Benefits | Drawbacks | Cost |
|---|---|---|---|
| **Firebase Cloud Messaging** | Free; Android and iOS (through APNs); Flutter plugin | Needs a Firebase project next to Supabase | Free on Spark and Blaze |
| OneSignal | Dashboard and segments built in | Pricing not checked; extra vendor | Not checked |
| Direct APNs + FCM from own server | No middleman | More work | Free |

**Recommendation (minimum cost, 14 Dec):** Unchanged: Firebase Cloud Messaging on the free Spark plan. Flutter: firebase_messaging 17.1.0 + firebase_core 5.2.0. $0.

**First recommendation (superseded):** Firebase Cloud Messaging, because it is free and covers both platforms.

## D-12 · Custom server code (token minting, webhooks, payments)
Status: validated 14 Dec 2026 (minimum-cost recommendation)

| Option | Benefits | Drawbacks |
|---|---|---|
| **Supabase Edge Functions (TypeScript)** | No server to run; close to the DB | Short-lived functions; not for long jobs |
| Go service on Hetzner | Fast, cheap; good for heavy realtime later | One more deployable to maintain |
| NestJS service | Structured, large ecosystem | More memory, more code |
| Serverpod (Dart) | Same language as the app | Smaller ecosystem |

**Recommendation (minimum cost, 14 Dec):** Unchanged: Supabase Edge Functions (500,000 calls/mo free). No own server except the LiveKit VPS. $0.

**First recommendation (superseded):** Supabase Edge Functions for LiveKit tokens, LiveKit webhooks and
payment webhooks, because these are short tasks. Add a Go service only if a long-running
job appears. Edge Function invocations: 2M/mo in Pro, then $2 per million.

## D-13 · Recording and replays
Status: validated 14 Dec 2026 (minimum-cost recommendation)

| Option | Benefits | Drawbacks |
|---|---|---|
| **No recording at launch** | No storage or encoding cost | No replays |
| LiveKit Egress to R2 | Replays and proof in disputes | Egress minutes billed (Build: 60 track-egress min/mo); storage cost |
| Record only flagged lives | Evidence for disputes at low cost | Extra logic |

**Recommendation (minimum cost, 14 Dec):** Unchanged: no recording. $0.

**First recommendation (superseded):** No recording at launch, then record flagged lives once moderation exists.

## D-14 · Moderation and trust
Status: validated 14 Dec 2026 (minimum-cost recommendation)

| Option | Benefits | Drawbacks |
|---|---|---|
| **Report + block + simple admin (Supabase dashboard / small admin app)** | Cheap, quick | Manual review |
| AI moderation of video and chat | Scales | Cost and false positives; not checked |
| Seller verification (ID check) | Fewer scams | Onboarding friction; ID data is sensitive |

**Recommendation (minimum cost, 14 Dec):** Report + block, and the Supabase dashboard as the admin view. No admin app yet. $0.

**First recommendation (superseded):** Report, block and a small admin view at launch, because volume will
be low. Decide on seller verification once you see real sellers.

## D-15 · Observability (crashes, logs, monitoring)
Status: validated 14 Dec 2026 (minimum-cost recommendation)

| Option | Benefits | Drawbacks |
|---|---|---|
| **Firebase Crashlytics + Supabase logs** | Same Firebase project as push; crash reports per device | Two dashboards |
| Sentry | Errors and performance in one place | Pricing not checked |
| Grafana stack (self-hosted) | Full control | Work to run |

**Recommendation (minimum cost, 14 Dec):** Firebase Crashlytics (free on both Firebase plans). Flutter: firebase_crashlytics 6.1.0. $0.

**First recommendation (superseded):** Crashlytics plus Supabase logs, because the Firebase project exists
anyway for push notifications.

## D-16 · CI/CD and store release
Status: validated 14 Dec 2026 (minimum-cost recommendation)

| Option | Benefits | Drawbacks |
|---|---|---|
| **GitHub Actions + fastlane** | Repo is already on GitHub; analyze, test and build on every push | iOS builds need macOS runners (billed minutes, not checked) |
| Codemagic | Built for Flutter, easy store upload | Pricing not checked |
| Manual builds | No setup | Slow, error-prone |

**Recommendation (minimum cost, 14 Dec):** GitHub Actions on Linux runners: analyze, test and build the Android app. The repo is private, so it uses the $12/mo included credit (about 2,000 Linux minutes). Skip fastlane until store uploads become frequent. $0.

**First recommendation (superseded):** GitHub Actions for analyze and tests on every push, fastlane for
store uploads, because the code already lives on GitHub.

## D-17 · Hardware and devices
Status: validated 14 Dec 2026 (minimum-cost recommendation)

| Need | Options | Recommendation |
|---|---|---|
| Developer machine | Mac (builds Android and iOS) / Windows or Linux (Android only) | At least one Mac, because iOS builds and App Store uploads require macOS |
| Test phones | Low-end Android (2–3 GB RAM), mid Android, one iPhone | All three, because many buyers use low-end Android on mobile data |
| Seller streaming kit | Phone only / phone + tripod + ring light + clip-on mic / dedicated camera + encoder | Phone + tripod + ring light + clip-on mic, because image and voice sell the item |
| Store accounts | Google Play developer, Apple Developer Program | Both, owned by the company (fees not checked) |


**Recommendation (minimum cost, 14 Dec):** **No Mac at first: launch on Android only.** Test on your own phone plus one cheap low-end Android. Sellers stream with their own phone and a tripod. iOS later needs the Apple Developer fee (yearly, not checked) and a Mac or cloud Mac builds.

---

## Next step

Done: Phase 2 files are written from these validated choices. See `README.md`.
