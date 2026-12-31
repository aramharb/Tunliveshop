# supabase/

Backend as code (ADR 0002, FE-26). Nothing here is deployed yet; it is applied
in Milestone 4 when the Supabase projects (`souklive-dev`, `souklive-prod`) and
keys exist.

- `migrations/`: schema, row-level security, the `normalize_arabizi` function
  (same rules as `lib/core/text/arabizi.dart`), the `search_lives` RPC, and
  Buy Now (`buy_now`, `pass_to_next`, `pin_item`, F-00), and live auctions
  (`start_auction`, `place_bid`, `close_auction`, P1-07), and the live chat
  (`live_messages`, `pin_message`, `add_reactions`, P1-08), and `live_snapshot` for
  the resync after a dropped connection (P1-09), and bundled orders (`orders`,
  `order_summaries`, filled by a trigger on `purchases`, P1-10), and the
  cash-on-delivery checkout (`checkout_order`, P1-11), and the order lifecycle
  (`confirm_order`, `cancel_order`, `expire_orders`, P1-12), and its second part
  (`advance_order`, `confirm_receipt`, `settle_order`, `order_events`, P2-01), and the
  seller dashboard (`order_notes`, `cancel_order_line`, P2-02), and delivery
  management (`set_shipment`, `settlements`, `record_settlement`, `checkout_fee`, P2-03), and order
  tracking marks (`order_reads`, P2-05), and buyer requests
  (`order_requests`, `order_request_messages`, P2-06), and seller expenses
  (`seller_expenses`, P2-07), and seller applications with the private
  `seller-documents` bucket (`seller_applications`, P2-08), and the live's peak
  viewer count (`lives.peak_viewer_count`, P2-09), and notifications written by
  triggers (`notifications`, `notification_prefs`, `notify_user`, P2-10), and follows,
  bookmarks and saved searches (`shops.follower_count`, `bookmarks`, `saved_searches`,
  P3-01), and reviews (`reviews`, `submit_review`, `reply_review`, `shops.rating_avg`,
  P3-05), and discovery filters by governorate, rating and format with the home
  seller lists (`search_lives`, `home_sellers`, `shops.created_at`, P3-02), and the
  seller score and live picks (`seller_stats`, `seller_performance`,
  `recommended_lives`, P3-03), and private messages (`conversations`, `messages`,
  `send_message`, `read_conversation`, P3-04), and flash sales (`flash_sales`,
  `start_flash_sale`, `end_flash_sale`, the sale price in `buy_now`, P3-06), and discount codes (`coupons`,
  `create_coupon`, `check_coupon`, the code in `checkout_order`, P3-07), and buyer price offers
  (`price_offers`, `make_offer`, `answer_offer`, P3-07), and loyalty
  (`loyalty_points`, `loyalty_programs`, `set_loyalty_program`,
  `seller_loyalty_stats`, personal reward codes, P3-09), and audience tools
  (`live_viewers`, `live_viewer_list`, hidden comments, `chat_blocked_words`,
  `live_mutes`, verified-only lives, `live_polls`, P3-10), and live stats
  (`live_shares`, sellers reading their followers, P3-11), and trust and fraud
  (`trust_settings`, `account_restrictions`, reservation limits, `rate_hits`,
  `fraud_flags`, `audit_log`, `restriction_appeals`, `my_trust`, P3-12), and
  automatic bids (`auto_bids`, `set_auto_bid`, `resolve_auto_bids`, P4-01),
  subcategories, product tags and product search (`items.tags`, `search_products`,
  `search_lives` with tags and per-word label ids, scope 18.6), the product feed of
  the buyer's Accueil and of a shop page (`product_feed`, P4-14, P4-16), and buying and price offers outside a
  live (`buy_direct`, `make_direct_offer`, `preview_coupon_direct`, a null `live_id`,
  offer steps in `messages`, ADR 0021), and each buyer's own searches and views
  with the products picked from them (`browsing_events`, `record_browse`,
  `for_you_products`, `clear_browsing_history`, history in `recommended_lives`,
  P4-21), and the mini boutique for buyers (`items.governorate`,
  `items_buyer_rules` with 5 items on sale at most, `buyer_points`, buyer items after
  the sellers' in the three product lists, lives for sellers only, ADR 0022).

  Trust work for the owner (SQL editor):
  `select * from fraud_flags where not reviewed order by created_at desc;`,
  `select * from restriction_appeals where status = 'open';`, then
  `insert into account_restrictions (user_id, level, reason) values ('<user id>', 'none', 'Appeal accepted') on conflict (user_id) do update set level = excluded.level, reason = excluded.reason, set_at = now();`
  and `update restriction_appeals set status = 'answered', answer = '...' where id = '<appeal id>';`.
  Limits: `update trust_settings set max_open_reservations = 10;`.

  To hide a reported review (owner, SQL editor):
  `select * from reports where target_type = 'review';` then
  `update reviews set hidden = true where id = '<review id>';`.
  Reported messages and people: `select * from reports where target_type in
  ('message', 'user');`.

  To review an application (owner, SQL editor):
  `select * from seller_applications where status = 'pending';` then
  `select review_seller_application('<id>', true);` to approve, or
  `select review_seller_application('<id>', false, 'reason shown to the user');`.
- `functions/`: Edge Functions (Deno). `buy-now`, `buy-direct`, `purchase-pass`, `order-checkout`, `order-confirm`, `order-cancel`, `order-advance`, `order-receipt`, `order-settle`, `order-line-cancel`, `order-shipment`, `settlement-record`, `order-request`, `order-request-answer`, `seller-application`, `review`, `live-pin`,
  `auction`, `livekit-token` and `livekit-webhook` are written; `r2-upload-url` and
  `notify` return 501 until their services exist.
- `tests/`: SQL checks for a local Postgres 16. `tests/run.sh` creates a fresh
  database, applies `00_local_auth_stub.sql` and every migration in order, then runs
  each `*_test.sql`, then each `*_race.sh`, two sessions at once (set `PGHOST`, `PGPORT`, `PGUSER` as for psql). CI runs it on
  every push, with `deno check` on each Edge Function (job `backend`).
- `config.toml`: Supabase CLI settings; secrets are read from the environment.

Apply later with the Supabase CLI: `supabase link`, `supabase db push`,
`supabase functions deploy <name>`. Secrets go in `supabase secrets set`, never
in the repo.

## Scheduled job: order housekeeping (P1-12, P2-01)

`order_housekeeping()` expires unconfirmed orders and completes delivered orders
the buyer did not confirm within 7 days. On the Supabase project, enable the free
`pg_cron` extension and schedule it once (SQL editor):

```sql
select cron.schedule('order-housekeeping', '*/5 * * * *', 'select public.order_housekeeping()');
```

## Scheduled job: live reminders (owner, 17 Dec 2026)

`live_reminders()` sends the "starts in one hour" alert for planned lives to the
seller's followers and the people who saved the live. Schedule it the same way:

```sql
select cron.schedule('live-reminders', '*/5 * * * *', 'select public.live_reminders()');
```
