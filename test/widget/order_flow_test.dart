import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('buyer sees the running order total and its lines', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);
    await openLives(tester);
    await tester.tap(find.byKey(const Key('live-l1')));
    await tester.pumpAndSettle();
    expect(find.byTooltip('1 produit · 120.000 DT'), findsNothing);

    await tester.tap(find.byKey(const Key('buyNow')));
    await tester.pumpAndSettle();
    await closeBuyChat(tester);
    expect(find.byTooltip('1 produit · 120.000 DT'), findsOneWidget);

    await tester.tap(find.byKey(const Key('liveWallet')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('orderSheet')), findsOneWidget);
    expect(find.text('Commande FRP-10001'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('orderSubtotal'))).data,
      '120.000 DT',
    );

    // COD checkout: the default address, the shop's fee, the cash total.
    await tester.tap(find.byKey(const Key('goCheckout')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('checkoutFee'))).data,
      '8.000 DT',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('checkoutTotal'))).data,
      '128.000 DT',
    );
    // Let the Buy Now snackbar go before tapping near the bottom.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('confirmOrder')));
    await tester.tap(find.byKey(const Key('confirmOrder')));
    await tester.pumpAndSettle();
    expect(db.orders.values.single.status, OrderStatus.awaitingSeller);
    await tester.tap(find.byKey(const Key('orderSentDone')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('confirmOrder')), findsNothing);

    // Back in the live, the order shows its status and the cash total.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('liveWallet')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Testanna ta2kid el boutique'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('orderTotal'))).data,
      '128.000 DT',
    );
    expect(find.byKey(const Key('goCheckout')), findsNothing);
  });

  testWidgets('seller sees orders by live and by buyer', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    db.lives['l9'] = db.lives['l1']!.copyWith(
      id: 'l9',
      sellerId: 's1',
      title: 'Live Lina',
      status: LiveStatus.ended,
    );
    final at = DateTime(2026, 12, 15, 20);
    var n = 0;
    void sold(String item, String buyer, int price) =>
        db.purchases['p${++n}'] = Purchase(
          id: 'p$n',
          liveId: 'l9',
          itemId: item,
          buyerId: buyer,
          sellerId: 's1',
          priceMillimes: price,
          position: 1,
          status: PurchaseStatus.reserved,
          createdAt: at.add(Duration(minutes: n)),
        );
    sold('s1-1', 'b2', 30000);
    sold('s1-2', 'b2', 12000);
    sold('s1-3', 'b1', 8000);

    await pumpApp(tester, db, signInAsSeller: true);
    await tester.tap(find.text('Hub'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('openOrders')));
    await tester.tap(find.byKey(const Key('openOrders')));
    await tester.pumpAndSettle();
    expect(find.text('Live Lina'), findsOneWidget);
    expect(find.text('2 commandes · 50.000 DT'), findsOneWidget);

    await tester.tap(find.byKey(const Key('ordersByBuyer')));
    await tester.pumpAndSettle();
    expect(find.text('Mariem'), findsWidgets);
    expect(find.text('1 commande · 42.000 DT'), findsOneWidget);
    expect(find.text('1 commande · 8.000 DT'), findsOneWidget);
  });

  testWidgets('seller confirms a sent order and cancels another with a '
      'reason; the buyer sees both in their orders', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    db.lives['l9'] = db.lives['l1']!.copyWith(
      id: 'l9',
      sellerId: 's1',
      title: 'Live Lina',
      status: LiveStatus.ended,
    );
    final at = DateTime.now();
    var n = 0;
    void sold(String item, String buyer, int price) =>
        db.purchases['p${++n}'] = Purchase(
          id: 'p$n',
          liveId: 'l9',
          itemId: item,
          buyerId: buyer,
          sellerId: 's1',
          priceMillimes: price,
          position: 1,
          status: PurchaseStatus.reserved,
          createdAt: at,
        );
    sold('s1-1', 'b1', 30000);
    sold('s1-2', 'b2', 12000);
    final repo = FakeOrderRepository(db);
    final mine = (await repo.watchBuyerOrders('b1').first).single.order.id;
    final theirs = (await repo.watchBuyerOrders('b2').first).single.order.id;
    await repo.checkout(orderId: mine, buyerId: 'b1', addressId: 'a-b1-1');

    await pumpApp(tester, db, signInAsSeller: true);
    await tester.tap(find.text('Hub'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('openOrders')));
    await tester.tap(find.byKey(const Key('openOrders')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key('order-$mine')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('orderDeliveryAddress')), findsOneWidget);
    expect(find.textContaining('+21622123456'), findsWidgets);
    await scrollTo(tester, find.byKey(const Key('sellerConfirm')));
    await tester.tap(find.byKey(const Key('sellerConfirm')));
    await tester.pumpAndSettle();
    expect(db.orders[mine]!.status, OrderStatus.confirmed);
    expect(find.byKey(const Key('sellerConfirm')), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key('order-$theirs')));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('sellerCancel')));
    await tester.tap(find.byKey(const Key('sellerCancel')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('cancelReason')), 'ok');
    await tester.pump();
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('cancelSubmit')))
          .onPressed,
      isNull,
    );
    await tester.enterText(
      find.byKey(const Key('cancelReason')),
      'Ma jawbech 3al telifoun',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('cancelSubmit')));
    await tester.pumpAndSettle();
    expect(db.orders[theirs]!.status, OrderStatus.cancelled);
    expect(db.items['s1-2']!.stock, greaterThan(0));
    expect(find.textContaining('Ma jawbech 3al telifoun'), findsWidgets);
  });

  testWidgets('buyer finds their orders in the Orders tab', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);
    await openLives(tester);
    await tester.tap(find.byKey(const Key('live-l1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('buyNow')));
    await tester.pumpAndSettle();
    await closeBuyChat(tester);
    await tester.tap(find.byKey(const Key('liveLeave')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Commandes'));
    await tester.pumpAndSettle();
    final id = db.orders.keys.single;
    expect(find.byKey(Key('myOrder-$id')), findsOneWidget);
    await tester.tap(find.byKey(Key('myOrder-$id')));
    await tester.pumpAndSettle();
    expect(find.text('Boutique: Sabbat Sami'), findsOneWidget);
    expect(find.byKey(const Key('goCheckout')), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('buyerBar')), findsOneWidget);
    await tester.tap(find.byKey(const Key('ordersPast')));
    await tester.pumpAndSettle();
    expect(find.text('Ma 3andek 7atta commande houni'), findsOneWidget);
  });
}
