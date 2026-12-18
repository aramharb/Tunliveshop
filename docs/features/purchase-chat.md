# Purchase chat

Owner's ask (18 Dec 2026): each time a buyer wants a product, the seller
gets an alert with who it is and their phone, and a button to open the chat.
When the buyer confirms the order, they get a "talk to the seller" button,
and the first message goes with the confirmation: name, address, phone,
and which pieces (code and price) they want.

## Seller

- Every Buy Now press, held (#1) or in line (#2, #3), sends the seller a
  `buyRequest` notification (Selling group):
  "Mariem theb techri #001 Robe a7mar b 45.000 DT (fil saf, ra9m 2)".
- Under it: the buyer's phone ("Tel: +216 22 123 456"), from their profile,
  or from their default delivery address; "Ma 7attech noumrou" if neither.
- "Ftah chat" opens the chat with that buyer about the product. The same
  chat button sits on each buyer row of the product's line in the live.
- The shop may now write first to anyone who pressed Buy on one of its
  products (before: only after the buyer wrote or had an order).
- Auction wins and accepted price offers keep their own alerts.

## Buyer

- After "Confirmi", a sheet says the order was sent, with
  "A7ki m3a el bayya3" (opens the chat) and "Ba3d".
- The first message is sent from the buyer, attached to the order:

  ```
  Salam, confirmit el commande FRP-10001.
  Esmi: Yassine
  Adresse: Nahj el Yasmine 12, Ariana Ville, Ariana
  Tel: +216 22 123 456
  Nheb nechri:
  - 9at3a code #001 (Sbadri Nike abyedh) b 120.000 DT
  Total: 128.000 DT m3a el livraison
  ```

  Up to 10 pieces are listed, the rest counted. The message id comes from
  the order id, so a retry never sends it twice.

## Privacy

- Under Buy Now (live room and the Boutique list), buyers read: "Ki tenzel
  3al Echri, el bayya3 ychouf esmek w noumrou tel mte3ek." (owner, 18 Dec).

- The phone shows to the seller at Buy Now (the owner's rule: the seller
  calls the next buyer when the first does not confirm). It sits only in
  the seller's own notification; buyers cannot read it.
- The address goes only in the confirmation message, after the buyer
  confirms the order.

## Backend

Migration `20261222090000_purchase_chat.sql`: `buy_request` kind,
`buyer_contact_phone()`, `notify_purchase()` and `send_message()` updated.
Tests: `supabase/tests/purchase_chat_test.sql`, `test/purchase_chat_test.dart`,
`test/widget/purchase_chat_flow_test.dart`. Screenshots 12 to 14.
