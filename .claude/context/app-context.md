# Souk Live: shared app context

Single source of truth for every agent in `.claude/agents/`. Every agent reads this file
before it starts work. Change the product here, not inside each agent.

> The owner-validated product scope is `docs/scope.md` (14 Dec 2026). Where this file
> differs from it (for example the item check below, now dropped), `docs/scope.md` wins.
> This file is updated to match it through the normal workflow.

## Product in one line

A live-commerce marketplace for Tunisia (in the spirit of Whatnot): sellers sell mainly
through **live video streams**, buyers watch, ask and buy in real time.

## Accounts

- **Buyer** and **seller** both have accounts. One person can be both; the role is a
  capability on the account, not a separate login.
- **Seller profile**: public page with bio, rating, followers, past and upcoming lives,
  and **articles** (catalogue items that can also be sold outside a live).

## Core feature: selling in a live stream

1. **Prepare (item check, mandatory).** Before every live, the seller checks each item
   they plan to sell: photo, title, price, size/variant, condition, quantity in stock.
   An item that is not checked for *this* live cannot be shown or pinned during it, and
   the "Go live" button stays disabled until the seller has at least one checked item.
2. **Go live.** The seller publishes camera + mic. Buyers join as viewers.
3. **Pin an item.** The seller pins a checked item; buyers see its card over the video.
4. **Buyer requests.** Buyers tap to request the pinned item (or ask a question). Each
   request goes into the seller's **request queue**.
5. **Manage requests, confirm later.** In the live, the seller can accept, put on hold,
   or reject a request in one tap without leaving the stream. Held requests are kept and
   the seller confirms them **after** the live from the studio. Nothing is lost if the
   app or network drops.
6. **End live.** Summary: requests confirmed / held / rejected, items sold, viewers.

## Buyer discovery

Buyers browse lives (live now and scheduled) and **filter and search**: text search,
category, price range, status (live now / upcoming), seller, and sort (viewers, newest).
Filtering and search run on the server with pagination; the app never downloads
everything to filter locally.

## Non-negotiable quality goal

The app must stay **stable while streaming**: video keeps playing through weak 3G/4G,
network switches and brief drops; chat or request traffic never freezes the video; the
seller's requests are never lost.

## Language of the UI

All user-facing copy is **Tunisian dialect written in Latin letters (Arabizi)**, with the
usual number-letters: `3` = ع, `5` = خ, `7` = ح, `9` = ق, `8` = غ, `2` = ء.
Examples: `a7mar` (red), `asfar` (yellow), `haw` (here it is), `kifach` (how),
`9a3ed` (in progress / currently), `n7eb nechri` (I want to buy), `taw` (now),
`mte3i` (mine), `sa7a` (well done).
Code, identifiers, comments and commit messages stay in English.

## Validated architecture (14 Dec 2026)

Minimum-cost launch, Android first: Flutter + Supabase Free (Postgres, Auth with Google
sign-in, Edge Functions) + LiveKit (free cloud while building, self-hosted at launch) +
Cloudflare R2 for photos + Firebase (push, crashes) + cash on delivery.
Details: `docs/architecture/README.md`. Owner's open points:
`docs/architecture/09-open-decisions.md`.
