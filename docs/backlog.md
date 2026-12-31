# FripiLive backlog

Written by the `planner` agent from `docs/scope.md` v1.0 on 14 Dec 2026;
updated for v1.1 on 22 Dec 2026 (18.5, seller voice commands: P4-09 to P4-11).
Statuses: todo, in progress, done, blocked, not planned.
Everything is built on the fake backend (mock mode) plus backend as code in `supabase/`
until the owner gives real keys (P1-15).

## Alignment

| ID | Feature | Scope refs | Depends on | Done when | Status |
|---|---|---|---|---|---|
| F-00 | Align Milestone 1 to the scope: products get an automatic code and a selling method; the 5-point check is replaced by the pin rule (code, method, price, quantity); buyer requests become Buy Now with atomic reservation, and the seller sees the first 3 buyers per product in order and can pass to the next one | 2.3, 2.8, 3.6, 4.3, 18.1, 18.2 | — | Tests: second buyer on a 1-unit product is a backup, not a sale; pass-to-next moves the reservation; pin refused without a price. Item check gone from code and rules | done (15 Dec) |
| F-01 | iOS: architecture decision (ADR) for the low-cost iOS route, and an unsigned iOS build in CI | 1, 18.2 | — | ADR 0018 accepted; CI has an iOS build job on GitHub's Mac runner | done (15 Dec) |

## Phase 1 — Core MVP (live commerce)

| ID | Feature | Scope refs | Depends on | Done when | Status |
|---|---|---|---|---|---|
| P1-01 | Buyer and seller profile: username, profile picture, +216 phone number, delivery addresses (24 governorates and delegations), default address | 3.1, 1 | F-00 | Address form validates +216 numbers and a governorate; addresses listed and editable | done (15 Dec) |
| P1-02 | Seller shop: name, logo and cover, description, categories, contact, location, delivery fees per governorate, policies; public shop page with products and lives | 2.2, 3.3 (view) | P1-01 | Seller saves a shop; buyer opens the shop page from a live | done (15 Dec) |
| P1-03 | Product inventory: create, edit, duplicate, activate/deactivate, delete unsold, drafts, condition, size/colour, photos, quantity, fixed price or auction start price, search by name or code, filters, available/reserved/sold counts, sold out automatically | 2.3 | F-00 | Codes stay unique per seller; delete refused for a sold product; filters work | done (15 Dec) |
| P1-04 | Live preparation: immediate or scheduled live, title, description, category, tags, cover, product list in presentation order, edit, cancel or reschedule | 2.4 | P1-03 | Seller schedules a live with ordered products and reorders them | done (15 Dec) |
| P1-05 | Broadcast controls: viewer count, elapsed time, switch camera, mute, camera on/off, connection quality, reconnect message, end with confirmation | 2.6, 3.4 | F-00 | Controls work in mock mode; ending asks for confirmation | done (15 Dec) |
| P1-06 | Live shop: inventory sheet over the video with Buy Now, Auction and Sold tabs, search by name or code, add or import a product during the live, pin/unpin, next product, real-time availability | 2.7, 3.5 | P1-03, P1-04 | Seller pins from the sheet without leaving the video; buyer buys a non-pinned fixed-price product | done (15 Dec) |
| P1-07 | Live auctions: start price, minimum increment, duration, last-second extension, Sudden Death, one auction at a time, server-checked bids and deadline, winner gets a reservation, restart unsold | 2.9, 3.7 (bids), 4.3 | P1-06 | Tests: late bid extends standard auction and not Sudden Death; lower bid refused; winner reserved | done (15 Dec) |
| P1-08 | Live chat and reactions: comments, seller messages, pinned message, reactions, purchase and bid events in the chat | 2.12 (comments), 3.4 | P1-05 | Comments and purchase events show live for both sides | done (15 Dec) |
| P1-09 | Real-time sync: pinned product, price, quantity, bids, countdown, viewer count over the LiveKit data channel with re-sync after reconnect | 4.2 | P1-06, P1-07 | Test: re-sync after a dropped connection restores state | done (15 Dec) |
| P1-10 | Bundled orders: purchases and auction wins of one buyer in one live grouped into one order; buyer sees the running total during the live; seller sees orders by live and by buyer | 3.8, 2.15 (grouping), 10 | P1-06, P1-07 | Test: 2 purchases + 1 auction win make one order with the right subtotal | done (15 Dec) |
| P1-11 | COD checkout: recipient, governorate, delegation, address, second phone, instructions, delivery fee from the shop, total in TND, confirm | 3.9 | P1-01, P1-02, P1-10 | Order total = subtotal + delivery fee; confirm moves it to "awaiting seller confirmation" | done (15 Dec) |
| P1-12 | Order lifecycle (part 1): statuses 1 to 3 and expiry of unconfirmed reservations; buyer order list and details; seller confirms or cancels with a reason | 11, 2.15 (confirm), 3.10 (view) | P1-11 | Test: expired reservation returns stock and passes to the next buyer in line | done (15 Dec) |
| P1-13 | Navigation per scope: buyer Home, Discover, Following, Orders, Profile; seller Hub, Stock, Go Live, Orders, Profile | 14 | P1-03, P1-12 | Both bottom bars match section 14 | done (15 Dec) |
| P1-14 | Backend as code for Phase 1: tables, RLS, RPCs for buy now, bids, orders; Edge Functions updated | 4.3, 16 | P1-12 | Migration runs on a local Postgres; RPC tests pass | done (15 Dec) |
| P1-15 | Wire the real backend (Supabase, LiveKit, Firebase, R2) | 16 | P1-14 | Needs the owner's keys and accounts | blocked: needs keys |

## Phase 2 — Business operations

| ID | Feature | Scope refs | Depends on | Done when | Status |
|---|---|---|---|---|---|
| P2-01 | Order lifecycle (part 2): preparing, ready, shipped, out for delivery, delivered, completed; failed, refused, returning, returned; cash collection and settlement status kept separate | 11, 2.16 | P1-12 | Each transition allowed only from the right status (tests) | done (16 Dec) |
| P2-02 | Seller order dashboard: search by buyer, phone, order number, code; filters; notes; packing list; partial cancellation; CSV export | 2.15 | P2-01 | CSV export matches the filtered list | done (16 Dec) |
| P2-03 | Delivery management (manual): delivery fees per zone, free-delivery rule, split or group packages, shipment reference, tracking number, label as PDF, refused and failed deliveries, cash expected vs collected, record external settlements | 2.16 | P2-01 | Reconciliation shows cash awaiting settlement | done |
| P2-04 | Delivery company integrations | 2.16 | P2-03 | Needs the owner to pick partners and contracts (section 17) | blocked: owner decision |
| P2-05 | Shipment tracking for buyers and order receipt confirmation | 3.10 | P2-03 | Buyer sees each status change | done |
| P2-06 | Cancellations, returns and disputes: requests, reasons, photos, statuses, offline refunds recorded | 3.11, 2.15 | P2-01 | Return request flows to the seller and back | done |
| P2-07 | Financial dashboard: order values, delivered revenue, cash awaiting settlement, expenses, discounts, canceled/refused/returned values, periods, export | 2.17 | P2-03 | Totals match the orders in tests | done |
| P2-08 | Seller verification: apply, submit documents, track status (the owner reviews by hand, section 18.2) | 2.1, 4.5 | P1-02 | Seller sees pending, approved or refused | done |
| P2-09 | Basic seller analytics and post-live summary | 2.13, 2.14, 2.18 (basic) | P1-10 | Summary lists sold, unsold, buyers, order value | done |
| P2-10 | Push notifications (FCM, free): followed seller live, purchase, outbid, order status | 3.15, 2.3 (low stock) | P1-12 | Notification events written by the backend; device push needs keys | done (in-app list and switches; phone push waits for the Firebase keys, M4) |

## Phase 3 — Community and growth

| ID | Feature | Scope refs | Depends on | Done when | Status |
|---|---|---|---|---|---|
| P3-01 | Follow sellers, Following feed, bookmarks of products and lives, saved searches, sharing links | 3.2, 3.3 | P1-13 | Following tab shows followed sellers' lives | done (share links use a placeholder web address until the owner picks one) |
| P3-02 | Home feed and discovery: live now, upcoming, popular, trending and new sellers, categories, filters by location, rating, format | 3.2 | P3-01 | Filters run on the server, paginated | done |
| P3-03 | Recommendations and seller ranking | 4.4, 2.19 | P3-02, P3-05 | Ranking uses rating, deliveries, cancellations | done |
| P3-04 | Private messaging between buyers and sellers, block and report | 2.20, 3.14 | P1-12 | Conversation per order works | done |
| P3-05 | Ratings and reviews after delivery, seller replies, reports | 3.12, 2.19 | P2-01 | Review only after delivery (test) | done (owner hides reported reviews by hand) |
| P3-06 | Flash sales | 2.10 | P1-06 | Price returns when the timer ends (test) | done |
| P3-07 | Coupons and buyer price offers (accept, reject, counter) | 2.10, 3.5 | P1-10 | Coupon rules checked on the server | done |
| P3-08 | Giveaways | 2.11 | P1-08 | Rules need the owner's legal check (section 17) | blocked: owner decision |
| P3-09 | Loyalty points, badges, seller loyalty programs | 3.13, 2.19 | P3-05 | Points never convertible to money | done |
| P3-10 | Audience tools: viewer list, filters for questions and buyers, hide comments, blocked words, mute, block, verified-only buying, polls | 2.12 | P1-08 | Muted viewer cannot comment (test) | done |
| P3-11 | Advanced audience and seller analytics | 2.13, 2.18 | P2-09 | Conversion rate shown per live | done |
| P3-12 | Trust and fraud: duplicate accounts, suspicious bids, repeated refusals, reliability indicators, purchase limits, rate limiting, audit log | 4.5, 12 | P2-01 | Reservation limit enforced (test) | done (owner reviews flags and appeals by hand) |

## Phase 4 — Advanced functionality

| ID | Feature | Scope refs | Depends on | Done when | Status |
|---|---|---|---|---|---|
| P4-01 | Automatic bidding (max bid) | 3.7 | P1-07 | Auto-bid outbids by the increment up to the max (test) | done |
| P4-02 | Pre-bidding on upcoming auctions | 2.9, 3.7 | P1-07 | Pre-bid becomes the opening bid (test) | done |
| P4-03 | Live recordings, video receipts, clips | 2.6, 2.14, 4.6 | P1-15 | Costs storage money and needs the owner's retention decision | blocked: costs money |
| P4-04 | Multi-device seller controls | 15 | P1-09 | Second device pins and sees orders | done |
| P4-05 | Advanced delivery bundling | 15 | P2-03 | Purchases from several lives of one seller can join one package | done |
| P4-06 | Pre-live tech test and private rehearsal mode | 2.5 | P1-05 | Rehearsal purchases never create orders | done |
| P4-07 | Recurring lives and interested-buyer count | 2.4 | P3-01 | Weekly live repeats | done |
| P4-08 | Web seller dashboard | 1, 18.2 | Phase 2 | After the phone apps | done (hosting waits on the owner) |
| P4-09 | Voice commands, architecture decision (ADR): on-device speech engine, French model, licence, one-time model download, audio path from the LiveKit microphone track | 18.5, 18.1 (cost) | P1-05 | ADR accepted and covers all five points for Android and iOS; the licence of the engine and the model allows free commercial use, with the source linked; the ADR sets the pass mark for P4-10 (share of commands fully right, share of wrong commands accepted, delay) | done (22 Dec) |
| P4-10 | Voice commands, small recognition test: Tunisian speakers saying codes, prices, quantities and "suivant" in French, with live background noise (gate for P4-11) | 18.5 | P4-09 | The chosen model has run on a phone on recordings of several Tunisian speakers, with and without live noise; results are written in the ADR against its pass mark; `done` only if the pass mark is met, otherwise `blocked` and back to the owner | in progress |
| P4-11 | Voice commands in the seller live screen: one-time model download, "code 25, prix 15 dinars, quantité 3" fills in and pins an existing product, "suivant" does the same as "Elli ba3dou", what was heard is shown first and can be cancelled | 18.5, 2.7 | P4-10, P1-06 | Tests: the example phrase sets the price and quantity of the existing product #025 and pins it, and "suivant" moves to the next product; an unknown code creates and pins nothing; a cancelled command changes nothing and is never sent to buyers | todo |
| P4-12 | Seller face mask: a cartoon face over the seller's own, before and during the live (Android; iPhone later) | 18.4 | P1-05, P4-06 | Only the face is covered, never the whole picture; no raw picture leaves the mask after an error (test); the seller sees why the mask stopped and can retry (test); at least 15 fps on a low-end phone (ADR 0020) | built; changed on 29 Dec 2026 after the owner's phone test, waiting for a second test |
| P4-13 | Language choice: Tounsi, Arabic, French or English, picked at login and later in the profile; Arabic right to left | 1, 18.1 | — | Same texts, placeholders and plurals in the four files (test); the choice is kept after a restart (test) | built, waiting for the owner's review |
| P4-14 | Buyer navigation: Accueil (product feed, photos of a product change by themselves), Live, Lawwej, Commandes, Profil; product page without a buy button; followed sellers and the saved page in the profile | 14, 3.2, 3.3 | P1-13, P3-01, P3-02 | The bar matches section 14; drafts, inactive, sold-out and live-only products never show in the feed (SQL and Dart tests); following a seller adds them to the profile (test); photos change only on screen and never with reduced motion (test); an auction shows its price as a starting price; an old list is checked again when the buyer comes back, without a timer; a failed load is never shown as an empty list; every button has an effect and what is shown equals the stored data (tests) | built, waiting for the owner's review |
| P4-15 | Large choice of categories with subcategories, tags ticked by the seller on products and lives, buyer search and filters by product name, description, category and tag | 18.6, 2.3, 2.4, 3.2 | P1-03, P1-04, P3-02 | Every category and tag has a name in the four languages (test); a word found only in a description or a tag finds the product (Dart and SQL tests); no tag is typed | built, waiting for the owner's review |
| P4-16 | Shop page like Accueil (products grid with changing photos and prices, then "3al boutique"), and a product page with tags, seller location, delivery price, "Echri taw" and "Proposi soum" | 14, 2.2, 3.3, 3.5, 3.6 | P4-14, P4-15, ADR 0021 | A 30-product shop loads more on scroll, only that seller's products (SQL and Dart tests); both buttons work from the product page, and never show for an auction, live-only, inactive, sold-out or own product (test); everything of the old shop page can still be reached (test) | built, waiting for the owner's review |
| P4-17 | Live tab as a swipe feed: lives on air one per screen, swipe up for the next, the live on screen plays in place, the others show a preview; top bar with search, categories, subcategories, filter sheet, filters in use, messages; upcoming lives and seller lists in a sheet from the bar and from the last page | 14, 3.2 | P4-14, P4-15 | Only the live on screen is joined, and none while another tab shows (test); every filter of the bar narrows the feed (test); a new filter starts from the first live and a reload stays on the live being watched; upcoming lives and sellers still open (test) | built, waiting for a test on a real phone |
| P4-18 | Product tickets: the seller's stock and the buyer's shop page show one ticket per product (photo, code, name, price, details); the seller's ticket adds the three counts, edit, delete (asks first) and the menu; the buyer's adds "Echri taw" and the bookmark | 2.3, 14 | P4-16 | The code is never cut (test); delete asks first and never deletes a product sold or held (test); the shop feed sends the ticket details and still only products on sale (SQL and Dart tests); every buyer button does something (test) | built, waiting for a test on a real phone |
| P4-19 | Buyer live room like the seller's: full-screen video, controls over it; top bar (back, seller and Follow, live badge), viewers, timer and connection pills, side column (shop, my order, share, sound, settings), comments in a see-through box with the comment box, product and buyer buttons at the bottom | 14 | P4-17 | Video fills the room; no seller controls; every buyer button still works (tests); in the swipe feed a swipe over the comments, side column or product moves to the next live (test); nothing overflows on a short phone (test) | built, waiting for a test on a real phone |
| P4-20 | Location default: Accueil, Live and Lawwej open on the governorate of the buyer's default address; the buyer's own pick, or every governorate, then stays; no address, or nothing found there, shows every governorate | 14, 3.2 | P4-14, P4-17 | One query on opening, for that governorate, ticked in the sheet; follows a new address until the buyer picks; an empty default widens and a picked one does not (tests) | built, waiting for a test on a real phone |
| P4-21 | Recommendations from each buyer's own searches and views: searches and opened products, lives and shops are kept (mock and SQL, buyer's own data only, 90 days, 300 steps, cleared from the profile); "Lik inti" row on the Accueil and history in the Live tab order; best sellers' new products for a new buyer | 3.2, 4.4, 14 | P3-03, P4-14, P4-17, P4-20 | Own products, unknown targets and repeats within 30 s are not kept; nobody reads or writes another buyer's history (SQL tests); the order follows category, tags, size, seller, words, price and newness, at most 3 per seller, a product opened today and bought products never show (Dart and SQL tests); clearing empties the history (tests) | built, waiting for the owner's review |
| P4-22 | Mini boutique for buyers: a buyer who is not a seller sells up to 5 items without applying; found in Lawwej, on the Accueil by category, and in "Lik inti"; always after sellers' products, ordered by the lister's buyer score | 18.8, 14 | P3-09, P4-15, P4-16, P4-20, P4-21, ADR 0022 | The ten test groups of ADR 0022 pass (SQL and Dart) | built, waiting for a test on a real phone |
| P4-23 | Scores, public money figures, buyer reports of a seller and the admin screen (mock/dev builds only) | 18.7 | P3-05, P3-12 | Scoring rules, ledger, reports, admin rights and closed-seller refusals tested; the backend waits for the admin sign-in decision | built in mock mode, waiting for the owner's review |

## Not planned (owner decisions)

- Phone OTP and SMS (2.1, 3.1, 3.9, 4.5, 12): not built, section 18.1.
- Monetization (17): owner decision.
