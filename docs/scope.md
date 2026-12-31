# FripiLive — Full Application Scope

> **Status: v1.16, 31 Dec 2026** (v1.0 validated by the owner on 14 Dec 2026; v1.1
> adds the seller voice commands, now section 18.5; v1.2 adds section 18.4; v1.3 adds
> the Arabic, French and English UI in 18.1; v1.4 adds the shop's new or second-hand
> choice in 2.2; v1.5 changes the buyer navigation in 14; v1.6 adds product tags
> and subcategories in 18.6; v1.7 makes the photos of Accueil change by themselves,
> 14; v1.8 adds buying and price offers outside a live in 2.10, 3.5, 3.6, 3.8
> and 14; v1.9 makes the face mask cover only the face in 18.4; v1.16 adds the buyer's mini boutique
> in 18.8). Written from the owner's
> full scope document, kept word for word. Pasted image links and citation icons were
> left out; the interface mockups (sections 6 to 8, 10 and 11) are kept as
> illustrative descriptions only.
>
> **Rule:** this file is the limit of the product. Any request, feature or
> technical change that is not listed here is out of scope. It is flagged to the
> owner before any work starts, and goes ahead only after the owner adds it here
> (section 19). Section 18 holds the owner's decisions; where they differ from
> sections 1 to 17, section 18 wins.

The objective is to build a **Tunisian version of Whatnot**, maintaining the same live-shopping experience, seller tools, fixed-price sales, auctions and social commerce functionality, but replacing online payments with **cash on delivery (COD)**.

Whatnot's official functionality includes live product pinning, temporary product listings, auctions, scheduled shows, automatic shipment bundling and seller performance dashboards. These will form the foundation of FripiLive.

Cash on delivery is particularly appropriate for this market, as it remains Tunisia's most common e-commerce payment method.

# FripiLive — Functional Requirements & Application Scope

## 1. Project overview

FripiLive is a Tunisian live-commerce marketplace where sellers showcase and sell products through interactive live streams, and buyers discover, watch, bid on and purchase products in real time.

The platform combines live streaming, e-commerce, social networking, inventory management and delivery management.

All purchases are paid in cash upon delivery.

### User roles

- Seller.
- Buyer.

### Target market

- Tunisian second-hand clothing sellers (Friperie).
- Clothing and fashion boutiques.
- Independent merchants.
- Small businesses.
- Accessories and beauty product sellers.
- Individuals selling eligible new or second-hand products.
- Tunisian consumers.

### Application localization

- Tunisian dinar (TND / DT).
- Arabic language with right-to-left support.
- French language.
- English language.
- Tunisian phone numbers (+216).
- Support for all 24 Tunisian governorates.
- Tunisian local time zone.
- Cash on delivery only.
- Android and iOS mobile applications.
- Responsive web-based seller dashboard.

---

# 2. Seller functional requirements

## 2.1. Authentication and onboarding

- Register using a phone number or email address.
- Log in and log out.
- Verify phone number through OTP.
- Recover forgotten passwords.
- Apply to become a verified seller.
- Submit identity verification documents.
- Submit business information where applicable.
- Track verification status.
- Receive verification notifications.
- Manage personal and business information.

## 2.2. Shop management

- Create a personalized shop.
- Define a shop name.
- Upload a shop logo and cover image.
- Add a shop description.
- Select shop categories.
- Define whether the shop sells new or second-hand products, or both.
- Configure shop contact information.
- Configure shop location.
- Define available delivery areas.
- Configure delivery fees.
- Define estimated delivery times.
- Publish shop policies.
- View public shop profile.
- View followers.
- View shop ratings and reviews.
- Display active and upcoming live sessions.
- Display available products.
- Share the shop through external social networks.

## 2.3. Product and inventory management

- Create products before starting a live session.
- Create products during a live session.
- Import existing products into a live session.
- Automatically generate unique product codes.
- Define product names.
- Define product categories.
- Define product descriptions.
- Define product conditions (new or second-hand).
- Define product sizes, colors and other attributes.
- Upload product images.
- Define available quantities.
- Choose the selling method: fixed price or auction.
- Define fixed selling prices.
- Define auction starting prices.
- Configure product availability outside live sessions.
- Reserve specific products exclusively for live sessions.
- Create temporary product listings with minimal information.
- Save products as drafts.
- Edit existing products.
- Duplicate existing products.
- Activate or deactivate products.
- Delete eligible unsold products.
- Search products by name or code.
- Filter products by category, stock and selling method.
- Monitor available, reserved and sold quantities.
- Show each product of the stock as a ticket with all its data, its available,
  reserved and sold counts, and edit and delete on it; delete asks first
  (owner, 29 Dec 2026).
- Receive low-stock notifications.
- Automatically mark unavailable products as sold out.
- Release unsold reserved stock after the live session.
- Prevent the same stock from being sold through multiple sessions simultaneously.

## 2.4. Live session preparation

- Start an immediate live session.
- Schedule a future live session.
- Define the live session title.
- Add a description.
- Upload a cover image or promotional video.
- Select the live session category.
- Add relevant tags.
- Define the primary selling method.
- Set the scheduled date and time.
- Configure recurring live sessions.
- Prepare the list of products to present.
- Import products from shop inventory.
- Create temporary live-exclusive products.
- Organize products in presentation order.
- Configure delivery settings for the live session.
- Edit scheduled live sessions.
- Cancel or reschedule upcoming live sessions.
- Share upcoming live session links.
- Notify followers about upcoming sessions.
- Allow buyers to bookmark upcoming sessions.
- View the number of interested buyers.

## 2.5. Pre-live technical preparation

- Preview the camera before broadcasting.
- Select the front or rear camera.
- Test microphone functionality.
- Test internet connection quality.
- Display streaming readiness indicators.
- Warn sellers about unstable connections.
- Automatically adapt streaming quality to network conditions.
- Provide a private rehearsal mode.
- Simulate purchases and auctions during rehearsal.
- Start the live session when ready.

## 2.6. Live-stream broadcasting

- Broadcast live video and audio.
- Display the current viewer count.
- Display elapsed live duration.
- Switch between front and rear cameras.
- Mute or unmute the microphone.
- Enable or disable the camera.
- Control the flashlight when supported.
- Adjust camera zoom when supported.
- Display streaming connection quality.
- Automatically reconnect after network interruptions.
- Display a reconnection message to viewers.
- Minimize the live interface while performing supported actions.
- Share the active live stream.
- Record live sessions according to the platform's retention policy.
- End the live session with confirmation.

## 2.7. Live shop management

- Open the product inventory without interrupting the live broadcast.
- View the Auction tab.
- View the Buy Now tab.
- View the Giveaways tab.
- View sold products.
- View available products.
- View buyer price offers.
- Search live products by name or code.
- Add new products during the live session.
- Import existing products during the live session.
- Set prices and available quantities.
- Change the presentation order.
- Pin a selected product to the live interface.
- Unpin the currently displayed product.
- Display the selected product to all viewers.
- Switch to the next product.
- Display product availability in real time.
- Receive immediate purchase notifications.
- Display buyer usernames after successful purchases.
- Automatically update inventory.
- Mark products as sold out.
- Prevent unauthorized changes to completed purchases.

## 2.8. Fixed-price selling — Buy Now

- Select a product from the live inventory.
- Define its fixed price.
- Define the available quantity.
- Pin the product on the live stream.
- Make the product available for immediate purchase.
- Allow buyers to purchase directly from the pinned product.
- Allow buyers to purchase other available fixed-price products from the live shop.
- Process competing purchase requests based on available inventory.
- Automatically reserve purchased quantities.
- Display successful purchases in real time.
- Group purchases into buyer orders.
- Automatically disable purchasing when the product is sold out.
- Update the price for future purchases without changing existing order prices.

## 2.9. Auction management

- Create auction-based products.
- Define the initial auction price.
- Configure minimum bid increments.
- Select a product to auction.
- Configure auction duration.
- Configure automatic countdown extensions for last-second bids.
- Support standard auction mode.
- Support Sudden Death auction mode without countdown extensions.
- Enable or disable pre-bidding.
- Start an auction.
- Automatically pin the auctioned product.
- Display the current highest bid.
- Display the current highest bidder.
- Display auction countdown.
- Display bidding activity.
- Display the number of participating bidders.
- Automatically determine the winning bidder.
- Automatically create a purchase for the winning bidder.
- Automatically add the winning product to the buyer's order.
- Mark the auctioned quantity as reserved.
- Display the final winning price.
- Display the auction winner to viewers.
- Restart unsuccessful auctions.
- Return unsold auction products to available inventory.
- Prevent arbitrary cancellation or price modification after an auction starts.
- Prevent the seller from running multiple simultaneous auctions within the same live session.

## 2.10. Flash sales and promotional offers

- Select fixed-price products for flash sales.
- Define temporary discounted prices.
- Define percentage or fixed-amount discounts.
- Configure flash sale duration.
- Configure available promotional quantities.
- Configure maximum quantities per buyer.
- Start and display flash sales during live sessions.
- Automatically end flash sales when the timer expires or stock is exhausted.
- Restore the original price when appropriate.
- Create seller discount codes.
- Configure coupon expiration dates.
- Configure coupon usage conditions.
- Receive price offers from buyers.
- Accept, reject or counter eligible buyer offers.
- Outside a live, receive price offers as private messages and accept, reject or counter
  them in the conversation. Accepting holds one piece at that price until the buyer
  confirms, within the shop's confirmation window.

## 2.11. Giveaways

- Create a giveaway product.
- Define giveaway eligibility conditions.
- Start a giveaway during a live session.
- Allow eligible viewers to participate.
- Display the number of participants.
- Randomly select an eligible winner.
- Announce the winner.
- Create a zero-product-price order for the winner.
- Configure who covers delivery fees.
- Maintain a giveaway history.
- Enforce transparent, legally compliant giveaway rules.

## 2.12. Live interaction and audience management

- View live comments.
- Send messages to viewers.
- Pin important messages.
- View viewer profiles.
- View the list of active viewers.
- View new followers.
- View buyer purchase activity.
- View auction bidding activity.
- Filter comments to display buyer questions.
- Filter comments from purchasing buyers.
- Hide inappropriate comments.
- Configure blocked words.
- Temporarily mute disruptive viewers.
- Block abusive users.
- Restrict purchasing or bidding to verified buyers.
- Create live polls.
- Display audience reactions.
- View poll results.
- Receive alerts when viewers purchase products.
- Receive alerts when viewers follow the shop.

## 2.13. Real-time live statistics

- Display current viewer count.
- Display peak viewer count.
- Display live session duration.
- Display total purchase requests.
- Display total products purchased.
- Display total active orders.
- Display estimated gross order value.
- Display auction revenue estimates.
- Display fixed-price revenue estimates.
- Display new followers.
- Display total live reactions.
- Display total comments.
- Display total shares.
- Display top buyers.
- Display active bidders.
- Display products remaining in stock.
- Display viewer-to-buyer conversion rate.

## 2.14. Post-live session management

- View the completed live session summary.
- View products sold during the session.
- View unsold products.
- View auction results.
- View buyers and their purchases.
- View total generated order value.
- View estimated delivery costs.
- View new followers acquired.
- View average and peak viewer counts.
- View live engagement statistics.
- Access the live recording when available.
- Create short clips from the recorded live session.
- Automatically organize purchases by buyer.
- Export live session results.
- Prepare orders for delivery.

## 2.15. Order management dashboard

- View all received orders.
- View orders grouped by live session.
- View orders grouped by buyer.
- Automatically combine purchases from the same buyer during the same live session.
- View individual purchased products.
- View product codes.
- View purchased quantities.
- View fixed prices or final auction prices.
- View order subtotal.
- View applied discounts.
- View delivery fees.
- View total cash-on-delivery amount.
- View buyer names and verified contact information.
- View buyer delivery addresses.
- Search orders by buyer, phone number, order number or product code.
- Filter orders by status and date.
- Confirm orders.
- Contact buyers for order confirmation.
- View unconfirmed orders.
- Cancel eligible orders with a documented reason.
- Review buyer cancellation requests.
- Process eligible partial cancellations.
- Adjust reservations after valid cancellations.
- Mark orders as prepared.
- Add internal preparation notes.
- Generate packing lists.
- Generate delivery labels.
- Export orders to CSV or Excel.

## 2.16. Delivery management

- Configure delivery prices by governorate or delivery zone.
- Configure free-delivery conditions.
- Select a delivery company where integrations are available.
- Group eligible purchases into a single package.
- Split orders into multiple packages when necessary.
- Generate a unique shipment reference.
- Generate shipping labels.
- Submit shipment information to integrated delivery companies.
- Manually register external shipments.
- Assign tracking numbers.
- Track shipment status.
- View delivered orders.
- View refused deliveries.
- View failed delivery attempts.
- View returned packages.
- Request a new delivery attempt where supported.
- Receive delivery status notifications.
- Monitor delivery company performance.
- Track expected and collected cash-on-delivery amounts.
- Record external cash settlements.
- Reconcile collected cash against completed deliveries.

## 2.17. Financial dashboard

- View total order value.
- View confirmed order value.
- View estimated revenue from active orders.
- View actual delivered sales revenue.
- View cash collected by delivery companies.
- View cash awaiting settlement.
- View externally received cash settlements.
- View delivery expenses.
- View discounts granted.
- View canceled order values.
- View refused delivery values.
- View returned order values.
- View estimated net revenue.
- View daily, weekly, monthly and yearly statistics.
- Filter financial statistics by live session.
- Export financial reports.

No online payment collection, platform-held balance or electronic payout system is included.

## 2.18. Seller analytics

- View total sales performance.
- View total completed orders.
- View total products sold.
- View best-selling products.
- View best-performing categories.
- View best-performing live sessions.
- View average order value.
- View average auction selling price.
- View viewer-to-buyer conversion rate.
- View follower growth.
- View repeat buyer rate.
- View order confirmation rate.
- View successful delivery rate.
- View cancellation rate.
- View return and refusal rates.
- Compare performance across different periods.
- View customer satisfaction ratings.
- View seller performance score.
- Export analytical reports.

## 2.19. Seller reputation and loyalty

- Receive ratings from buyers with completed purchases.
- Display average seller rating.
- Display verified buyer reviews.
- Respond to reviews.
- Report abusive reviews.
- View seller performance indicators.
- Participate in the platform's seller ranking system.
- Create seller-specific loyalty programs.
- Define eligible loyalty rewards.
- Offer discounts to returning buyers.
- Reward repeat purchases.
- Create special offers for loyal customers.
- View returning customer statistics.

## 2.20. Seller messaging

- Receive private messages from buyers.
- Send private messages to buyers.
- View conversation history.
- Communicate regarding specific orders.
- Share product information.
- Confirm delivery details.
- Receive new message notifications.
- Block or report abusive accounts.

---

# 3. Buyer functional requirements

## 3.1. Authentication and profile

- Create a buyer account.
- Register using a phone number or email address.
- Verify a Tunisian phone number through OTP.
- Log in and log out.
- Recover account access.
- Set a username.
- Upload a profile picture.
- Manage personal information.
- Add multiple delivery addresses.
- Select a default delivery address.
- Manage language preferences.
- Manage notification preferences.
- Manage privacy settings.

## 3.2. Home feed and live discovery

- Discover currently active live sessions.
- Discover upcoming scheduled live sessions.
- View personalized live recommendations.
- View popular live sessions.
- View trending sellers.
- View newly registered sellers.
- Browse product categories.
- Browse active sessions by category.
- Search for sellers, products and live sessions.
- Filter by product category.
- Filter by price range where applicable.
- Filter by seller location.
- Filter by seller rating.
- Filter by fixed-price or auction format.
- Discover followed sellers.
- Discover recommended products.
- View live previews.
- Navigate between active live sessions.

## 3.3. Seller discovery and social features

- View seller profiles.
- View seller descriptions.
- View seller shop information.
- View seller ratings and reviews.
- View available products.
- View active and upcoming live sessions.
- View previous public live clips.
- Follow or unfollow sellers.
- Bookmark products.
- Bookmark upcoming live sessions.
- Save searches.
- Share seller profiles.
- Share live sessions.
- Report suspicious sellers or content.

## 3.4. Live-stream viewing

- Join an active live session.
- Watch live video and audio.
- View the seller's name and profile picture.
- View seller verification status.
- View live viewer count.
- View pinned products.
- View product images, names, codes and prices.
- View available stock.
- View auction countdowns.
- View the current highest bid.
- View auction results.
- Send live comments.
- Ask questions about products.
- React to live streams.
- Participate in live polls.
- Participate in eligible giveaways.
- Follow the seller directly from the live.
- Share the live session.
- Open the live shop without interrupting video playback.
- Automatically reconnect after connection interruptions.
- Report inappropriate live content.

## 3.5. Live shop browsing

- Open the seller's live product inventory.
- Browse auction products.
- Browse fixed-price products.
- Browse upcoming auction products.
- Browse available promotional products.
- View sold-out products.
- Search products within the live shop.
- View individual product details.
- Bookmark interesting products.
- Submit price offers for eligible products.
- Submit a price offer outside a live too ("Proposi soum" on the product page): it reaches
  the seller as a private message, with the same rules as in a live.
- Purchase available fixed-price products even when they are not pinned.

## 3.6. Fixed-price purchases

- Select the currently displayed product.
- View its fixed selling price.
- Select a quantity when multiple units are available.
- Review the purchase amount and applicable delivery costs.
- Confirm the purchase directly during the live session.
- Reserve the product upon successful confirmation.
- Receive immediate purchase confirmation.
- Receive an error message if another buyer purchased the remaining stock first.
- Continue watching the live stream after purchasing.
- Purchase multiple products during the same live session.
- Automatically add purchases to the same seller order.
- View the current order total during the live session.
- Outside a live (owner, 28 Dec 2026): buy an available fixed-price product from its
  product page with "Echri taw".
- Choose the delivery address and see product + delivery = total before confirming;
  cash on delivery only.
- One piece per purchase; the piece is reserved when the order is sent to the seller.
  When the stock is gone the product is sold out, with no waiting line.
- Products reserved for lives, auction products and drafts cannot be bought this way.

## 3.7. Auction participation

- View available auction products.
- View auction starting prices.
- View active auction timers.
- View the current highest bid.
- Place incremental bids.
- Enter custom bid amounts.
- Configure maximum automatic bids.
- Place pre-bids on eligible upcoming auctions.
- Receive real-time bid confirmations.
- Receive outbid notifications.
- View whether the buyer currently holds the highest bid.
- View countdown extensions when applicable.
- Receive auction victory notifications.
- Receive auction loss notifications.
- Automatically reserve won products.
- Automatically add auction wins to the active order.
- View final auction prices.
- View personal bidding history.

## 3.8. Multiple-product purchasing and order bundling

- Purchase several products from the same seller.
- Combine fixed-price purchases and auction wins.
- Automatically group purchases made during the same live session.
- View all reserved products.
- View individual product prices.
- View product codes and quantities.
- View subtotal and delivery fees.
- View discounts and rewards applied.
- View the total amount payable upon delivery.
- Continue adding products until the live session ends.
- Submit or finalize the grouped order.
- Receive a complete order summary.
- Outside a live, each "Echri taw" or accepted offer is its own order. Orders from the
  same seller to the same address that have not left yet travel in one package with one
  delivery fee.

## 3.9. Cash-on-delivery checkout

- Use a verified phone number.
- Provide the recipient's full name.
- Select the delivery governorate.
- Select the delegation or locality.
- Provide the city and postal code where applicable.
- Provide the full delivery address.
- Add a secondary phone number if necessary.
- Add delivery instructions.
- Select an available delivery option.
- View applicable delivery charges.
- View the final order amount in TND.
- Confirm the cash-on-delivery order.
- Receive order confirmation notifications.
- Pay the courier in cash when receiving the package.

No credit card, bank card, online wallet or electronic payment information is required.

## 3.10. Order tracking

- View active orders.
- View previous orders.
- View individual order details.
- View the seller associated with an order.
- View all purchased product codes.
- View purchase and auction prices.
- View total delivery charges.
- View the amount payable upon delivery.
- View order confirmation status.
- View package preparation status.
- View shipment tracking information.
- Track delivery progress.
- Receive delivery notifications.
- Confirm order receipt.
- View canceled orders.
- View returned orders.
- Contact the seller regarding an order.

## 3.11. Cancellations, returns and disputes

- Request cancellation before shipment where eligible.
- Request cancellation of an individual product.
- Submit a cancellation reason.
- View cancellation request status.
- Report damaged products.
- Report missing products.
- Report incorrect products.
- Report products that do not match their live description.
- Submit supporting photographs.
- Access available video purchase receipts.
- Request an eligible return.
- Track return request status.
- Communicate with the seller to resolve order issues.
- Record agreed offline refunds where applicable.

## 3.12. Ratings and reviews

- Rate sellers after successful delivery.
- Submit a star rating.
- Submit a written review.
- Upload review photographs.
- Rate product quality.
- Rate seller communication.
- Rate packaging quality.
- Rate product description accuracy.
- View previous reviews.
- Report inappropriate reviews.

## 3.13. Loyalty and rewards

- Earn loyalty points for completed purchases.
- View accumulated points.
- View reward history.
- Access seller-specific loyalty programs.
- Unlock loyalty badges.
- Receive discount coupons.
- Redeem eligible rewards against future orders.
- Receive special offers from followed sellers.
- Participate in promotional campaigns.

Loyalty points are promotional rewards only and cannot be withdrawn or transferred as money.

## 3.14. Buyer messaging

- Initiate private conversations with sellers.
- Ask questions about available products.
- Communicate regarding active orders.
- Receive seller responses.
- Share product references.
- Receive new message notifications.
- View message history.
- Block or report abusive users.

## 3.15. Notifications

- Receive alerts before bookmarked live sessions begin.
- Receive alerts when followed sellers go live.
- Receive upcoming auction reminders.
- Receive outbid notifications.
- Receive auction victory notifications.
- Receive purchase confirmation notifications.
- Receive order confirmation notifications.
- Receive order status updates.
- Receive shipment and delivery updates.
- Receive cancellation and return updates.
- Receive private message notifications.
- Receive promotional offers.
- Receive loyalty reward notifications.
- Configure notification preferences.

---

# 4. Shared platform functionality

## 4.1. Streaming engine

- Integrate an existing managed live-streaming provider.
- Support real-time video broadcasting.
- Support low-latency playback suitable for interactive auctions.
- Support adaptive streaming quality.
- Support multiple simultaneous live sessions.
- Support multiple viewers per live session.
- Monitor streaming health.
- Recover from temporary network interruptions.
- Support stream recording and controlled retention.
- Synchronize commercial events with the video presentation.

## 4.2. Real-time event system

- Synchronize pinned products across connected viewers.
- Synchronize product prices.
- Synchronize available quantities.
- Synchronize purchase confirmations.
- Synchronize auction countdowns.
- Synchronize current highest bids.
- Synchronize auction results.
- Synchronize live comments and reactions.
- Synchronize viewer counts.
- Recover missed events after reconnection.

## 4.3. Inventory and transaction integrity

- Prevent overselling.
- Prevent duplicate purchases.
- Prevent duplicate order creation.
- Use atomic inventory reservation operations.
- Preserve prices at the time of purchase.
- Maintain inventory movement history.
- Maintain auction bid history.
- Validate auction deadlines on the server.
- Automatically release expired or canceled reservations.
- Prevent sellers from manipulating completed sales.
- Prevent buyers from submitting invalid bids.

## 4.4. Recommendation and ranking engine

- Recommend live sessions based on buyer interests.
- Recommend relevant categories.
- Recommend followed and similar sellers.
- Consider seller ratings.
- Consider live session popularity.
- Consider buyer engagement.
- Consider successful delivery rates.
- Consider seller cancellation rates.
- Consider verified complaints.
- Provide discovery opportunities for new sellers.
- Detect artificial engagement and ranking manipulation.

## 4.5. Trust, security and fraud prevention

- Verify seller identities.
- Verify buyer phone numbers.
- Detect duplicate or fraudulent accounts.
- Detect suspicious bidding activity.
- Prevent sellers from artificially increasing their own auction prices.
- Detect repeated unconfirmed orders.
- Detect repeated unjustified delivery refusals.
- Maintain internal buyer reliability indicators.
- Apply proportionate purchase restrictions to abusive accounts.
- Allow users to report inaccurate account restrictions.
- Protect personal and delivery information.
- Prevent unauthorized access to seller orders.
- Protect authentication and session tokens.
- Apply request rate limiting.
- Maintain important transaction audit logs.
- Allow users to report harmful or prohibited content.
- Provide platform-level safety and dispute-handling procedures.

## 4.6. Media and video receipts

- Store product photographs.
- Store seller profile images.
- Store live session cover images.
- Record eligible live sessions.
- Associate product presentation timestamps with purchases.
- Generate short video receipts showing purchased products.
- Allow buyers to access their purchase video receipts.
- Allow sellers to retrieve relevant sales evidence.
- Generate short promotional clips from live sessions.
- Apply recording retention and privacy policies.

---

# 5. Explicitly excluded functionality

- Online card payments.
- Bank card registration.
- Stripe payment integration.
- PayPal integration.
- Online payment gateways.
- Electronic wallets.
- Buyer wallet balances.
- Seller withdrawable platform balances.
- Online deposits.
- Electronic payment escrow.
- Automated electronic refunds.
- Platform-operated bank payouts.
- Cryptocurrency payments.
- Additional application user roles.

Cash collection and settlement occur outside the platform, while FripiLive records and tracks their status.

# 6. Seller live interface specification

This is the most important screen in the entire application. It should closely follow Whatnot's interaction model.

*Illustrative mockup (example data):* the top bar shows the shop name **Fripi Store**,
the elapsed time **00:42:18**, a **LIVE** badge and **248** viewers, with live totals
**Order value 785 DT**, **Orders 23**, **Sold 37**. The video fills the screen, with a
side bar **Shop · Add · Orders · Gift · Camera · More**. The chat shows comments and
purchase events, for example "Sarra: fama taille M?", "Yassine: prix svp",
"Amira purchased product #024", "Mariem: warina eli ba3dou". The bottom card shows
**PINNED PRODUCT · #025**, *Vintage denim jacket*, "Quantity: 1 · Auction", **15 DT**,
a **Start auction** button and **Select next product**.

### Seller live controls

| Control      | Function                            |
| ------------ | ----------------------------------- |
| Shop         | Open live inventory                 |
| Add          | Quickly create a product            |
| Orders       | View purchases in real time         |
| Auction      | Configure and start an auction      |
| Pin          | Display a product to buyers         |
| Next product | Change the presented item           |
| Flash sale   | Start a temporary discount          |
| Giveaway     | Launch a giveaway                   |
| Viewers      | Display viewers and live statistics |
| Chat         | Interact with buyers                |
| Camera       | Switch cameras                      |
| Microphone   | Mute or unmute audio                |
| Share        | Share the live stream               |
| More         | Access additional settings          |
| End live     | Finish the session                  |

Whatnot uses similar live shop, pinning, auction and audience management controls.

# 7. Product creation interface

The seller should be able to prepare all products before the live and also add products spontaneously during the live.

*Illustrative mockup, "Create live product":* **Product code: #001 · Automatically
generated**, Product name, Selling method (**Fixed price** / **Auction**), Initial price
(DT), Quantity, Condition (**New** / **Second-hand**), and an **Add product to live**
button. Below it, **Prepared inventory** lists the products ready for the live
("0 listings · Add a product to test the workflow").

# 8. Buyer live interface

*Illustrative mockup:* the top bar shows **Fripi Store**, "★ 4.8 · Verified seller",
a **+ Follow** button and a **LIVE** badge over the video. The chat shows comments and
auction events, for example "Sarra: 9adech taille?", "Ahmed: 20dt", "Mariem is the
highest bidder". The bottom card shows **#025 · LIVE AUCTION**, *Vintage denim jacket*,
"Current highest bid **20 DT**", the countdown **00:12**, a **Bid 21 DT** button,
"Cash on delivery", and "Your current order: 3 products · **65 DT**".

# 9. Complete business workflow

1. **Seller prepares products** — Name, code, selling method, price, quantity.
2. **Seller starts the live** — Followers receive notifications.
3. **Seller pins a product.**
   - **Fixed price** — Buyer confirms purchase.
   - **Auction** — Highest valid bidder wins.
4. **Product reserved automatically** — Available stock decreases.
5. **Products grouped by buyer** — Buyer continues purchasing during the live.
6. **Live session ends** — Order summary and delivery details confirmed.
7. **Seller prepares package** — Product codes, packing list and delivery label.
8. **Delivery company collects package.**
9. **Buyer pays cash upon delivery.**
10. **Order completed** — Loyalty points, rating and seller revenue updated.

# 10. Automatic order bundling example

Imagine a buyer joins a two-hour FripiLive session and purchases several products.

**Order #FRP-10248** — Buyer: Mariem · Sousse — Cash on delivery

| Product | Code · Method | Price |
|---|---|---|
| Denim jacket | #001 · Auction | 22.00 DT |
| Black T-shirt | #012 · Fixed price | 15.00 DT |
| Vintage jeans | #018 · Auction | 30.00 DT |
| Sweater | #024 · Fixed price | 20.00 DT |
| **Subtotal** | | 87.00 DT |
| **Delivery** | | 8.00 DT |
| **Cash payable on delivery** | | **95.00 DT** |

**4 products · 1 order · 1 package**

Delivery pricing in this example is illustrative and configurable.

This is inspired by Whatnot's Smart Bundling functionality, which combines eligible purchases to simplify shipping and reduce shipping costs.

# 11. Order lifecycle

1. Products reserved
2. Awaiting buyer confirmation
3. Order confirmed
4. Preparing package
5. Ready for pickup
6. Shipped
7. Out for delivery
8. Delivered — cash collected
9. Completed

**Alternative statuses:** Expired, Canceled, Delivery failed, Refused, Returning, Returned, Disputed.

The order status, cash collection status and seller settlement status should be managed separately. A package being delivered does not necessarily mean the delivery company has already transferred the cash to the seller.

# 12. Critical Tunisian adaptation — COD security

The biggest difference between FripiLive and Whatnot is that Whatnot processes electronic payments, whereas FripiLive cannot immediately collect money from an auction winner.

This introduces an important business risk: buyers can win auctions or reserve products and then refuse to confirm or receive them.

| Risk                                   | Proposed solution                        |
| -------------------------------------- | ---------------------------------------- |
| Fake accounts                          | Mandatory phone OTP verification         |
| Fake purchases                         | Buyer confirmation before shipment       |
| Fake auction bids                      | Verified buyers and bidding restrictions |
| Buyers reserving too many items        | Configurable reservation limits          |
| Unconfirmed orders                     | Reservation expiration                   |
| Repeated unjustified delivery refusals | Buyer reliability indicators             |
| Seller fake bidding                    | Suspicious bidding detection             |
| Products not matching description      | Video purchase receipts                  |
| Product sold to two buyers             | Atomic stock reservation                 |
| Fake delivery confirmation             | Delivery tracking and collection records |

A buyer must understand that winning an auction creates a purchase commitment, subject to applicable cancellation and consumer protection rights.

# 13. Application screens

**Seller screens:** 01 Registration & verification · 02 Seller Hub · 03 Shop profile ·
04 Inventory · 05 Create product · 06 Schedule live · 07 Pre-live test ·
08 Live broadcaster · 09 Live inventory · 10 Auction settings · 11 Live statistics ·
12 Order management · 13 Order details · 14 Delivery management ·
15 Financial dashboard · 16 Seller analytics · 17 Messages · 18 Reviews ·
19 Rewards · 20 Settings.

**Buyer screens:** 01 Registration & login · 02 Home feed · 03 Discover & search ·
04 Categories · 05 Seller profile · 06 Following · 07 Upcoming lives ·
08 Live viewer · 09 Live shop · 10 Product details · 11 Bidding interface ·
12 Current order · 13 COD checkout · 14 Order history · 15 Order details ·
16 Delivery tracking · 17 Messages · 18 Notifications · 19 Rewards ·
20 Account settings.

# 14. Recommended navigation

- **Buyer navigation (owner, 28 Dec 2026):** Accueil · Live · Lawwej · Commandes · Profil.
  - **Accueil:** a feed of products for sale, two photos per row, newest first, with
    tabs to sell, see everything, see the products of one governorate, or pick a
    category. A product opens its page: photos, price, details, tags, the seller's
    location and the delivery price. A fixed-price product has two buttons there,
    "Echri taw" and "Proposi soum" (3.6, 3.5), also when there is no live. Auction
    products are still sold only in a live. A product with several photos shows them one
    after the other by itself.
  - **Shop page (owner, 29 Dec 2026):** each seller's page shows their products one
    per row as tickets, in the same container as the seller's stock: photos that change
    by themselves, the code, the name, the price, the category, size, colour,
    condition and description, and "Echri taw" and the bookmark for a fixed-price
    product. Never the seller's counts. A product opens the same product page.
  - **Live (owner, 29 Dec 2026):** the lives on air, one per screen, swiped up for the
    next one like short videos; the live on screen plays in place. A bar over the top
    holds the search, the category groups and subcategories, the filter sheet (tags,
    governorate, seller rating, Buy Now or auction, price), the filters in use and the
    messages. The upcoming lives and the seller lists open from a button in that bar,
    and from the last page after the last live.
  - **Lawwej:** search and filters (unchanged).
  - **Location default (owner, 29 Dec 2026):** Accueil, Live and Lawwej open on the
    governorate of the buyer's default delivery address, and follow it when it changes.
    A governorate the buyer picks, or "Kol el wilayet", then stays on that screen.
    Without an address they open on every governorate, and when nothing at all is found
    near the buyer they show every governorate instead of an empty page.
  - **Mini boutique (owner, 31 Dec 2026):** a buyer opens theirs from the profile; see
    18.8 for what it holds and where its items show.
  - **Profil:** lists every seller the buyer follows ("Suivies") and opens the saved
    page (followed sellers' lives, saved lives, products and searches). There is no
    Following tab any more.
- **Seller navigation (Seller Hub):** Hub · Stock · Go Live · Orders · Profile.

# 15. Development roadmap

Although this is the complete application scope, I would divide development into four phases rather than implement everything simultaneously.

- **Phase 1 — Core MVP · Live commerce:** Authentication, seller shops, product inventory, live streaming, product pinning, fixed-price purchases, live auctions, comments, stock synchronization, bundled orders and cash-on-delivery checkout.
- **Phase 2 — Business operations · Order and delivery management:** Delivery company integrations, shipment tracking, financial dashboards, order confirmation, cancellations, returns, seller verification enhancements and basic analytics.
- **Phase 3 — Community and growth · Social commerce:** Advanced recommendations, seller rankings, private messaging, flash sales, giveaways, coupons, loyalty points and advanced audience analytics.
- **Phase 4 — Advanced functionality · Platform optimization:** Automatic bidding, pre-bidding, video receipts, live recordings, shoppable clips, multi-device seller controls and advanced delivery bundling.

# 16. Technical modules

| Module                  | Responsibility                             |
| ----------------------- | ------------------------------------------ |
| Authentication          | Accounts, OTP and permissions              |
| User management         | Buyer and seller profiles                  |
| Shop management         | Seller storefronts                         |
| Product management      | Products, codes and prices                 |
| Inventory               | Stock and reservations                     |
| Streaming               | Live video and audio                       |
| Live session management | Scheduling and broadcasting                |
| Real-time gateway       | WebSocket events                           |
| Auction engine          | Bidding, countdowns and winners            |
| Purchase engine         | Fixed-price transactions                   |
| Order management        | Purchase grouping and confirmation         |
| Delivery                | Shipping and tracking                      |
| COD accounting          | Cash collection and reconciliation records |
| Messaging               | Private communication                      |
| Live chat               | Comments and reactions                     |
| Notifications           | Push notifications and SMS                 |
| Recommendation engine   | Personalized discovery                     |
| Reputation engine       | Reviews and reliability scores             |
| Loyalty engine          | Points, coupons and rewards                |
| Media management        | Images, recordings and clips               |
| Analytics               | Seller and live statistics                 |
| Fraud prevention        | Suspicious transactions and account abuse  |

# 17. Business decisions still to define

| Decision                 | Proposed approach                                                           |
| ------------------------ | --------------------------------------------------------------------------- |
| Application monetization | Seller subscription, usage-based billing or commission collected externally |
| Order confirmation       | Automatic purchase reservation followed by COD order confirmation           |
| Reservation expiration   | Configurable confirmation window                                            |
| Delivery partners        | Integrate selected Tunisian delivery companies                              |
| Delivery pricing         | Configurable per seller and delivery zone                                   |
| Auctions                 | Standard and Sudden Death                                                   |
| Buyer restrictions       | Phone verification and behavioral reliability                               |
| Seller ranking           | Ratings, completed deliveries, engagement and reliability                   |
| Streaming provider       | Evaluate latency, pricing and mobile broadcasting support                   |
| Returns                  | Defined seller and platform policies compliant with Tunisian law            |
| Recording retention      | Configurable retention period                                               |
| Giveaways                | Subject to applicable Tunisian promotional rules                            |

The Whatnot features are based on its public documentation, while COD workflows, Tunisian localization, product-code management and the proposed development phases are adaptations for FripiLive. Specific delivery contracts, legal policies and monetization rules still need validation.

### Main objective

**FripiLive should make selling through a live stream as simple as presenting a product in front of a camera.**

The application should automatically handle everything else: product identification, prices, auctions, stock, buyer identification, purchase confirmation, order grouping, delivery tracking and sales statistics.

---

# 18. Owner decisions and open questions

*Added by the team; not part of the owner's text. Where a decision below differs
from sections 1 to 17, the decision wins.*

## 18.1. Decided by the owner (14 Dec 2026)

- **Streaming: LiveKit.** LiveKit Cloud (free plan) now, a self-hosted LiveKit server
  at launch. This meets section 4.1 and closes the "Streaming provider" line of
  section 17.
- **Buy Now stays** (sections 2.8 and 3.6). On the seller side, each item shows the
  first 3 buyers who pressed Buy, in the order they pressed. Buyer 1 gets the item
  reserved; if buyer 1 does not confirm, the seller calls buyer 2, then buyer 3.
- **Platforms: Android and iOS.** This replaces the earlier "Android only, no Mac"
  choice. How iOS is built is in 18.2.
- **Login: Google (Gmail) sign-in.** No SMS codes. The phone number (+216) is typed in
  at checkout for the courier, without an SMS check. The phone OTP lines in sections
  2.1, 3.1, 3.9, 4.5 and 12 are not built unless the owner adds them later, since each
  SMS costs money.
- **UI language: Tunisian Arabizi by default.** Arabic, French and English (section 1)
  were added on the owner's ask (27 Dec 2026, translations validated by the owner the
  same day): the language is picked on the login screen, before entering the app, and
  can be changed later in the profile. The choice stays on the phone. Arabic shows
  right to left; the video is never mirrored.
- **Product code and price** are set the easiest way: the code is generated
  automatically (section 2.3) and the price is quick to pick.
- **Cost:** keep costs to a minimum. Anything that costs money (recordings, video
  receipts, clips, SMS, delivery company integrations, paid plans) is priced and
  shown to the owner before it is built.

## 18.2. Decided by the owner (14 Dec 2026, second round)

- **iOS without a Mac:** iOS is built on GitHub's hosted Mac machines, which are free
  while the repository stays public (otherwise about 0.062 USD a minute); Codemagic's
  free 500 Mac minutes a month are the backup. To put the app on iPhones (TestFlight)
  or the App Store, the owner opens an Apple Developer account, 99 USD a year, when
  ready. Until then, iOS is only built and tested in CI. Prices checked on 14 Dec 2026
  on Apple's developer site, GitHub's billing docs and Codemagic's pricing docs.
- **Web seller dashboard** (section 1): after the Android and iOS apps, not in Phase 1.
- **Phasing:** this whole document is the scope, but only Phase 1 (section 15) is
  built now. Later phases start only on the owner's word.
- **Item check:** the 5-point item check from the first request is dropped. A product
  can be pinned once it has a code, a selling method, a price and a quantity.
- **Seller verification and disputes** (sections 4.5 and 11): the owner handles them
  by hand in the database dashboard. Since v1.15 (18.7) a mock-mode admin screen also
  shows them; a real admin role in production still waits for the backend decision.

## 18.3. Outside this scope

Anything not written in sections 1 to 18 is out of scope, in addition to section 5.
For example: online payment of any kind, a separate admin, moderator or courier app
(the in-app admin screen of 18.7 is allowed),
desktop apps, a smart TV or web buyer app, and sales outside Tunisia.

## 18.4. Face mask for the seller (25 Dec 2026)

Asked by the owner on 23 and 25 Dec 2026.

- A seller can cover only their face with a cartoon face that follows the head, before
  and during a live. Hair, clothes, hands, products and the room stay real.
- It is free and runs on the seller's phone. The mask covers only the face, never the
  whole picture (owner, 29 Dec 2026). When no face is found, the picture shows as it
  is and the seller sees a warning. If the mask stops, the picture stays paused on the
  last masked one (or black if there is none), the seller sees why, and can try again.
- Android first. On iPhone the button stays hidden until its native part is built.

## 18.5. Seller voice commands (added 22 Dec 2026, v1.1)

Numbered 18.4 until the face mask took that number on 25 Dec 2026; the content is unchanged.

Asked for and approved by the owner on 22 Dec 2026.

- During a live, the seller says a product code, its price and its quantity in French
  (for example "code 25, prix 15 dinars, quantité 3"). The app writes them by itself
  and pins that product.
- "Suivant" moves to the next product, like the existing "Elli ba3dou" button.
- The code belongs to a product that already exists: codes stay automatic (18.1).
  Creating a product by voice is not included.
- What was heard is shown to the seller first, who can cancel it before buyers see it.
- Speech recognition runs on the phone with a local model: no subscription and no
  per-minute cost. The seller downloads the model once.
- A small recognition test (Tunisian speakers of French, live background noise) and a
  check of the model's licence come before the rest is built.

## 18.6. Categories, tags and filtering (added 28 Dec 2026, v1.6)

Asked for by the owner on 28 Dec 2026.

- A large choice of categories, in groups with subcategories (for example accessoires,
  bit noum, sala; and vestoett, mrawel, costume under 7wayej).
- Products have tags, like lives (2.4). The seller ticks them in a ready-made list, for
  products and for lives, and never types them.
- Buyers filter by product name, description, category and tag, and see the matching
  products as well as the lives.

## 18.7. Scores, public money figures and admin screen (added 31 Dec 2026, v1.15)

Asked for by the owner on 31 Dec 2026 and validated after three rounds.

- **Points ledger.** Every point change is a ledger line (person, order or report, kind,
  points, date); kinds: order, rating, adminAdjustment, reversal. Points are a reliability
  score only: no money value, never withdrawn, separate from loyalty points (3.13) and
  from the trust levels (4.5).
- **Buyer score:** +10 when an order is delivered; -10 when it expires, is refused, or
  fails delivery because of the buyer. No cap; it can go negative.
- **Seller points:** the average of the stars buyers give, times 2, on a scale of 0 to 10
  (0 stars = 0, 5 stars = 10), one decimal; "-" when there are no ratings. Each
  completed order also adds a ledger line of +1 that does not change the 0 to 10 figure.
- **Ratings:** only a buyer with a delivered order from that seller, once per order.
- **Money, always public:** every profile shows "money bought" (buyer) and "money sold"
  (seller), in TND, delivered orders only, all-time, for every viewer.
- **Buyer reports a seller:** from the seller's page, a reason from a fixed list and an
  optional note; one open report per seller.
- **Admin screen (mock/dev builds only):** an admin lists buyers and sellers (search,
  filters), sees each person's statistics and ledger, assigns plus or minus points with a
  reason, and closes or reopens a seller profile (reason and confirmation). A closed
  seller cannot go live, publish products or take new orders; the public page says
  "closed"; data is kept; open orders can still be delivered or cancelled. Only sellers
  can be closed. A real admin sign-in waits for the backend decision
  (`docs/architecture/09-open-decisions.md`).

## 18.8. Mini boutique for buyers (added 31 Dec 2026, v1.16)

Asked for by the owner on 31 Dec 2026.

- A buyer who is not a seller puts items up for sale in a personal mini boutique, from a
  button in the profile ("Habat haja lel bi3"), without a seller application.
- At most 5 items on sale at once per buyer. A category is required on every item.
- The account stays a buyer: no lives, no auctions, no seller studio.
- Any other buyer finds these items in Lawwej. On the Accueil, a buyer's item shows to
  someone only when its category is one they pick or searched for, or as a
  recommendation ("Lik inti").
- Sellers' products always come first. Buyers' items come after them, ordered by the
  buyer score (18.7) of the buyer who listed them, highest first. Which points is the
  team's pick (the owner wrote "score les buyers"); the owner can still change it.
- Items show as tickets, like a marketplace.
- Team default, until the owner says otherwise: the buyer who sells handles the order,
  the delivery and the cash as a seller does (3.6, 3.8), and price offers work the same
  way (2.10).

# 19. Changing this file

1. The owner asks for the change.
2. It goes through the prompt-engineer loop (`CLAUDE.md`) and the owner says OK.
3. This file is updated first, with the date and version, then the work starts.

**Change log**

- v1.1, 22 Dec 2026: seller voice commands in French added (18.5, numbered 18.4 until 25 Dec).
- v1.2, 25 Dec 2026: face mask for the seller added (18.4).
- v1.3, 27 Dec 2026: Arabic, French and English UI added (18.1).
- v1.4, 28 Dec 2026: new or second-hand choice for the whole shop added (2.2).
- v1.5, 28 Dec 2026: buyer navigation changed to Accueil, Live, Lawwej, Commandes, Profil;
  Accueil is a product feed and followed sellers move to the profile (14).
- v1.6, 28 Dec 2026: subcategories, product tags and wider buyer filters added (18.6).
- v1.7, 28 Dec 2026: in Accueil, a product's photos change by themselves (14).
- v1.8, 28 Dec 2026: buying ("Echri taw") and price offers ("Proposi soum", sent as a
  private message) outside a live, and the seller's shop page shown like Accueil
  (2.10, 3.5, 3.6, 3.8, 14).
- v1.9, 29 Dec 2026: the face mask covers only the face; no more blurred or black
  whole picture when no face is found, and a stopped mask pauses on the last masked
  picture with its reason and a retry (18.4).
- v1.10, 29 Dec 2026: the Live tab is a swipe feed of lives on air with a filter bar on
  top; upcoming lives and sellers open from that bar (14, 3.2).
- v1.11, 29 Dec 2026: the seller's stock and the buyer's shop page show each product as a
  ticket; edit and delete on each stock ticket, delete asks first (2.3, 14).
- v1.12, 29 Dec 2026: the buyer's live room looks like the seller's: the video fills the
  screen and the controls float over it (top bar, viewer, timer and connection pills,
  side column, comments in a see-through box, product and buttons at the bottom); every
  buyer feature stays, with no seller controls (14).
- v1.13, 29 Dec 2026: the location filter of Accueil, Live and Lawwej starts on the
  governorate of the buyer's default address (14).
- v1.14, 30 Dec 2026: the app keeps each buyer's own searches and the products, lives
  and shops they open (90 days, at most 300 steps, never shown to anyone else, a
  "Fasakh" in the profile clears it). The Accueil starts with a "Lik inti" row of
  products picked from it (category, tags, size, seller, words searched, price,
  newness), and the Live tab order also uses it; a new buyer gets the best sellers'
  newest products (3.2, 4.4, 14).
- v1.15, 31 Dec 2026: buyer score and seller points (stars x 2, 0 to 10), public money
  bought and sold on every profile, buyer reports of a seller, and a mock-mode admin
  screen to manage users, assign points and close seller profiles (18.7).
- v1.16, 31 Dec 2026: mini boutique for buyers: up to 5 items, no application, no lives,
  always below sellers' products and ordered by the buyer's score (18.8, 14).
