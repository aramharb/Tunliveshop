# ADR 0005: Realtime live events

- Status: accepted
- Date: 2026-12-14
- Decided by: owner ("OK to all" on the minimum-cost plan)
- Options compared: see `../options.md`

## Decision

LiveKit reliable data channel during the live; every purchase and pin persisted in Postgres through Edge Functions; clients re-sync from Postgres after reconnect.

## Why

No second socket during the live; database keeps purchases safe; idempotent client UUIDs.

## Rejected for now

Supabase Realtime in the live, Firebase listeners, own WebSocket server, Ably/Pusher.
