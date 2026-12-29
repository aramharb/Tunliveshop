import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/shop/domain/shop.dart';

import '../support/pump_app.dart';

/// The seller gets each Buy Now with the buyer's name and phone and opens the
/// chat from it; the buyer's confirmation sends the first message and offers
/// to talk to the seller.
void main() {
  testWidgets('seller: Buy Now alert with phone, then open chat', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: true);
    db.shops['s1'] = const Shop(sellerId: 's1', name: 'Dev Fripe');
    final purchase = Purchase(
      id: 'p-chat',
      liveId: 'l1',
      itemId: 's1-1',
      buyerId: 'b1',
      sellerId: 's1',
      priceMillimes: 45000,
      position: 1,
      status: PurchaseStatus.reserved,
      createdAt: db.clock(),
    );
    db.purchases[purchase.id] = purchase;
    notifyFakeBuyRequest(db, purchase);
    db.notify();
    final id = db.notifications.last.id;

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('notifications')));
    await tester.pumpAndSettle();
    final name = db.users['b1']!.displayName;
    expect(
      find.text('$name theb techri #001 Robe a7mar b 45.000 DT'),
      findsOneWidget,
    );
    expect(find.textContaining('Tel: +216 22 123 456'), findsOneWidget);

    await tester.tap(find.byKey(Key('openChat-$id')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('buyChat')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('messageInput')),
      'Salem, el robe mte3ek',
    );
    await tester.tap(find.byKey(const Key('messageSend')));
    await tester.pumpAndSettle();
    final sent = db.directMessages.single;
    expect(sent.senderId, 's1');
    expect(sent.itemId, 's1-1');
  });

  testWidgets('buyer: confirming sends the first message, then talk', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);
    await openLiveRoom(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('buyNow')));
    await tester.pumpAndSettle();
    await closeBuyChat(tester);
    await tester.tap(find.byKey(const Key('liveWallet')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('goCheckout')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('confirmOrder')));
    await tester.tap(find.byKey(const Key('confirmOrder')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('orderSentSheet')), findsOneWidget);
    final order = db.orders.values.single;
    final first = db.directMessages.single;
    expect(first.senderId, 'b1');
    expect(first.orderId, order.id);
    expect(first.body, contains('Esmi: Yassine'));
    expect(first.body, contains('Tel: +216 22 123 456'));
    expect(first.body, contains('Nheb nechri:'));

    await tester.tap(find.byKey(const Key('talkToSeller')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('buyChat')), findsOneWidget);
    expect(find.textContaining('Adresse: Nahj el Yasmine 12'), findsOneWidget);
    await tester.tap(find.byKey(const Key('closeBuyChat')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('confirmOrder')), findsNothing);
    // Back in the Live tab the room joins the live again.
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets(
    'buyer is told under Buy Now that the seller sees name and phone',
    (tester) async {
      final db = FakeBackend(latency: Duration.zero);
      addTearDown(db.dispose);
      await pumpApp(tester, db, signInAsSeller: false);
      await openLiveRoom(tester);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('buyNow')), findsOneWidget);
      expect(
        find.text(
          'Ki tenzel 3la Echri, el bayya3 ychouf esmek w noumrou tel mte3ek.',
        ),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 5));
    },
  );
}
