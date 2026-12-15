# ADR 0012: Server code

- Status: accepted
- Date: 2026-12-14
- Decided by: owner ("OK to all" on the minimum-cost plan)
- Options compared: see `../options.md`

## Decision

Supabase Edge Functions (TypeScript/Deno): LiveKit token, LiveKit webhook, R2 upload URL, Buy Now and pinning, push sending. No own API server.

## Why

500,000 invocations/mo free; short tasks only.

## Rejected for now

Go service, NestJS, Serverpod.
