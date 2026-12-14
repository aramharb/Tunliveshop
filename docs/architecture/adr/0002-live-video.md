# ADR 0002: Live video

- Status: accepted
- Date: 2026-12-14
- Decided by: owner ("OK to all" on the minimum-cost plan)
- Options compared: see `../options.md`

## Decision

LiveKit. Development and closed test on LiveKit Cloud Build (free: 5,000 participant-min, 50 GB, 100 connections per month). Public launch on self-hosted LiveKit on one small EU VPS.

## Why

Sub-second WebRTC, official Flutter SDK (livekit_client), same app code on cloud and self-hosted, traffic included with the VPS.

## Rejected for now

LiveKit Cloud Ship/Scale, Agora, Amazon IVS (no Flutter SDK), Mux (5 s+ delay).
