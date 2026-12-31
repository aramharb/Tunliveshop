# 09 · Open decisions (yours)

| # | Decision | Recommendation | Needed before | Unblocks |
|---|---|---|---|---|
| O-1 | **INPDP: may user data be stored in the EU?** | Ask a lawyer or INPDP whether you need an authorisation to store Tunisian users' personal data in an EU region | Public launch | Keeping Supabase/LiveKit in the EU (D-10) |
| O-2 | **Final app name and Android package id** (now `tn.souklive.souk_live`, app label `souk_live`) | Choose before the first Play Console upload: the package id can never change after that | First upload to Google Play | Play Console listing, Firebase app, Google sign-in setup |
| O-3 | **Play Console account type: personal or organisation** | Organisation if you have a registered company (personal accounts must run a closed test with testers before going public) | Play Console sign-up | Closed test, release |
| O-4 | **Who delivers and collects cash** (delivery partner or each seller) | Each seller handles delivery at launch; the app only records the order | First real orders | Order flow details |
| O-5 | **Budget ceiling for scaling** | Review when Supabase or LiveKit reaches its first limit | Before the first paid upgrade | Pro plan, bigger VPS |
| O-6 | **Live categories list** | 6–10 categories in Arabizi (for example `7wayej`, `sabebet`, `electro`) | Discovery feature | Filters |
| O-7 | **One refused package with several orders: one refusal or several?** Today each order counts, and 2 refusals restrict the buyer. Orders outside a live make this more frequent (ADR 0021). The same question applies to loyalty rewards ("every N orders") | Count once per package in both | First real orders outside a live | Fair buyer limits and rewards |
| O-8 | **How long may a seller leave a sent order unanswered?** Today there is no limit: the piece stays held and the buyer waits (ADR 0021) | Cancel it automatically after 3 days, without blaming the buyer | First real orders outside a live | Stock not blocked by an inactive shop |
| O-9 | **Which points rank a mini boutique?** Today the whole buyer score counts (scope 18.7, 18.8), from every seller. Since any buyer can sell (ADR 0022), two accounts could fake sales between them: each order marked delivered gives +10, whatever its price, so the risk remains | Rank only on the score earned by buying from approved sellers; the score itself does not change | Public launch | A ranking that cannot be bought |
