# ADR 0006: Authentication

- Status: accepted
- Date: 2026-12-14
- Decided by: owner ("OK to all" on the minimum-cost plan)
- Options compared: see `../options.md`

## Decision

Supabase Auth with native Google sign-in only at launch. Email OTP after a custom SMTP is set up; phone OTP when SMS cost is accepted; Apple sign-in with iOS.

## Why

$0; every Android user has a Google account; Supabase built-in email is limited to 2 emails/hour.

## Rejected for now

Phone OTP now, Firebase Auth, custom JWT, Auth0/Clerk.
