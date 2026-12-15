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

| Topic | Sender | Payload (JSON) |
|---|---|---|
| `purchase.new` | buyer | `{id, liveId, itemId, buyerId, position, status}` |
| `purchase.status` | seller | `{id, status}` |
| `item.pinned` | seller | `{itemId}` |
| `chat.message` | anyone | a `live_chat_lines` row, after the insert (P1-08) |
| `reaction` | anyone | `{type}` (`heart`/`fire`/`laugh`/`wow`); taps are batched and only the total is stored with `add_reactions` (P1-08) |

Persisted topics are written to Postgres first through Edge Functions; the data
channel only speeds up delivery.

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
