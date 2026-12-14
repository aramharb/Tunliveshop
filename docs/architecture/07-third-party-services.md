# 07 · Third-party services to set up

All accounts are created and owned by **you** (ideally with a shared project email you
control), never by an agent. Plans are the free ones unless stated.

| Service | Plan | Used for | When | Card needed? |
|---|---|---|---|---|
| GitHub | Free (private repo) | Code, CI | Done | No |
| Supabase | Free, 2 projects (dev, prod) | DB, auth, Edge Functions | Before development | No (Free plan) |
| LiveKit Cloud | Build (free) | Live video while building | Before the first live feature | Not checked |
| Cloudflare | R2 free tier | Photo storage | Before the photo upload feature | Not checked (R2 may ask for a payment method) |
| Firebase | Spark (free) | Push (FCM), Crashlytics | Before push / crash setup | No |
| Google Cloud console (same project as Firebase) | Free | OAuth client IDs for Google sign-in | Before the login feature | No |
| Google Play Console | US$25 one-time | Publishing the Android app | Before the closed test | Yes |
| Domain name | Yearly (price not checked) | `live.` and `turn.` for self-hosted LiveKit | Before public launch | Yes |
| EU VPS provider (Hetzner or other) | Smallest 2–4 vCPU server, about €6–20/mo | Self-hosted LiveKit | Before public launch | Yes |
| SMTP provider (later) | Free tier (not checked) | Email login codes | When adding email login | Depends |
| Konnect (later) | Per-payment fee | Online payments | When you have a company contract | Contract |
| Apple Developer Program (later) | Yearly fee (not checked) | iOS | When adding iOS | Yes |

## Values to hand to the developer (as secrets, see `05-infrastructure.md`)

Supabase URL + anon key (dev and prod), LiveKit URL + API key/secret, R2 account id +
access key/secret + bucket names, Firebase `google-services.json`, Google OAuth web
client id and Android client (SHA-1 of the signing key).
