# Souk Live: shared app context

Single source of truth for every agent in `.claude/agents/`. Every agent reads this file
before it starts work. Change the product here, not inside each agent.

> The owner-validated product scope is `docs/scope.md` (14 Dec 2026). Where this file
> differs from it, `docs/scope.md` wins. The feature plan is `docs/backlog.md`.

## Product in one line

A live-commerce marketplace for Tunisia (in the spirit of Whatnot): sellers sell mainly
through **live video streams**, buyers watch, ask and buy in real time.

## Accounts

- **Buyer** and **seller** both have accounts. One person can be both; the role is a
  capability on the account, not a separate login.
- **Seller profile**: public page with bio, rating, followers, past and upcoming lives,
  and **articles** (catalogue items that can also be sold outside a live).

## Core feature: selling in a live stream

1. **Prepare products.** Each product has an automatic code (`#001`, unique per
   seller), a selling method (fixed price or auction), a price and a quantity. There is
   no item check (dropped, scope 18.2).
2. **Go live.** The seller publishes camera + mic. Buyers join as viewers.
3. **Pin a product.** Only a product with a code, a price and a quantity can be pinned;
   buyers see its card over the video.
4. **Buy Now.** Buyers press "Echri taw". The first presses get the units, reserved
   atomically; once the stock is gone, up to 2 more buyers wait in line as backups.
   Later presses are told it is sold out.
5. **First 3 in order.** The seller sees, per product, the buyers in the order they
   pressed. If the first does not confirm, the seller passes the unit to the next one in
   one tap, in the live or after it from the studio. Nothing is lost if the app or
   network drops.
6. **Auctions, orders, COD checkout** follow in Phase 1 (`docs/backlog.md`).

## Buyer discovery

Buyers browse lives (live now and scheduled) and **filter and search**: text search,
category, price range, status (live now / upcoming), seller, and sort (viewers, newest).
Filtering and search run on the server with pagination; the app never downloads
everything to filter locally.

## Non-negotiable quality goal

The app must stay **stable while streaming**: video keeps playing through weak 3G/4G,
network switches and brief drops; chat or request traffic never freezes the video; the
seller's sales are never lost.

## Language of the UI

All user-facing copy is **Tunisian dialect written in Latin letters (Arabizi)**, with the
usual number-letters: `3` = ع, `5` = خ, `7` = ح, `9` = ق, `8` = غ, `2` = ء.
Examples: `a7mar` (red), `asfar` (yellow), `haw` (here it is), `kifach` (how),
`9a3ed` (in progress / currently), `echri taw` (buy now), `taw` (now),
`mte3i` (mine), `sa7a` (well done).
Code, identifiers, comments and commit messages stay in English.

Since 27 Dec 2026 (scope 18.1) the app also speaks Arabic (right to left), French and
English. Tounsi stays the default and the template (`app_aeb.arb`); the user picks the
language on the login screen or later in the profile.

## Validated architecture (14 Dec 2026)

Minimum-cost launch, Android and iOS (iOS built on GitHub's free macOS runner, ADR 0018): Flutter + Supabase Free (Postgres, Auth with Google
sign-in, Edge Functions) + LiveKit (free cloud while building, self-hosted at launch) +
Cloudflare R2 for photos + Firebase (push, crashes) + cash on delivery.
Details: `docs/architecture/README.md`. Owner's open points:
`docs/architecture/09-open-decisions.md`.
