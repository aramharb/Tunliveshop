# ADR 0021: Buying and price offers outside a live

- Status: accepted for building on a branch (the owner asked for the feature on 28 Dec
  2026). The method and everything marked **default** were chosen by the team; the
  owner has not validated them and can change them.
- Date: 2026-12-28
- Related: ADR 0004 (database), ADR 0009 (cash on delivery), ADR 0012 (Edge Functions)

## Context

The owner wants a product opened from a seller's shop page to have two buttons:
"Echri taw", and "Proposi soum", which reaches the seller as a private message. Today
every purchase, order and offer belongs to a live: `live_id` is `not null`, and a live
on air is required to buy or offer.

What already works without a live and is reused as is: product row lock, `checkout_order`,
fees and free delivery (`checkout_fee`), coupons, package joining (P4-05), order steps,
reviews, loyalty, reservation and rate limits (triggers on `purchases`).

"Direct" below means outside a live: `live_id is null`.

## Options

**A sale without a live**

| Option | Benefits | Drawbacks |
|---|---|---|
| **Nullable `live_id` (chosen)** | One order list, one lifecycle, one stock rule; package joining, finance and trust see all orders; no data to move | Each function that assumes a live must be checked (list below) |
| Separate `direct_*` tables | Live SQL untouched | Copies about 15 functions, the order screens, finance and trust; joining packages across two tables is hard |
| A hidden permanent live per seller | `live_id` stays `not null` | A fake live leaks into search, recommendations, alerts, viewer counts and chat; one active order per buyer for ever |

**"Echri taw"**

| Option | Benefits | Drawbacks |
|---|---|---|
| **One call that holds and sends (chosen)** | The buyer has seen the total, so no unconfirmed hold; any refusal rolls everything back; one retry key | New function |
| Hold, then checkout | Reuses two endpoints | Leaving the page blocks a piece for up to 72 h, often the only one in a friperie, and counts against the buyer |

Hold then checkout is still used after an accepted offer: the buyer has not given an
address yet.

**Offer in the thread**

| Option | Benefits | Drawbacks |
|---|---|---|
| **`messages.offer_id` + event (chosen)** | The offer row stays the only truth; each step is a line in the thread | Two columns |
| Offer data copied into the message | One read | Two copies that can disagree |
| Plain text message | No change | No buttons, no hold, cannot be translated |

## Decision

### Tables

| Table | Change |
|---|---|
| `purchases` | `live_id` drops `not null`. Check `purchases_outside_live`: `live_id is not null or (status <> 'backup' and auction_id is null and flash_sale_id is null)`. `position` is always 1 when direct (no line) |
| `orders` | `live_id` drops `not null` |
| `price_offers` | `live_id` drops `not null`. New index `price_offers_one_open_direct`: unique `(item_id, buyer_id) where live_id is null and status in ('pending','countered')` |
| `messages` | `offer_id uuid references price_offers on delete set null`; `offer_event text` in `made`, `countered`, `accepted`, `rejected`, `withdrawn`. Check `offer_id is null or offer_event is not null` (not both ways, or deleting a product would fail). Index on `offer_id` |

`order_summaries` is not rebuilt. No new table, policy, scheduled job or paid service.

### Every place that depended on a live

"Latest" is the migration that holds the current definition; start from that one.

| Object (latest) | Outside a live |
|---|---|
| `order_confirm_by` (`20261215110000`) | Left join `lives`. For an open order: no live means `created_at` + the shop's window; with a live, unchanged (null until it ends) |
| `purchases_one_per_buyer` (`20261215060000`) | Unchanged. NULLs are distinct, so it does not cover direct sales, on purpose: a purchase stays `reserved` after delivery, and a unique index would forbid ever buying the product again. `check_direct_sale` does the job under the product lock (`alreadyOrdered`) |
| `unique (live_id, item_id, position)` | Unchanged. NULLs are distinct, so many rows with position 1 are fine |
| `orders_one_active` (`20261215110000`) | Unchanged. NULLs are distinct: each direct sale is its own order, as wanted |
| `price_offers_one_open` (`20261217160000`) | Unchanged for lives; the new index covers direct offers |
| `attach_purchase_to_order` (`20261215110000`) | If `live_id` is null: create an order only when `order_id` is null, never look for one. The `on conflict` path stays for lives |
| `chat_purchase_event` (`20261215070000`) | Return at once when `live_id` is null |
| `purchases_buyer_allowed` (`20261217180000`) | If `live_id` is null: raise `blocked` when `is_blocked_between(buyer_id, seller_id)`. `check_buyer_allowed` is unchanged (bids use it). `verified_buyers_only` belongs to one live and does not apply |
| `offer_is_open` (`20261217160000`) | The live-on-air test applies only when `live_id` is set. The 10-offer limit so counts both kinds |
| `make_offer` | Unchanged, lives only. New `make_direct_offer` |
| `accept_offer_purchase` | Unchanged, lives only. New `hold_direct` |
| `answer_offer` (`20261217160000`) | Direct branch, see below. Live branch unchanged |
| `notify_offer` (`20261217160000`) | Adds `conversation_id`, `order_id` and `from_id` (the other person) when direct |
| `notify_purchase` (`20261222090000`) | Direct, no offer: only `purchase_confirmed` to the buyer, with `order_id`; no `buy_request`, since the seller gets the order's `order_update`. Direct from an offer: nothing, `offer_answered` covers it |
| `pass_to_next` (`20261216090100`) | A direct purchase in an order that is `open`, `awaiting_seller` or `confirmed` raises `lastLine` (cancel the order instead). Otherwise it would leave an empty order that expires against the buyer. `close_order` still works: it closes the order first |
| `close_order` (`20261215110000`) | After the update, `if not found then return`. See "Bug found" |
| `expire_orders` (`20261215110000`) | Each order in its own `begin ... exception` block (log a warning, go on), so one refusal, for example a product now in a running auction, cannot stop all expiries |
| `check_coupon` (`20261217170000`) | Its rules move to `check_coupon_for(buyer, seller, subtotal, code, except_order)`; `check_coupon` calls it, same results |
| `buy_now`, `running_flash_sale`, auctions, pre-bids, `live_snapshot`, `send_message` | Unchanged |
| `checkout_order`, `cancel_order_line`, `open_order_request`, `buyer_history`, `open_reservations`, `seller_stats`, `loyalty_on_order`, `home_sellers`, `recommended_lives`, `audit_row`, package triggers | No live needed, checked; direct sales count like the others |

**Bug found (also in live orders today).** When either side is frozen, `orders_frozen`
silently skips the expiry update, but `close_order` goes on and releases the products.
The `not found` line keeps them held, as `20261221090000` says it should. Live selling
itself does not change; the only effects on lives are this fix, the safer `expire_orders`
loop, and direct offers counting in the buyer's limit of 10.

### New database functions

`security definer`, `search_path = public`, revoked from `public, anon, authenticated`.
The first three are granted to `service_role`; the others are internal.

| Function | Does |
|---|---|
| `buy_direct(p_id, p_buyer_id, p_item_id, p_address_id, p_expected_price, p_expected_total, p_coupon_code default null)` returns `orders` | "Echri taw", steps below |
| `make_direct_offer(p_id, p_buyer_id, p_item_id, p_amount, p_expected_price)` returns `price_offers` | Offer + message + one notification |
| `preview_coupon_direct(p_buyer_id, p_item_id, p_code)` returns integer | Discount on the product's current price; same codes as `preview_coupon` |
| `check_direct_sale(p_item items, p_buyer_id)` | The refusals below, in that order |
| `hold_direct(p_purchase_id, p_item items, p_buyer_id, p_price, p_offer_id)` returns `purchases` | Stock minus 1, insert a reserved purchase with no live; the caller already holds the product lock |
| `post_offer_message(p_offer, p_sender, p_event, p_message_id)` | Gets or creates the conversation (offer's buyer, offer's seller), inserts the line, moves `last_message_at` and the sender's read time. No notification. It does not use `send_message`, which picks the wrong thread when both people have a shop |

`check_direct_sale`, in order:

1. `notForSale`: the seller's own product, not `fixed_price`, not `active` (draft,
   inactive), `live_only`, or the seller is frozen or no longer a seller. The frozen
   check must be here: with the service role, `orders_frozen` skips without an error.
2. `blocked`: either side blocked the other.
3. `flashSaleRunning`: a flash sale runs on the product in a live on air.
4. `alreadyOrdered` (new code): the buyer has a purchase of this product, not released,
   with no order or an order still `open` or `awaiting_seller`, live or direct.
5. `soldOut`: stock is 0. No line of backups.

`buy_direct`:

1. If a purchase `p_id` exists: another buyer's is `notOwner`; the caller's returns its order.
2. Lock the product (`for update`; `notFound`), then **look for `p_id` again**: a double
   tap waited on this lock.
3. `check_direct_sale`; `priceChanged` (new code) if the price is not `p_expected_price`.
4. `hold_direct`; the triggers add `accountFrozen`, `accountRestricted`,
   `reservationLimit`, `tooManyRequests` and create the order.
5. `checkout_order` with the address and code: `notFound` for an unknown address, the
   coupon codes, delivery fee, package joining.
6. `priceChanged` if the total is above `p_expected_total` (a lower one is fine);
   `accountFrozen` if the order is not `awaiting_seller`.

All of it is one transaction: any refusal leaves stock and orders as they were.

`make_direct_offer`: same id retry, lock and second look as above; `check_direct_sale`;
`priceChanged`; `invalidOffer` (at least half the price and below it); `offerAlreadyOpen`
(live or direct); `limitReached` (10 open); mark the buyer's old expired direct offer on
the product `withdrawn`; insert; message `made` **with the offer's id as message id**;
notify the seller. Triggers add `tooManyRequests`, `accountRestricted`, `accountFrozen`.

`answer_offer` on a direct offer:

- Retry: if the offer already is in the state asked for, return it (`accept` on accepted,
  `reject` on rejected, `withdraw` on withdrawn, the same counter on countered).
- `accept`: lock the product, `check_direct_sale`, `priceChanged` if the current price is
  now at or below the agreed one (the buyer can simply buy), then `hold_direct`. A refusal
  leaves the offer open.
- `accept` and `counter` are refused with `blocked` if one blocked the other. `reject`
  and `withdraw` still work, without a message or notification.
- Offer, hold, message and notification are one transaction.

**One notification per step:** `offer_received` or `offer_answered`, never
`message_received` too. Withdrawing sends none, as in a live. A tap opens the thread.

**Message text.** `body` is required and the server does not translate, so it holds only
the amount (`35.000 DT`). The app draws the card from `offer_event` and the offer row, in
the user's language. Buttons show only on the latest event of an open offer: the seller on
`made`, the buyer on `countered`. Past `expires_at` the card says expired; nothing is
written, as today.

### Edge Functions

| Function | Input | Calls | Retry key |
|---|---|---|---|
| `buy-direct` (new) | `{ id, itemId, addressId, expectedPriceMillimes, expectedTotalMillimes, couponCode? }` | `buy_direct` | `id`, made when the confirm page opens and kept until an answer comes |
| `offers`, new action `makeDirect` | `{ offerId, itemId, amountMillimes, expectedPriceMillimes }` | `make_direct_offer` | `offerId` |
| `offers`, `answer` | unchanged | `answer_offer` | the offer's state |
| `coupon`, new action `previewDirect` | `{ itemId, code }` | `preview_coupon_direct` | read only |

- `buy-now` and `offers` `make` do not change, so live calls stay the same.
- After a hold, `publishItem` goes to the seller's lives on air, so their viewers see the
  new stock.
- `priceChanged` and `alreadyOrdered` are added to `http.ts` and `RuleCode`.

### If the product is in something else at that moment

| Case | Result |
|---|---|
| Live on air | Allowed, same price, same stock and row lock: first press wins. A seller who wants to keep a product for the live marks it `live_only` (**default**) |
| Auction | Refused (`notForSale`): auction products are never sold directly |
| Flash sale | Refused (`flashSaleRunning`) for buying, offering and accepting; the app says "it is on sale in the live" with a link. At most 60 minutes (**default**) |

### How long a piece is held

| Hold | Lasts | Released by |
|---|---|---|
| "Echri taw" (`awaiting_seller`) | Until the seller answers: no time limit, as in a live today (O-8) | Seller cancels, or accepts the buyer's cancel request |
| Accepted offer (`open`) | `shops.confirm_window_hours` (24 by default, 1 to 72) from acceptance | Buyer does not confirm: `expire_orders` within about 5 minutes; or as above |
| Offer not accepted | Nothing is held | — |

A released piece goes back to stock. An expired hold counts as an unconfirmed order for
the buyer (P3-12), as in a live.

### Sequences

```mermaid
sequenceDiagram
  actor B as Buyer
  participant A as App
  participant E as buy-direct
  participant D as Postgres
  actor S as Seller
  B->>A: Echri taw, picks an address
  A->>B: Product + delivery = total, cash on delivery
  B->>A: Confirms
  A->>E: id, itemId, addressId, expected price and total
  E->>D: buy_direct (one transaction)
  D->>D: Lock product, look for id, check the rules
  alt Refused (soldOut, blocked, priceChanged...)
    D-->>A: Code, nothing held
    A->>B: Reason. After priceChanged, the new total to confirm
  else Accepted
    D->>D: Stock - 1, purchase, order, checkout, join package
    D-->>S: Notification: order to confirm
    D-->>A: Order FRP-..., awaiting the seller
    A->>B: Order summary
  end
  Note over A,D: Double tap or lost answer: same id, same order
```

```mermaid
sequenceDiagram
  actor B as Buyer
  participant D as Postgres (via offers)
  actor S as Seller
  B->>D: makeDirect (amount)
  D->>D: Offer pending + message "made"
  D-->>S: offer_received, opens the thread
  alt Seller accepts
    S->>D: accept
    D->>D: Stock - 1, order open at that price, message
    D-->>B: offer_answered
    B->>D: Address, order-checkout
    Note over B,D: Not confirmed in time: order expires, piece back to stock
  else Seller refuses
    S->>D: reject
    D-->>B: offer_answered
  else Seller counters
    S->>D: counter (between the offer and the price)
    D-->>B: offer_answered, with the new price
    alt Buyer accepts
      B->>D: accept
      D->>D: Stock - 1, order open at the counter price
      D-->>S: offer_answered
      B->>D: Address, order-checkout
    else Buyer refuses
      B->>D: reject
      D-->>S: offer_answered
    end
  else No answer in 24 hours
    Note over B,S: Card shows expired. A late answer gets offerClosed
  end
```

### Lists and numbers in the app

`liveId` becomes `String?` in `Order`, `Purchase` and `PriceOffer`.

| Place | Direct orders |
|---|---|
| Seller orders by live (`ordersByLive`) | One group "outside a live", placed by its newest order; the CSV `live` column is empty |
| Post-live summary, live stats | Never counted, even if sold while the live was on |
| Finance | In all totals. The live picker gets an "outside a live" choice; it needs its own value, because `liveId: null` means "all" there |
| Analytics | In sales, products, categories and rates. Skipped in top lives and in conversion per viewer |
| `orderConfirmBy` | Counts from `createdAt` when `liveId` is null |
| `notificationTarget` | No `live_id`: `purchase_confirmed` opens the order, offer kinds open `threadWith(from_id)` |

**Stock edits.** Products now sell at any hour, so a seller may save an edit form opened
before a sale and write the old quantity back, which oversells. The item update must send
`stock` only when the seller changed it, and only where stock still has the value the form
loaded; if no row matches, reload and ask again.

## Existing data and older apps

- Existing rows all have a `live_id` and are untouched; dropping `not null` rewrites nothing.
- The backend is not deployed and the app has only in-memory repositories, so no installed
  version reads these tables. The Supabase repositories (Milestone 4) must accept a null
  `live_id`; an app that requires it would fail on the whole order list.
- Live endpoints and function signatures keep their form.

## Tests to write

`supabase/tests/direct_sales_test.sql`:

1. Buy: stock minus 1, order without a live, `awaiting_seller`, total = product + fee; no
   chat line; exactly one notification to the seller for the order (plus `low_stock` when
   it applies).
2. Same `p_id` twice: one purchase, one order, stock minus 1. Another buyer's id: `notOwner`.
3. New id on the same product: `alreadyOrdered`; allowed again after the seller confirms.
4. Last piece: the second buyer gets `soldOut`, no backup row.
5. Blocked both ways: `blocked` for buy, offer and accept.
6. `notForSale`: own, auction, live-only, draft, inactive, frozen seller. Frozen buyer:
   `accountFrozen`.
7. `priceChanged`: price up, price down, fee up. Unknown address, bad coupon: stock unchanged.
8. Coupon discount; free delivery threshold; joins a live order's package with fee 0.
9. Reservation limit reached; 21st press in a minute: `tooManyRequests`.
10. Flash sale running: refused; over: allowed. Live on air: allowed.
11. Offer: message, conversation and exactly one notification; range; one open; 11th open;
    retry; expired one replaced.
12. Accept, reject, counter then accept, counter then reject, withdraw, expired
    (`offerClosed`), accept after sold out, accept twice (one hold).
13. Accepted and not confirmed: after the window, `expire_orders` closes it, stock is back,
    the buyer has one unconfirmed order. Before the window: still held.
14. `pass_to_next` on a direct purchase: `lastLine`; `cancel_order` returns the stock.
15. Frozen buyer: the expiry keeps the order and its product, live and direct; other
    orders in the same run still expire.
16. Nobody but `service_role` can call the new functions; a third person reads neither the
    offer nor the message.
17. Deleting a product that has only offers works and keeps the messages.

`supabase/tests/direct_sales_race.sh`, called by `run.sh`: two `psql` sessions at the same
time, (a) two buyers on the last piece: one order, one `soldOut`, stock 0; (b) the same id
twice: one order. One SQL transaction cannot show this. All existing SQL tests must pass
unchanged.

## Consequences

- One order model and one stock rule everywhere; live selling behaves as before, apart
  from the three effects listed under "Bug found".
- No new cost: one more Edge Function on the same free plan, about one call per purchase.
- Several direct orders can travel in one package. If the buyer refuses it, each order
  counts as a refusal, and 2 refusals restrict a buyer; they also count one by one towards
  a loyalty reward. Already true since P4-05, more frequent now (O-7).
- Sellers now get orders while away from the phone (O-8).
- Known limit, not changed here: when two sellers write to each other, `send_message` can
  open a second thread. Offer steps always stay in the right one.

## Defaults the owner can change

One piece per purchase, one order per "Echri taw", no waiting line; a second purchase of the
same product only after the first is confirmed; buying allowed while the product is in a
live, refused during its flash sale; offer rules copied from the live (half the price, one
open per product, 24 hours, 10 open); an accepted price held for the shop's window.
