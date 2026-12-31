# 04 · Backend and data

## Data model (Postgres)

```mermaid
erDiagram
  profiles ||--o{ items : sells
  profiles ||--o{ lives : hosts
  lives ||--o{ live_items : includes
  items ||--o{ live_items : "shown in"
  lives |o--o{ purchases : "receives (none if direct)"
  items ||--o{ purchases : "bought as"
  profiles ||--o{ purchases : makes
  lives ||--o{ auctions : runs
  auctions ||--o{ bids : receives
  lives ||--o{ live_messages : "chat of"
  lives |o--o{ orders : "one per buyer (none if direct)"
  orders ||--o{ purchases : bundles
  items ||--o{ price_offers : "offered on"
  price_offers |o--o{ messages : "shown as"
  profiles ||--o{ follows : follows
  profiles ||--o{ reports : files
  profiles ||--o{ device_tokens : owns
```

| Table | Key columns |
|---|---|
| `profiles` | `id` (= auth user), `display_name`, `username` (unique), `avatar_path`, `city`, `is_seller` (not user-editable), `bio`, `created_at` |
| `items` | `id`, `seller_id`, `code` (auto, unique per seller), `selling_method` (`fixed_price`/`auction`), `title`, `description`, `category`, `price_millimes` (int), `stock`, `size`, `color`, `condition` (new or second-hand), `photo_paths[]`, `search` (tsvector), `created_at`, `status` (draft/active/inactive), `live_only`, `sold_count` |
| `lives` | `id`, `seller_id`, `pinned_message_id` (chat), `title`, `description`, `category`, `tags[]` (max 10, lower case), `cover_path`, `status` (`scheduled`/`live`/`ended`/`cancelled`), `pinned_item_id`, `scheduled_at` (not in the past), `started_at`, `ended_at`, `viewer_count` |
| `profile_contacts` | `user_id`, `phone` (`+216…`, owner only) |
| `addresses` | `id`, `user_id`, `label`, `recipient_name`, `phone`, `second_phone`, `governorate` (24), `delegation`, `street`, `instructions`, `is_default` (one per user, kept by trigger) |
| `shops` | `seller_id` (PK), `name`, `description`, `logo_path`, `cover_path`, `categories`, `conditions` (`item_condition[]`: new, second-hand, both or empty), `contact_phone`, `governorate`, `city`, `default_delivery_fee_millimes`, policies |
| `shop_delivery_fees` | `seller_id`, `governorate`, `fee_millimes` (`delivery_fee_for()` falls back to the default) |
| `live_items` | `live_id`, `item_id`, `position` (presentation order), `pinned_at` |
| `purchases` | `id` (client UUID, PK), `live_id`, `item_id`, `buyer_id`, `seller_id`, `price_millimes` (at the time of pressing), `position`, `status` (`reserved`/`backup`/`released`), `auction_id` (set for an auction win; the one-per-buyer rule covers Buy Now only), `order_id` (set while reserved), `created_at`, `released_at` |
| `auctions` | `id`, `live_id`, `item_id`, `seller_id`, `start_price_millimes`, `min_increment_millimes`, `mode` (`standard`/`sudden_death`), `started_at`, `ends_at`, `status` (`running`/`sold`/`unsold`), `highest_bid_millimes`, `highest_bidder_id`, `bidder_count`, `winner_purchase_id`; one running auction per live (partial unique index) |
| `live_messages` | `id` (client UUID for comments, PK), `live_id`, `author_id`, `kind` (`comment`/`seller`/`purchase`/`bid`/`auction_won`), `body` (1 to 200 characters for typed lines), `item_id`, `amount_millimes`, `created_at`; read through the view `live_chat_lines` (adds the author's name and the product code) |
| `live_reaction_totals` | `live_id` (PK), `total`; kept apart from `lives` so a burst of hearts does not lock the live's row |
| `bids` | `id` (client UUID, PK, so a retry is stored once), `auction_id`, `bidder_id`, `amount_millimes`, `created_at` |
| `orders` | `id`, `number` (sequence from 10001, shown as FRP-10001), `live_id`, `seller_id`, `buyer_id`, `status` (`open`/`awaiting_seller`/`confirmed`/`expired`/`cancelled`), `created_at`, `updated_at`; one per buyer and live. Its lines are the reserved `purchases` with that `order_id`; the view `order_summaries` adds `subtotal_millimes` and `item_count`. Checkout (P1-11) adds `recipient_name`, `phone`, `second_phone`, `governorate`, `delegation`, `street`, `instructions` (copied from the address), `delivery_fee_millimes`, `checked_out_at`, `confirmed_subtotal_millimes`; the view adds `total_millimes` (cash to pay the courier). A sent order must have all of them. P1-12 adds `seller_confirmed_at`, `closed_at`, `cancel_reason`; one active order per buyer and live (partial unique index), closed ones kept as history with their lines; the view adds `confirm_by` |
| `follows` | `follower_id`, `seller_id` |
| `reports` / `blocks` | reporter, target (user/live/item), reason |
| `device_tokens` | `user_id`, `fcm_token`, `updated_at` |

Money is stored as **integer millimes** (1 TND = 1000 millimes). Never floats.

### Notifications (P2-10)

- `notifications(id, user_id, kind, data jsonb, created_at, read_at, pushed_at)`:
  written only by triggers through `notify_user(user, kind, data)`, which skips a
  group the person switched off in `notification_prefs(user_id, lives, auctions,
  orders, selling)`. Triggers: a live starts (followers), purchase held, outbid,
  auction won, order step (the other party), order request, stock at 1 or less,
  seller application decided. The owner reads their rows and may only set `read_at`.
- `device_tokens.platform` (`android` or `ios`) for the push sender.

### Social (P3-01)

- `follows` only to a seller with a shop; `shops.follower_count` is kept by triggers on
  `follows` so the shop page shows it without reading anyone's follows.
- `bookmarks(user_id, item_id | live_id)`: one product or one live, once each.
- `saved_searches(id, user_id, name, filter jsonb)`: the discovery filter as the app
  sends it, 20 per person (`limitReached`). All three are private to their owner.

### Reviews (P3-05)

- `reviews`: one per order, written by `submit_review` (only its buyer, only once the
  order is delivered or completed), answered by the seller with `reply_review`. Shown
  to everyone unless the owner hid it after a report (`reports.target_type = 'review'`).
- `shops.rating_avg` and `rating_count`: the average of shown reviews, kept by triggers;
  a seller's own edit of the shop leaves them alone.

### Private messages (P3-04)

- `conversations(buyer_id, seller_id)`: one per buyer and shop, with each side's read
  time and the last message time. `messages`: the client's id, text of 1 to 1000
  characters, and an optional product of that shop or order between the two.
- Written only by `send_message` and `read_conversation` (Edge Function `messages`).
  A shop writes first only to a buyer it has an order with; 20 messages a minute per
  sender (`limitReached`); nothing goes through while either side blocked the other
  (`blocked`, `is_blocked_between`). The recipient gets a `message_received`
  notification unless they turned the `messages` group off.
- Reports can point at a message (`reports.target_type = 'message'`); the owner reads
  them in the SQL editor.

### Flash sales (P3-06)

- `flash_sales`: one product of a live at a sale price (percent or amount off), a number
  of sale pieces, a deadline (1 to 60 minutes) and `ended_at` once the pieces are gone
  or the seller stops it. One sale at a time per live (`flashSaleRunning`). Readable by
  signed-in people; written only by `start_flash_sale` and `end_flash_sale`.
- The product's price never changes. `buy_now` takes the sale price while
  `running_flash_sale` finds one, records it on the purchase (`flash_sale_id`) and takes
  one sale piece. So the regular price is back by itself at the deadline: no scheduled
  job needed.

### Discount codes (P3-07)

- `coupons`: a seller's code (3 to 20 letters or digits, unique per seller), percent
  (1 to 90) or amount off, a minimum order, an optional limit of uses in all, once per
  buyer or not, followers only or not, a deadline (1 to 90 days) and `active`. Only the
  seller reads their own codes; written only by `create_coupon` and `set_coupon_active`.
- `checkout_order` takes an optional code. `check_coupon` refuses it (`couponNotValid`,
  `couponMinimum`, `couponFollowersOnly`, `couponUsedUp`) or the order keeps a copy of
  the code and its discount (`orders.coupon_*`). Uses count sent orders only, so a
  cancelled or expired order gives its use back. `order_summaries` has
  `discount_millimes`; the free-delivery threshold looks at the subtotal before it.

### Price offers (P3-07)

- `price_offers`: a buyer's offer on a fixed-price product in a live on air, with the
  seller's counter, a status (pending, countered, accepted, rejected, withdrawn) and a
  24-hour deadline. Each side reads only their own; written only by `make_offer` and
  `answer_offer`.
- Accepting inserts a reserved purchase at the agreed price (`purchases.offer_id`),
  so the order trigger puts it in the buyer's order like Buy now. Notifications
  `offer_received` (seller) and `offer_answered`.

### Buying and offers outside a live (ADR 0021, planned)

- `purchases.live_id`, `orders.live_id` and `price_offers.live_id` may be null: a sale
  made from the shop or product page. Never a backup, an auction win or a flash sale.
  Each direct purchase has its own order; package joining (P4-05) still applies.
- `buy_direct` checks the rules, takes one piece, makes the order and sends it to the
  seller in one transaction, so nothing is held without an address. It refuses
  `priceChanged` when the price moved or the total is above what the buyer saw, and
  `alreadyOrdered` while the same product waits in an unconfirmed order.
- Not sold directly: auction, `live_only`, draft, inactive and sold-out products, the
  seller's own, those of a frozen seller, and a product during its flash sale. A product
  shown in a live on air can be bought from both places, from the same stock.
- `make_direct_offer` writes the offer and a message in the buyer and seller's thread
  (`messages.offer_id`, `offer_event`) with one notification; `answer_offer` does the same
  for each answer. Accepting holds one piece at that price in an `open` order.
- Such an open order expires after the shop's confirmation window, counted from the
  order's creation. A direct purchase cannot be passed on (`lastLine`): the seller cancels
  the order.

### Mini boutique for buyers (ADR 0022, planned)

- A buyer (`is_seller` false) sells from the same `items` table, with no new role. The trigger
  `items_buyer_rules` allows 5 items on sale (`buyerItemLimit`), fixed price only, with a
  category and `items.governorate` (they have no shop to give the location). It locks the
  owner's profile row, so two writes at once cannot pass the limit.
- A piece that comes back when 5 others are on sale returns to stock with the item `inactive`.
  When the owner switches a seller off, `profiles_seller_off` makes their items `inactive`.
- `product_feed` and `search_products` order by seller first, then the lister's buyer score
  (`buyer_points`, internal), then newest; "Lik inti" puts up to 5 buyer items after the
  sellers'. Points are never returned: the feed's cursor carries the last card's tier, owner,
  date and id. In the Accueil without a category, a buyer item shows only if it matches a
  category of the reader's own searches.
- `buyer_points` is the buyer score (scope 18.7), read from `orders`, not the loyalty points
  below: +10 delivered or completed; -10 refused, failed delivery, returned without having been delivered, or
  expired before checkout; it can be negative. The admin's adjustments are added when they
  have a table (18.7's backend is not decided).
- `lives` can be created or edited only by a seller, and `livekit-token` checks it too.
- `send_message` finds who sells from the order, the item or the conversation when one of the
  two has no shop.

### Loyalty (P3-09)

- `loyalty_points`: one line per order, `earned` when it completes (1 point per whole
  dinar paid for products) and `reversed` if it leaves completed. Written only by the
  `orders_loyalty` trigger; each buyer reads their own. Points are never money.
- `loyalty_programs`: one per seller (every N completed orders, a reward). The trigger
  creates a personal code in `coupons` (`buyer_id`, `reward_order_id`) and notifies
  the buyer (`loyalty_reward`). `coupons.returning_only` limits a code to buyers with
  a completed order in the shop.
- `seller_loyalty_stats()`: returning-buyer numbers for `auth.uid()`.

### Audience tools (P3-10)

- `live_viewers`: the app upserts its own row when a live opens and every 30 seconds
  (server times). `live_viewer_list(live)` gives the live's seller who was seen in the
  last 60 seconds, verified or not, and any mute.
- `live_messages.hidden`: a hidden comment is read only by its author and the seller.
- `chat_blocked_words` (100 per seller, one word each), `live_mutes` (5, 15 or 60
  minutes per live): `check_chat_message` refuses `blockedWord`, `muted`, and `blocked`
  when the seller and the viewer blocked each other (message blocks, P3-04).
- `lives.verified_buyers_only`: triggers on `purchases` and `bids` refuse `blocked` and
  `verifiedBuyersOnly`. A verified buyer has a delivered or completed order.
- `live_polls` (2 to 4 answers, counts kept on the row, one open poll per live, closed
  when the live ends) and `live_poll_votes` (one per viewer, can move).

### Live stats and seller analytics (P3-11)

- `live_shares` (one row per person and live): the app adds the sharer's own row when
  they share a live link. The sharer and the live's seller read it; nobody edits it.
- `follows`: a seller can also read the rows of people who follow them, so the app
  can count new followers during a live and over a period.
- Everything else (on-air numbers, conversion per live, top products, the CSV export)
  is worked out in the app from data the seller already reads.

### Trust and fraud (P3-12)

- `trust_settings` (one row, owner edits it): open reservations allowed (10), for a
  restricted buyer (2), and the history window (180 days).
- `buyer_level(uid)`: `new`, `good`, `watch` (1 refused delivery or 2 unconfirmed
  orders), `restricted` (2 refusals or 3 unconfirmed orders) or `blocked`. Refusals are
  read from `order_events`, so a refused order that moved on to returned still counts.
- `account_restrictions` (owner writes, person reads own): `limited`, `blocked`, or
  `none` to lift an automatic restriction; optional end date.
- `check_reservation`: triggers on `purchases` (Buy Now and accepted offers, not
  auction wins) and `bids` refuse `accountRestricted` and `reservationLimit`. Open
  reservations are reserved or backup purchases whose order is still open or awaiting
  the seller. `price_offers` refuses blocked accounts.
- `rate_hits` + `take_rate`: per person and action, a fixed window, refused with
  `tooManyRequests`: purchases 20/min, bids 30/min, comments 20/min, private
  messages 30/min, offers 10/min, reports 10/hour.
- `fraud_flags` (owner only): `new_account_bid` (account under 24 h), `risky_bidder`
  (watch or restricted level), `one_seller_bidder` (bids on 3+ auctions of one seller
  in 30 days, none elsewhere, never bought) and `shared_phone` (an address phone used
  by another account). Flags never stop anything.
- `audit_log` (owner only): purchases (created, status), auctions (created, result)
  and restrictions. Order steps are already in `order_events`.
- `restriction_appeals`: a restricted or blocked person writes one (10 to 500
  characters, one open at a time); the owner answers in SQL.
- `my_trust()`: the person's level, open reservations, limit, restriction end and
  latest appeal status.

### Automatic bids (P4-01)

- `auto_bids` (auction, bidder, max, `seq`): only the bidder reads their row; writes go
  through `set_auto_bid` and `cancel_auto_bid` (Edge Function `auction`, actions
  `autoBid` and `cancelAutoBid`).
- `apply_bid` stores a checked bid and moves the auction (price, leader, bidder count,
  10 s extension). `place_bid` and `set_auto_bid` call `resolve_auto_bids`, which lets
  the automatic bids answer until no other max beats the leader: the leader pays one
  increment over the best other max, never above their own max; equal maxes go to
  the one set first (raising a max counts as new). Bids it places have `bids.auto`.
- An automatic bid whose bidder is blocked or over the reservation limit is dropped
  before it bids. Automatic bids are not counted by the bid rate limit.

### Pre-bids (P4-02)

- `live_items.pre_bidding`: the seller turns it on for an auction product of the live
  (direct write, RLS); the trigger `live_items_pre_bidding` refuses it on a
  fixed-price product and drops the product's pre-bids when it is turned off.
- `pre_bids` (live, product, bidder, max, `seq`): only the bidder reads their row;
  writes go through `place_pre_bid` and `cancel_pre_bid` (Edge Function `auction`,
  actions `preBid` and `cancelPreBid`). `place_pre_bid` refuses `preBiddingOff`, an
  ended live (`liveNotOn`), the seller or a product not for sale (`notForSale`), a
  product whose auction already started (`auctionRunning`), a max out of range
  (`invalidAutoBid`) or under the product price (`bidTooLow`), then runs the usual
  buyer checks and a rate limit of 10 per minute.
- `pre_bid_counts(live)` gives the live's seller how many people pre-bid on each
  product, never the amounts.
- `start_auction` turns the pre-bids that reach the start price into automatic bids,
  oldest first, deletes the pre-bids and calls `resolve_auto_bids`: the best pre-bid
  is the opening bid.

### Delivery packages across lives (P4-05)

- `orders.package_lead_id`: the order whose package this one travels in. At checkout
  (`open` -> `awaiting_seller`) the trigger `orders_join_package` looks for the
  buyer's oldest order of the same seller that leads its own package, has not left
  yet (awaiting the seller, confirmed, preparing, ready) and goes to the same address
  (`same_delivery_address`: governorate, delegation, street, phone, ignoring case and
  spaces). If one is found, the order joins it, pays no delivery fee and takes its
  carrier and tracking number.
- `orders_package_after`: a lead that goes back to open, is cancelled or expires
  before it leaves hands the package to its oldest joined order, which now pays the
  delivery fee (`checkout_fee`); a lead's carrier, tracking number and package count
  are copied to its joined orders.
- The app reads `package_lead_id` from `orders` (the `order_summaries` view was not
  rebuilt). Each order still moves through its own steps.

## Security (row-level security)

- Everyone signed in can read public `profiles`, `items`, `lives`.
- Only the owner writes their `profiles` row, `items` and `lives`. ADR 0022 (planned) adds that
  only a seller writes `lives`, and limits a buyer's items by trigger.
- `live_items`: only the live's seller writes, with their own non-draft products; products can be added while scheduled or live (next position given automatically), other changes only while scheduled.
- `lives`: edited by the seller only while scheduled; `cancel_live()` cancels a scheduled live.
- `purchases`: buyer and seller read their own. **Writes go only through the database
  functions `buy_now` and `pass_to_next`, called by Edge Functions** (FE-32), and
  `close_auction` for auction wins (plus `buy_direct` and `answer_offer`, ADR 0021).
- `auctions` and `bids`: everyone signed in reads them; writes go only through
  `start_auction`, `place_bid` (service role) and `close_auction`. The database clock
  decides the deadline; a standard-mode bid in the last 10 s moves the end to now + 10 s.
- `live_messages`: everyone signed in reads. A person inserts only their own comment
  while the live is on; a trigger trims it, checks 1 to 200 characters and sets the
  kind (`seller` when the seller writes). Sale events are written by triggers on
  `purchases` and `bids`, so nobody can fake one. `pin_message()` (the seller, typed
  lines only) and `add_reactions()` (1 to 20 per call, returns the total) are the only
  other writes.
- `orders`: buyer and seller read their own. Nobody writes them directly: a trigger on
  `purchases` puts every reserved purchase (Buy Now, auction win, or a backup promoted
  by `pass_to_next`) in its buyer's order for that live, creating it on the first one,
  and takes the line out when the purchase leaves `reserved` (P1-10). The buyer sends
  it only through `checkout_order` (P1-11); if its products change afterwards, a
  second trigger puts it back to `open` so the buyer confirms the new amount.
  `confirm_order` and `cancel_order` (seller) and `expire_orders` (scheduled job)
  close or move it on; closing passes each product to the next buyer in line or
  back to stock (P1-12). The confirmation window is `shops.confirm_window_hours`
  (24 h by default) from the end of the live. After confirmation the seller moves it
  one step at a time with `advance_order` (preparing, ready, shipped, out for
  delivery, delivered, or delivery failed, refused, returning, returned; the table is
  `order_next_steps`), the buyer confirms receipt with `confirm_receipt`, and
  `order_housekeeping` completes it 7 days after delivery (P2-01). Cash
  (`cash_status`: none, expected, collected, not collected) and the seller's
  settlement (`settlement_status`: none, awaiting, settled) are columns of their own,
  so a delivered package whose cash the courier still holds is visible.
- `order_notes`: the seller's private preparation note per order; only the seller
  reads or writes it (P2-02). `cancel_order_line` takes one product out of an order
  before preparing, with a reason kept in `purchases.cancel_reason`.
- `settlements`: cash a delivery company handed over for some orders, with a
  reference; `record_settlement` writes it and marks those orders settled. Orders also
  keep their carrier, tracking number and package count (`set_shipment`), and
  `checkout_fee` applies the shop's free-delivery amount (P2-03).
- `order_requests`: the buyer's cancellation requests and problem reports, with photos,
  the seller's answer, a recorded offline refund and the dispute flag the owner
  handles by hand; `order_request_messages` holds what buyer and seller say about one
  (P2-06). Requests change only through their functions.
- `lives.peak_viewer_count`: the highest viewer count a live reached, kept by a
  trigger whenever `viewer_count` changes (P2-09). The post-live summary and the basic
  statistics are added up in the app from rows the seller already reads (purchases,
  auctions, orders, chat).
- `seller_applications`: a buyer's request to sell (shop name, phone, governorate,
  person or company with its name and registration number, ID card photos). One waits
  at a time. The owner reviews it by hand in the SQL editor with
  `review_seller_application(id, approve, note)`; an approval sets `is_seller` and opens
  the shop (P2-08, section 18.2). The ID photos go to the private Supabase Storage
  bucket `seller-documents` (free tier), under the user's own folder, never to the
  public R2 media bucket.
- `seller_expenses`: what the seller writes down as spent (delivery, packaging, other),
  for the money dashboard (P2-07). Each seller reads and writes only their own; the
  dashboard's other figures are added up in the app from the seller's orders.
- `order_reads`: when each buyer or seller last opened an order; the app marks
  changes made since by someone else (P2-05). Each person writes only their own row.
- `order_events`: every status change with its note and who made it, written by a
  trigger on `orders`; buyer and seller read their order's history, nobody writes it.
- `live_snapshot(live_id)`: one read of a live's whole state for joining and for the
  resync after a dropped connection (P1-09); runs with the caller's rights.
- While an auction runs, its product's price, quantity, method and status can't change
  (trigger `items_auction_guard`).
- The service-role key lives only in Edge Function secrets, never in the app.

## Edge Functions

| Function | Does | Called by |
|---|---|---|
| `livekit-token` | Checks the user and the live; only the live's seller gets publish rights; returns a room token (TTL ≈ 2 h). `role: "control"` (seller only, P4-04): identity `<seller>:control`, no publishing, hidden | App |
| `livekit-webhook` | Verifies LiveKit's signature; updates `lives.status`, `viewer_count` | LiveKit |
| `buy-now` | Calls `buy_now`: atomic reservation, up to 2 backups, idempotent on the client UUID | App (buyer) |
| `buy-direct` (planned, ADR 0021) | Calls `buy_direct`: one piece bought and sent to the seller outside a live, idempotent on the client UUID. `offers` gains `makeDirect` and `coupon` gains `previewDirect` | App (buyer) |
| `purchase-pass` | Calls `pass_to_next`: the next backup gets the unit, or it goes back to stock | App (seller) |
| `order-confirm` | Calls `confirm_order`: the seller confirms a sent order (P1-12) | App (seller) |
| `order-cancel` | Calls `cancel_order`: the seller cancels with a reason; each product goes to the next buyer in line or back to stock (P1-12) | App (seller) |
| `order-advance` | Calls `advance_order`: the seller moves an order one step on; a delivery records the cash and who collected it, a failed or refused one needs a reason, a return can restock (P2-01) | App (seller) |
| `order-line-cancel` | Calls `cancel_order_line`: the seller takes one product out of an order before preparing it; it goes to the next buyer in line or back to stock (P2-02) | App (seller) |
| `order-shipment` | Calls `set_shipment`: carrier, tracking number and package count of an order (P2-03) | App (seller) |
| `settlement-record` | Calls `record_settlement`: the cash of the ticked orders came in, as one settlement (P2-03) | App (seller) |
| `order-request` | Buyer opens, withdraws or escalates a request on an order (P2-06) | App (buyer) |
| `seller-application` | A buyer applies to become a seller (P2-08) | App (buyer) |
| `order-request-answer` | Seller accepts or refuses a request, then records the refund (P2-06) | App (seller) |
| `order-receipt` | Calls `confirm_receipt`: the buyer confirms the package arrived (P2-01) | App (buyer) |
| `order-settle` | Calls `settle_order`: the seller received the cash the delivery company held (P2-01) | App (seller) |
| `order-checkout` | Calls `checkout_order`: copies the buyer's saved address into the order, sets the shop's fee for its governorate, sends it to the seller (P1-11) | App (buyer) |
| `live-pin` | Calls `pin_item` (refuses a product without a code, a price and a quantity), or `unpin_item` when `itemId` is null | App (seller) |
| `auction` | `start` (seller: start price, increment, duration, mode; pins the product), `bid` (buyer, idempotent on the bid id), `close` (anyone; refused before the deadline; the highest bidder gets a reservation at the bid price) | App |
| (all of the above) | After the rule passes, tell the live's room what changed over the data channel (`_shared/live_events.ts`, P1-09) | — |
| `flash-sale` | `start` (seller: discount, sale pieces, minutes; pins the product) and `end`: calls `start_flash_sale` and `end_flash_sale` (P3-06) | App (seller) |
| `coupon` | `create`, `setActive` (seller) and `preview` (buyer, at checkout): calls `create_coupon`, `set_coupon_active` and `preview_coupon` (P3-07) | App |
| `offers` | `make` (buyer) and `answer` (accept, reject, counter, withdraw): calls `make_offer` and `answer_offer` (P3-07) | App |
| `loyalty` | `setProgram` (seller): calls `set_loyalty_program` (P3-09) | App (seller) |
| `auction` (P4-01 actions) | `autoBid` (`set_auto_bid`), `cancelAutoBid` | App |
| `auction` (P4-02 actions) | `preBid` (`place_pre_bid`), `cancelPreBid` | App (buyer) |
| `audience` | `hide`, `mute`, `addWord`, `removeWord`, `verifiedOnly`, `startPoll`, `closePoll` (seller) and `vote` (viewer) (P3-10) | App |
| `messages` | `send` (idempotent on the client id) and `read`: calls `send_message` and `read_conversation` (P3-04) | App |
| `r2-upload-url` | Returns a presigned PUT URL for one photo (size and type limited) | App (seller) |
| `notify` | Sends the FCM push for each new `notifications` row and sets `pushed_at` (waits for the Firebase keys) | Database webhook |

## Search and filtering

- `items.search` and a `lives` search column are `tsvector` (config `simple`, so
  Arabizi and French words are not stemmed wrongly), plus `pg_trgm` indexes on titles.
- An Arabizi normaliser (SQL function) maps common spelling variants before matching,
  for example `7`↔`h`, `3`↔`a`, `9`↔`k`/`q`, `ch`↔`sh`, doubled letters, so
  `a7mar` finds `ahmar`.
- Filters: text, category, price range, status (live now / upcoming), seller; sort by
  viewers or newest; keyset pagination (20 per page). The app debounces typing (300 ms).
- P3-02 adds, in `search_lives`: the seller shop's governorate, a minimum shop rating
  (`shops.rating_avg`, no review counts as 0) and the format (the live shows at least
  one Buy Now or auction product: its `live_items`, or every product of the seller
  when it has none).
- Home page seller lists come from `home_sellers(kind, limit)` (security definer,
  callable by the app; returns seller ids and a score only): `popular` by followers,
  `trending` by Buy presses not released in the last 7 days (sellers with none left
  out), `new` for shops made in the last 30 days (`shops.created_at`), at most 30.
- P3-03 ranking: `seller_stats(seller)` (internal) gives a 0–100 score over the last
  90 days: rating 40 (after 3 reviews), delivery success 25, seller cancels 15,
  accepted complaints 10, followers 10 (log scale, accounts older than 7 days only, so
  a burst of fake accounts moves nothing). `seller_performance()` returns the caller's
  own row; `recommended_lives(limit)` scores lives for the caller (followed seller,
  categories they bought or saved, sellers like the ones they follow, new shops, on
  air, viewers, seller score). Computed on read; at larger scale it can move to a
  table refreshed by a scheduled job. Fraud signals come in P3-12.

## Code as files

Migrations, RLS policies and Edge Functions live in the repo under `supabase/`
(`supabase/migrations`, `supabase/functions`) and are applied with the Supabase CLI.
Nothing is changed by hand in the production dashboard.

## Weekly lives and interested buyers (P4-07)

- `lives.repeat_weekly` and `lives.repeat_of` (unique). The trigger
  `lives_plan_next_weekly` (after update of status, `plan_next_weekly_live()`)
  inserts the next scheduled live when a weekly live ends, at
  `next_weekly_start(scheduled_at, now())`, and copies the products that are
  still active and in stock in their order.
- `interested_count(live_id)`: security definer, granted to authenticated;
  the bookmark count for the live's seller, null for anyone else.
