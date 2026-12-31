# ADR 0022: Mini boutique for buyers

- Status: accepted for building under the owner's standing OK (`CLAUDE.md`, autonomous
  run). The method and everything marked **default** were chosen by the team; the owner
  can change them.
- Date: 2026-12-31
- Scope: 18.8, 14. Related: ADR 0004, 0008, 0021. Replaces one clause of ADR 0021
  (`check_direct_sale`, rule 1: "or no longer a seller").

"Seller" means `profiles.is_seller`. "Buyer item" means an item whose owner is not a seller.
"On sale" means `status = 'active' and stock > 0`. "Points" means the buyer score of scope
18.7, which replaced loyalty points for this ranking on 31 Dec 2026, before release.

## Options

| Question | Options | Choice and why |
|---|---|---|
| Where buyer items live | (a) `items`, tier read from the owner's `is_seller`; (b) a `buyer_items` table; (c) a tier column on `items` | **(a)**. Orders, offers, photos, tags and bookmarks work as is, and an approved buyer moves up by itself. (b) copies about 15 functions and screens; (c) is a second truth to keep in step |
| Cap of 5 | (a) trigger that locks the owner's profile row; (b) a count in the app or in RLS; (c) 5 numbered slots, unique | **(a)**. (b) lets two writes at once reach 6; (c) needs slot upkeep on every sale and return |
| Feed cursor | (a) cursor without points, the server works them out again; (b) points in the cursor; (c) encrypted cursor; (d) daily snapshot of points | **(a)**. (b) shows the number; (c) needs a secret and still moves when others' points change; (d) needs a job and ranks on old points |
| Location without a shop | (a) governorate on the item; (b) read it from the owner's private address; (c) no location | **(a)**. (b) publishes private data without asking; (c) hides the items, since the lists open on the reader's governorate |
| Incoming orders | (a) open the seller's `/sales`; (b) the same screen under `/profile/boutique`; (c) mix them into Commandes | **(b)**. (a) opens the studio side; (c) confuses buying and selling |

## Decision

### Who may sell

No new role. A buyer writes their own `items` rows, as the policy "own items write" already
allows. A new `before insert or update` trigger `items_buyer_rules` (security definer)
applies to buyer items only:

1. **Valid**: `fixed_price`, not `live_only`, a category of the form `group` or
   `group.leaf` (drafts too), and a governorate once active. Otherwise `invalidItem`.
2. **Cap**: a row that *becomes* on sale is refused with `buyerItemLimit` (new code) when
   the owner has 5 **other** rows on sale (`id <> new.id`, so an upsert counts itself once).

**Race.** Before reading `is_seller` and counting, a row that becomes on sale takes
`select is_seller from profiles where id = new.seller_id for no key update`. Adding,
reactivating and restocking all pass here, so two at once wait for each other, and the
second count sees the first row. A seller approval waits on the same row. The function must
be `volatile`: the count then has a fresh snapshot and sees earlier rows of the same
statement. A sale (stock going down) takes no profile lock, and plain edits do not count.

**A piece coming back** (cancelled, expired or returned order) must never fail. When the
server itself updates a row (`auth.uid()` is null) and the item breaks rule 1 or 2, the stock
comes back and the item becomes `inactive`. The owner puts it back when a place is free.

A frozen account cannot list (existing trigger `items_frozen`).

### If `is_seller` changes

- **Buyer approved as seller:** nothing is moved or rewritten. The same rows, codes, orders,
  offers and reviews stay. From the next query the items are in the sellers' tier, the cap is
  gone and the location is the shop's. `/profile/boutique` sends them to `/stock`.
- **Seller switched off by the owner:** trigger `profiles_seller_off` makes their active items
  `inactive`; otherwise a removed seller would come back as a buyer with any number of
  items. They can put back up to 5. A dishonest account is stopped with a freeze.

### Columns and permissions

| Object | Change |
|---|---|
| `items.governorate` | New, nullable. Filled in the form from the default address, visible to the buyer, who can change it (**default**). Ignored for sellers, whose shop decides |
| `items` policies | Unchanged; the trigger holds the rules |
| `lives` policies "own lives insert" and "own lives update" | **Add `and is_seller(auth.uid())`**. Today they check only the owner, so a buyer calling the API can create a live |
| `livekit-token` | Publish and control rights also need `profiles.is_seller`, else `notOwner` |
| `buyer_points(uuid)` returns integer | New, internal: the buyer score, added up from the person's `orders`: +10 for `delivered` or `completed`; -10 for `refused`, `delivery_failed`, `returning` or `returned` never delivered (no `delivered_at`), or `expired` with no `checked_out_at`; 0 otherwise. It can be negative. Same rules as `buyerPointsFor` in `lib/features/score/domain/score.dart`. The admin's adjustments (18.7) are not in it: they have no table until the backend decision. Security definer, revoked from `public, anon, authenticated`, because an answer to the app would show the number |
| `product_feed`, `search_products` | Become security definer with `search_path = public`, to read points, freezes and only the caller's own `browsing_events`. Revoked from `public, anon`, granted to `authenticated`. They never return points |

### Exact order

`(is_seller desc, points desc, created_at desc, id desc)`, with points = 0 for every seller
product. So sellers stay newest first as today, and buyers follow by points, then newest.
A score below zero comes last among buyers, and still after every seller: `is_seller` is
compared first.

| List | Which buyer items | Order and pages |
|---|---|---|
| Lawwej, `search_products` | Same filters as sellers. Location: `items.governorate`. Rating: no shop counts as 0, as today | The order above; page numbers stay, so nothing about points leaves the server. The app drops ids it already shows |
| Accueil, `product_feed` | Category picked: items matching it. None picked: items matching the category of one of the caller's `search` steps of the last 90 days (`matches_category`: a searched group finds its subcategories, not the reverse) | The order above, keyset |
| Boutique page, `product_feed(p_seller)` | All of that person's items on sale, no category condition | Same |
| "Lik inti", `for_you_products` | Only when the item's category group is among the caller's interest groups (`grps`), so none without history. Own, bought and just opened items stay out | Sellers first, exactly today's row (up to `p_limit`), **then up to 5 buyer items** by points, newest, id (**default**). Without places of their own they would never show once sellers fill the row. At most 3 per person |

Items of a frozen buyer are left out of all four. Their product page still opens from an old
link or bookmark, but buying and offers are refused.

`product_feed` has two branches, so today's seller query keeps its index: sellers
`limit 21`, then buyers `limit 21 - (rows found by the first)`, then the final order.

### The cursor

The app sends back what the last card already shows, and no points:
`p_before_buyer boolean default false, p_before_seller uuid default null, p_before, p_before_id`.
The result gains `from_buyer boolean`.

- `p_before_buyer = false`: sellers with `(created_at, id) < (p_before, p_before_id)`, then
  buyers from their start.
- `p_before_buyer = true`: no sellers; buyers with `(points, created_at, id) <
  (buyer_points(p_before_seller), p_before, p_before_id)`.

| Between two pages | Effect |
|---|---|
| The last card's owner gains points | Some items come again; the app drops ids already shown |
| They lose points (a refusal, a return) | Some items may be skipped until the next refresh |
| Another person's points change | Their items may come again (dropped) or be missed until a refresh |
| The last card is sold or deleted | No effect: the cursor does not read the item |
| Its owner becomes a seller | The cursor stays in the buyers' tier, so no page goes back to sellers |

The order itself shows who has more points than whom; the owner asked for that ranking.
Only the number stays private.

### Buying, offers, messages, delivery

- `check_direct_sale`: remove `or not exists (... is_seller)`. Own, auction, draft, inactive,
  live-only, frozen, blocked and sold-out checks stay. `buy_direct`, `make_direct_offer`,
  `answer_offer`, order steps, cash and reviews need no other change.
- No shop means today's fallbacks: 7 DT delivery, 24 h to confirm, 7 days for returns.
- `send_message` decides who sells by looking for a shop, so writing to a buyer who sells fails.
  When **both** have a shop, nothing changes. Otherwise the seller is, in order: the order's
  seller (`p_order_id`), the item's owner (`p_item_id`), the seller of the latest
  conversation between the two, then today's shop rule. A seller still writes first only to
  someone who wrote, pressed Buy or has an order.

### Reaching orders and offers without the studio

| Need | Where |
|---|---|
| Items | `/profile/boutique`: tickets with edit, delete, on/off, and "3/5" |
| Incoming orders | `/profile/boutique/orders`: the existing `SellerOrdersScreen(simple: true)`, without cash check, packing list, CSV and grouping by live. A badge on the boutique tile counts unseen ones |
| One order | `/orders/:id`, unchanged: it already shows the seller side when `sellerId == me`, with confirm, ship, cash, cancel |
| Offers | The message thread, as in ADR 0021 |
| Notifications | For a non-seller, `orderUpdate` and `requestUpdate` to the seller open the order, `lowStock` opens the boutique, and the "selling" switch shows |

### Every seller check

| Place | Change |
|---|---|
| SQL `check_direct_sale`, `product_feed`, `for_you_products`; `search_products` (had none) | As above |
| SQL `lives` policies; `livekit-token` | Seller check added |
| SQL `shops` and `seller_expenses` policies, `home_sellers`, `seller_performance`, `add_blocked_word`, `submit_seller_application`, `review_seller_application`; shop checks in follows, coupons, loyalty programs | None: seller only |
| SQL `record_browse`, kind `shop` | None: a boutique visit is not kept; opening an item is |
| `fake_item_repository.dart:39` | Any account, with the buyer rules |
| `fake_product_feed_repository.dart:71` (`fakeOnSale`), `fake_direct_sales.dart:27` | Seller test removed; tier, visibility and freeze added in the lists |
| `profile_screen.dart` | New tile when `!isSeller` |
| `notifications_screen.dart:45`, `notificationTarget` | As above |
| `shop_screen.dart:365` (`me == sellerId`) | "Edit my shop" only for a seller; a buyer gets a link to their boutique |
| `router.dart:201, 217, 425`, `app_shell.dart`, `market_screen.dart:192` ("Vendre"), `fake_browsing_repository.dart:106`, `fake_live_repository.dart:223`, `fake_shop_repository.dart`, `fake_audience_repository.dart`, `fake_seller_application_repository.dart` | None: a buyer still reaches no `/studio`, `/stock`, `/golive`, `/sales` or `/seller` page |

## Build plan (flutter-engineer)

1. **SQL**, one migration `supabase/migrations/20261231120000_buyer_boutique.sql`: the column;
   existing active items of non-sellers to `inactive`; the two triggers; `buyer_points`; `lives`
   policies; `check_direct_sale`; `send_message`; `search_products`; drop and recreate
   `product_feed` (one signature only) and `for_you_products` (adds `from_buyer`), with grants.
   Start from the latest definitions: `20261228230000`, `20261222090000`, `20261228210000`,
   `20261229140000`, `20261229200000`.
2. **Edge**: `livekit-token/index.ts`; `buyerItemLimit` in `_shared/http.ts`.
3. **SQL tests**, new `supabase/tests/buyer_boutique_test.sql` and `buyer_boutique_race.sh`
   (called by `run.sh`). Update `security_test.sql` (allow the two functions),
   `product_feed_test.sql` (new column; `f4b5` needs a governorate and now shows last under its
   category), `direct_sales_test.sql:145` (set the items active again), and any other test
   that adds items for a non-seller.
4. **Domain and mocks**: `lib/core/result.dart` and `lib/core/ui/l10n_labels.dart` (code);
   `seller_item.dart` (`governorate`); `inventory.dart` (`buyerItemsOnSale = 5`, buyer
   validation); `product_feed.dart` (`fromBuyer`, cursor); `browsing.dart` (5 buyer places).
   Then `fake_item_repository.dart`, `fake_product_feed_repository.dart`,
   `fake_live_repository.dart`, `fake_browsing_repository.dart`, `fake_direct_sales.dart` and
   `fake_message_repository.dart`; one restock helper in `fake_backend.dart` for
   `fake_order_repository.dart:352` and `fake_purchase_repository.dart:182`.
5. **Paging**: `market_view_model.dart` and `discovery_view_model.dart` drop known ids when
   adding a page. `feedReaches` compares dates only: remove it, and let `refreshIfStale` load
   until it has as many products as were shown. `_clearHistory` also refreshes the Accueil.
6. **Boutique**: new `lib/features/seller_items/presentation/boutique_screen.dart`; move the
   ticket of `inventory_screen.dart` to `stock_ticket.dart` and use it in both (no "duplicate"
   for a buyer). `item_form_screen.dart` for a non-seller: no method, live-only or draft;
   category empty until picked; governorate required. Routes `/profile/boutique`, `/new`,
   `/orders`, `/:itemId` in `router.dart` (fixed paths before `:itemId`); tile "Habat haja lel
   bi3" in `profile_screen.dart`; `seller_orders_screen.dart` (`simple`);
   `notifications_screen.dart`.
7. **Buyer side**: `product_strip.dart` shows each result as a `ProductTicket` of fixed width,
   in a `Row` inside a sideways `SingleChildScrollView` (ticket heights differ, and its
   `LayoutBuilder` rules out `IntrinsicHeight`), with the footer shared with
   `shop_product_ticket.dart`. The lives stay under it. Accueil and "Lik inti" keep their cards.
   `product_screen.dart` shows the item's governorate when there is no shop; `shop_screen.dart`.
8. **Texts** in the four `lib/l10n/app_*.arb` files, then `flutter gen-l10n`; build_runner.

**Tests** (SQL and Dart unless noted):

1. 6th item refused with `buyerItemLimit`: added, reactivated, restocked, and 6 in one insert.
   At 5, editing one works; a sold item frees a place. Race: two sessions at 4 end at 5.
2. A cancelled order with 5 on sale: stock back, item `inactive`, order cancelled.
3. No category, auction, live-only or no governorate: refused. Another person's item: refused.
4. Another buyer finds the item in Lawwej, filters by its governorate, opens it, buys it, makes
   an offer and writes to its owner, who confirms, ships and records the cash.
5. Accueil: hidden without a search; shown when its category is picked, or it or its group was
   searched; hidden again after "Fassa5". Hidden in "Lik inti" without history, shown with it.
6. 25 seller and 25 buyer items: sellers above on every page of both lists, and in "Lik inti",
   with each sort and filter. Points for every order status. 50 points above 10, 0 above
   -10, everyone below zero; equal points, newest first. Points changed between pages, up
   and down: no id twice, sellers never under buyers.
7. No result holds points; the app cannot call `buyer_points`; anon calls neither list.
8. A buyer cannot insert a live or get a publish token (check the function), nor open the studio.
9. Frozen buyer: cannot list, items gone from the lists, buying refused.
10. Approved as seller: items in the first tier, a 6th allowed. Switched off: all `inactive`.

## Consequences

- No new service or cost. One extra column, five functions replaced, three added.
- `buyer_points` adds up a person's orders (index `orders_buyer_idx`). At 10x (thousands of buyer items), keep the
  total in a private table updated by a trigger on `orders`; the lists do not change.
- **Risk (O-9):** anyone can now sell, so two accounts can fake sales between them: each
  order marked delivered gives +10, whatever its price. Recommended later: rank only on points earned from approved sellers.
- Buyers who sell are not identity-checked, unlike sellers. Reports and freezes still apply.
