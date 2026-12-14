# ADR 0007: File storage

- Status: accepted
- Date: 2026-12-14
- Decided by: owner ("OK to all" on the minimum-cost plan)
- Options compared: see `../options.md`

## Decision

Cloudflare R2 free tier (10 GB, free egress) for item photos, uploaded through presigned URLs from an Edge Function; photos compressed on the phone.

## Why

Supabase Free has 1 GB files / 5 GB egress; R2 downloads are free.

## Rejected for now

Supabase Storage, Firebase Storage, S3 + CloudFront.
