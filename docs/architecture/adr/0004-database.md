# ADR 0004: Database

- Status: accepted
- Date: 2026-12-14
- Decided by: owner ("OK to all" on the minimum-cost plan)
- Options compared: see `../options.md`

## Decision

PostgreSQL (Supabase).

## Why

Transactions for stock and orders, joins, full-text search, row-level security.

## Rejected for now

Firestore, MongoDB.
