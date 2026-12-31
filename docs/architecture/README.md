# Souk Live · Architecture

Status: **validated 14 Dec 2026** (minimum-cost launch plan; Android and iOS since ADR 0018).
Every choice here comes from `options.md` and is recorded in `adr/`.

## In one paragraph

A Flutter app (Android and iOS) talks to **Supabase** (Postgres, Auth, Edge Functions)
for everything except video. Live video and in-live events go through **LiveKit**
(free LiveKit Cloud while building, self-hosted on one small EU server at public
launch). Item photos live in **Cloudflare R2**. Push notifications and crash reports go
through **Firebase** (free). Buyers pay **cash on delivery** at launch. Monthly cost:
**$0 while building, about €6–20 at public launch.**

## System diagram

```mermaid
flowchart LR
  subgraph Phone["Flutter app (Android)"]
    UI[Screens + Riverpod]
    LKC[livekit_client]
    VOICE[Seller voice commands, on-device, after the P4-10 test]
    SBC[supabase_flutter]
    FCMc[firebase_messaging / crashlytics]
  end

  subgraph Supabase["Supabase (EU)"]
    AUTH[Auth: Google sign-in]
    DB[(Postgres + RLS + full-text search)]
    EF[Edge Functions]
  end

  subgraph LiveKit["LiveKit (Cloud free now, own VPS at launch)"]
    SFU[SFU: video + data channel]
  end

  R2[(Cloudflare R2: photos)]
  FCM[Firebase Cloud Messaging]

  UI --> SBC --> AUTH
  SBC --> DB
  SBC --> EF
  EF -- token --> LKC
  LKC <--> SFU
  LKC -- microphone audio --> VOICE -- text commands --> UI
  SFU -- webhooks --> EF
  EF -- presigned URL --> UI
  UI -- upload / download --> R2
  EF -- push --> FCM --> FCMc
```

## Documents

| File | What it covers |
|---|---|
| `options.md` | Every option compared, with the validated pick |
| `01-components.md` | Components, responsibilities, interfaces |
| `02-tech-stack.md` | Validated stack with Flutter packages |
| `03-streaming.md` | Live-video design, stability, limits |
| `04-backend-and-data.md` | Data model, security rules, Edge Functions, search |
| `05-infrastructure.md` | Environments, hosting, CI, backups, scaling steps |
| `06-hardware-and-devices.md` | Machines, test phones, seller kit |
| `07-third-party-services.md` | Accounts to create, who owns them, secrets |
| `08-costs.md` | Monthly cost now, at launch, and when each item becomes paid |
| `09-open-decisions.md` | Points still waiting on the owner |
| `10-prerequisites.md` | Ordered checklist before development starts |
| `adr/` | One record per decision (index below) |

## ADR index

| ADR | Decision |
|---|---|
| [0001](adr/0001-client-architecture.md) | Client architecture |
| [0002](adr/0002-live-video.md) | Live video |
| [0003](adr/0003-backend-platform.md) | Backend platform |
| [0004](adr/0004-database.md) | Database |
| [0005](adr/0005-live-events.md) | Live events |
| [0006](adr/0006-authentication.md) | Authentication |
| [0007](adr/0007-file-storage.md) | File storage |
| [0008](adr/0008-search.md) | Search |
| [0009](adr/0009-payments.md) | Payments |
| [0010](adr/0010-hosting-region.md) | Hosting region |
| [0011](adr/0011-push-notifications.md) | Push notifications |
| [0012](adr/0012-server-code.md) | Server code |
| [0013](adr/0013-recording.md) | Recording |
| [0014](adr/0014-moderation.md) | Moderation |
| [0015](adr/0015-observability.md) | Observability |
| [0016](adr/0016-ci-cd.md) | CI/CD |
| [0017](adr/0017-hardware.md) | Hardware |
| [0018](adr/0018-ios.md) | iOS |
| [0019](adr/0019-voice-commands.md) | Seller voice commands |
| [0020](adr/0020-seller-face-mask.md) | Seller face mask |
| [0021](adr/0021-direct-sales.md) | Buying and price offers outside a live (method and defaults: owner can change) |
| [0022](adr/0022-buyer-mini-boutique.md) | Mini boutique for buyers (method and defaults: owner can change) |
