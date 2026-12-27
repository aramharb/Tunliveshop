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
| `adr/` | One record per validated decision |
