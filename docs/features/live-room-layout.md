# Live room layout and Buy Now chat

Owner request, 17 Dec 2026 (with a picture of another app's live room):
"when buyer press buy now it is added to his commandes and a chat is opened
with the buyer so he could ask more about the product for the live there is
a confirmation shown like this one in photo i want also all features inside
the live in image to be present and exactly placed like in image".

Only the layout of the picture is used. FripiLive keeps its own black and
white look, Arabizi text, DT prices and no other app's names or pictures.

## Buy Now

- Buy Now reserves the item as before, so it is in the buyer's order for
  this live and under Commandes at once.
- Right after, a chat with the seller opens as a sheet (`showThreadSheet`),
  with the product and the order already attached. The buyer can ask about
  the item; the sheet closes with the arrow. It also opens for a buyer who
  is 2nd or 3rd in the queue (product attached, no order yet).

## Confirmation on screen

`LiveWinnerOverlay`: when someone else buys or wins an auction, everyone in
the live sees a big white circle with the buyer's initial, the name and
"chra #001!" or "rba7 el enchère!", for 3 seconds.

## Where things sit (top to bottom)

- Top left: seller photo, name, rating (when there is one) and delivery
  time ("2j"), and the Tba3 (follow) pill. Top right: viewers and the arrow
  to leave the live.
- Under the top bar: "Etfarej w erba7" (left) and "Giveaway" (right). These
  are empty slots: they show only when a giveaway exists, and giveaways are
  not built (P3-08 waits on the owner's legal check).
- Right column: sound and settings in one box (settings: hide comments,
  leave), Partagi with the share count, Commandti, and the Boutique tile
  with the number of products.
- Bottom left: comments with avatars, the comment field, the heart and
  more reactions.
- Bottom: who leads the auction, the item card (photo or code, title,
  size and condition, price, second line, red countdown, heart), then
  Maximum (custom or automatic bid) and the main bid button, or Make an
  offer and Buy Now for a fixed price.

Commandti replaces the other app's wallet: there is no money in the app
(cash on delivery), so it shows the order in this live and its total, the
cash note and a link to all orders.

## Shop delivery time

Sellers can set "Wa9t el livraison" (1 to 15 days) in their shop. It shows
in the live header and on the shop page (`shops.delivery_days`, migration
`20261220090000_live_room_layout.sql`).

## Tests and screenshots

`test/widget/live_room_layout_test.dart`; screenshots 6, 7 and 8 in
`tool/screenshots/`.
