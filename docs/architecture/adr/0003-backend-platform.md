# ADR 0003: Backend platform

- Status: accepted
- Date: 2026-12-14
- Decided by: owner ("OK to all" on the minimum-cost plan)
- Options compared: see `../options.md`

## Decision

Supabase Free (two projects: dev and prod). Pro ($25/mo) at the first limit: 500 MB DB, 5 GB egress/mo, 200 realtime connections.

## Why

Postgres, auth, realtime, functions in one; official supabase_flutter; $0 at launch.

## Rejected for now

Firebase, custom NestJS/Go, Serverpod, Appwrite/PocketBase.
