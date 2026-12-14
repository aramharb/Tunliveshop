# ADR 0011: Push notifications

- Status: accepted
- Date: 2026-12-14
- Decided by: owner ("OK to all" on the minimum-cost plan)
- Options compared: see `../options.md`

## Decision

Firebase Cloud Messaging on the free Spark plan; sent from an Edge Function with the FCM HTTP v1 API.

## Why

Free on all plans; official firebase_messaging.

## Rejected for now

OneSignal, direct APNs.
