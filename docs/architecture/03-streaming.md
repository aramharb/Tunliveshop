# 03 · Live streaming design

## Topology

- One LiveKit **room per live** (`room = live_<live id>`).
- **Seller** = publisher (camera + mic). **Buyers** = subscribers only (token grants
  `canPublish: false`, `canPublishData: true` so they can send events).
- SFU forwards; no transcoding. Seller publishes **simulcast** (3 layers); viewers use
  **adaptive stream** + **dynacast**, so each phone receives the layer its screen and
  network need.

## Video settings (starting point, tune with real tests)

| Setting | Value | Why |
|---|---|---|
| Seller capture | 720p, 24–30 fps, portrait | Enough to show an item; lighter upload on 4G |
| Simulcast layers | 720p / 360p / 180p | Low-end phones and weak networks get the small layer |
| Codec | VP8 (LiveKit default) | Broadest Android hardware support; revisit H.264 after tests |
| Audio | Opus, echo cancellation on | Seller talks while showing items |

## Stability rules (mapped to flutter-engineer rules)

| Risk | Handling | Rule |
|---|---|---|
| Network drop / 3G↔4G switch | LiveKit auto-reconnect; UI shows a clear reconnect message over the last frame; the seller sees their own connection quality (LiveKit `ConnectionQuality`) | FE-12 |
| Lost data messages during a drop | Every purchase saved by Edge Function; re-sync from Postgres on `RoomReconnectedEvent` | FE-14 |
| Duplicate purchases on retry | Client UUID; `buy_now` returns the existing row | FE-15 |
| Chat/purchases freezing video | Video widget isolated, `RepaintBoundary`, lists lazy and capped | FE-13 |
| Seller app goes to background | Camera muted (not unpublished), restored on resume only if the seller left it on; wakelock on in live | FE-16 |
| Leaked room after leaving the screen | Room owned by an auto-dispose provider | FE-10 |
| Token theft / abuse | Tokens minted by Edge Function only, short TTL (≈ 2 h), room-scoped | FE-18 |

## Seller broadcast controls (P1-05)

Mic and camera are **muted, never unpublished** (no renegotiation for viewers). The
camera switch restarts the local track with the other `CameraPosition`. Viewer count
comes from `lives.viewer_count` (kept by the LiveKit webhook, Milestone 4; simulated in
mock mode); elapsed time from `lives.started_at`. Ending the live asks for
confirmation.

## Data channel topics

Every event carries `at` (server time) and the whole new value, never a difference,
so a phone can apply it twice or late without harm (P1-09). Codec:
`LiveEventCodec` in `lib/features/live/domain/live_sync.dart`; server side:
`supabase/functions/_shared/live_events.ts`.

| Topic | Sender | Payload (JSON) |
|---|---|---|
| `item.pinned` | `live-pin`, `auction` (start) | `{itemId}` (null when unpinned) |
| `item.updated` | `buy-now`, `auction` (close) | `{itemId, priceMillimes, stock}` |
| `purchase.state` | `buy-now`, `auction` (close) | a purchase row (the line of up to 3 buyers) |
| `auction.state` | `auction` (start, bid, close) | an auction row |
| `live.viewers` | `livekit-webhook` | `{count}` |
| `chat.message` | anyone, after the insert | a `live_chat_lines` row (P1-08) |
| `reaction` | anyone | `{type}` (`heart`/`fire`/`laugh`/`wow`); taps are batched and only the total is stored with `add_reactions` (P1-08) |

Persisted topics are written to Postgres first; the data channel only speeds up
delivery. Edge Functions publish with LiveKit's server API (`sendData`, room name =
live id) after the rule passed; a failed publish never fails the action.

### Re-sync (P1-09)

- A phone starts from `live_snapshot(live_id)` (one SQL read: product on show,
  prices and quantities, latest auction, purchases, viewers, last 100 chat lines,
  pinned message, reaction total), then applies events.
- Each part keeps the server time of its last change; an older or repeated event is
  ignored, so order on the wire does not matter.
- When LiveKit reports reconnecting, the state is marked stale (the screen dims what
  may be behind). Back on air, the phone reads a new snapshot and applies on top the
  events that arrived meanwhile. Events lost while offline are therefore repaired.

## Limits per stage

| Stage | Limit | What happens at the limit |
|---|---|---|
| LiveKit Cloud Build (free) | 100 connections per project, 5,000 participant-min and 50 GB per month | Fine for building and a closed test. Move to the VPS before public launch |
| One self-hosted VPS (2–4 vCPU) | CPU and network bound; estimate a few hundred concurrent viewers (to confirm with a load test) | Add a bigger server or a second node with Redis |

## Self-hosted LiveKit at launch (checklist for later)

- Domain `live.<your-domain>` and `turn.<your-domain>`, Let's Encrypt certificates.
- Open ports: 443 (TLS/TURN), 7881/TCP, 50000–60000/UDP; 7880 behind the TLS proxy.
- Docker with host networking; `use_external_ip: true`.
- Webhooks to the Edge Function `livekit-webhook`.
- Load test before announcing (for example with LiveKit's `lk load-test`).

## Not in launch scope

Recording/replays (ADR 0013), co-hosts, auctions with timed bids. If auctions are
added, bids are accepted only by an Edge Function, never by the app.

## Seller's second phone (P4-04)

- A live on air opens from Go Live as **the camera** (this phone broadcasts) or as
  **controls** (`/seller/control/:liveId`): no camera, the same live shop, pin, next
  product, auction and flash-sale panels, buyers, offers, chat and audience, plus the
  live's orders. Every action is a server call, so both phones stay in step.
- When the controls phone joins the room it asks `livekit-token` for
  `role: "control"`: identity `<seller>:control` (never the camera's identity, so it
  cannot replace the camera), no publishing, hidden. `livekit-webhook` leaves it out
  of the viewer count.

## Seller face mask

Android only for now; the button is hidden on iOS. Decision, alternatives and limits:
`adr/0020-seller-face-mask.md`.

```mermaid
flowchart LR
    C[Camera frame] --> P[Find heads: pose, up to 2]
    P --> F[Face points on each head crop]
    F -->|found| D[Draw cartoon face]
    F -->|not found| H[Fit to 11 head points] --> D
    D --> S[Encoder and seller preview]
```

- Runs on the seller's phone, on the camera track, before encoding: LiveKit and the
  viewers only ever receive the masked picture. Simulcast is unchanged.
- Each frame waits for its mask. A slow phone sends fewer frames, never an unmasked one.

| Case | What viewers see |
|---|---|
| Head lost for under 3 s | Mask held in its last place, enlarged |
| No head for over 3 s | Picture as it is; the seller sees a warning (scope 18.4, v1.9) |
| One picture fails | That picture is replaced by the last masked one |
| Errors for over 2 s, or the mask cannot start | Last masked picture (or black) stays, sound continues; the seller sees why and can try again |
| Camera switch, or camera off then on | Mask is back on the new track before it is sent; if that fails, no video is sent |

Release needs the ADR's pass mark on a real low-end phone: at least 15 fps at 720p (or a
smaller capture size), no visible face in 5 minutes, no thermal shutdown in 30 minutes.

## Pre-live test and rehearsal (P4-06)

- `DeviceCheckService` opens a local camera preview and the microphone, and
  times a request to the backend's `/auth/v1/health`. It never joins a LiveKit
  room. Mock mode uses `FakeDeviceCheckService`.
- The test picks the camera side and the starting capture size (720p, 540p or
  360p from the round trip) and keeps them in `liveCaptureProvider(liveId)`;
  `LiveKitStreamService` publishes with them. Simulcast, dynacast and adaptive
  stream still adapt the quality during the live.
- Rehearsal is client-only state (`Rehearsal` notifier over the pure functions
  in `live/domain/rehearsal.dart`): no repository, no data channel, no server.

## Seller voice commands (P4-09 to P4-11, ADR 0019)

Not built yet: P4-11 opens only if the recognition test (P4-10) passes.

- Audio comes from the seller's LiveKit microphone track (`addAudioRenderer`, 16 kHz
  mono), never from a second recorder. Recognition runs in its own isolate.
- The renderer must be added again after unmute, after a change of input device and
  after a reconnect that replaces the track. Frames are dropped while the microphone is
  muted: on Android they keep coming even when the track is only disabled.
- Video comes first. Voice stops itself when it falls more than 2 s behind, when the
  encoder reports `cpu` as its limit for 10 s, on memory pressure, or if it crashes.
- What was heard shows on the seller's phone only for 3 seconds. Nothing goes on the
  data channel before that; afterwards the usual `item.updated` and `item.pinned`
  events are sent, so there is no new topic.
