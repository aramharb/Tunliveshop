# ADR 0008: Search and filtering

- Status: accepted
- Date: 2026-12-14
- Decided by: owner ("OK to all" on the minimum-cost plan)
- Options compared: see `../options.md`

## Decision

Postgres full-text + pg_trgm with an Arabizi spelling normaliser; server-side, paginated.

## Why

No extra service, $0.

## Rejected for now

Typesense (later), Meilisearch, Algolia, Elasticsearch.
