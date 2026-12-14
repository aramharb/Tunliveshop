# ADR 0001: Client architecture

- Status: accepted
- Date: 2026-12-14
- Decided by: owner ("OK to all" on the minimum-cost plan)
- Options compared: see `../options.md`

## Decision

Feature-first layered MVVM with Riverpod 3 (codegen), go_router, freezed.

## Why

Already in the repo; scoped rebuilds protect the live video; light for a small team.

## Rejected for now

Full Clean Architecture, BLoC, GetX/Provider.
