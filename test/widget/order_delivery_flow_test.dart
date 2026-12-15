import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';

import '../support/pump_app.dart';

/// P2-01: the seller moves a confirmed order to delivered with the cash
/// held by the courier, then settles; the buyer confirms receipt.
void main() {
  // The signed-in seller in tests is s1; give them a live with a sale.
  Future<String> confirmedOrder(FakeBackend db) async {
    db.lives['l9'] = db.lives['l1']!.copyWith(id: 'l9', sellerId: 's1');
    await FakePurchaseRepository(db)
        .buyNow(purchaseId: 'p1', liveId: 'l9', itemId: 's1-1', buyerId: 'b1');
    final repo = FakeOrderRepository(db);
    final id = (await repo.watchBuyerOrders('b1').first).single.order.id;
    await repo.checkout(orderId: id, buyerId: 'b1', addressId: 'a-b1-1');
    await repo.confirmOrder(orderId: id, sellerId: 's1');
    return id;
  }

  Future<void> tapStep(WidgetTester tester, OrderStatus to) async {
    await scrollTo(tester, find.byKey(Key('step-${to.name}')));
    await tester.tap(find.byKey(Key('step-${to.name}')));
    await tester.pumpAndSettle();
  }

  testWidgets('seller ships, records the courier cash and settles', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    final id = await confirmedOrder(db);
    await pumpApp(tester, db, signInAsSeller: true);
    await tester.tap(find.text('Commandes'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(Key('order-$id')));
    await tester.tap(find.byKey(Key('order-$id')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Cash yetkhallas'), findsOneWidget);

    await tapStep(tester, OrderStatus.preparing);
    await tapStep(tester, OrderStatus.ready);
    await tapStep(tester, OrderStatus.shipped);
    expect(find.byKey(const Key('sellerCancel')), findsNothing);
    await tapStep(tester, OrderStatus.delivered);
    final total = (await FakeOrderRepository(
      db,
    ).watchOrder(orderId: id, userId: 's1').first)!.totalMillimes;
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('cashAmount')))
          .controller!
          .text,
      millimesToInput(total),
    );
    await tester.tap(find.byKey(const Key('deliverSubmit')));
    await tester.pumpAndSettle();
    final delivered = db.orders[id]!;
    expect(delivered.status, OrderStatus.delivered);
    expect(delivered.cashCollectedMillimes, total);
    expect(delivered.cashCollectedBy, CashCollector.courier);
    await scrollTo(tester, find.byKey(const Key('orderCash')), step: -300);
    expect(find.textContaining('Testanna el flous'), findsOneWidget);

    await tester.tap(find.byKey(const Key('settleOrder')));
    await tester.pumpAndSettle();
    expect(db.orders[id]!.settlementStatus, SettlementStatus.settled);
    expect(find.byKey(const Key('settleOrder')), findsNothing);
    expect(find.byKey(const Key('orderEvent-0')), findsOneWidget);
  });

  testWidgets('a refused delivery needs a reason', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    final id = await confirmedOrder(db);
    final repo = FakeOrderRepository(db);
    for (final s in [
      OrderStatus.preparing,
      OrderStatus.ready,
      OrderStatus.shipped,
    ]) {
      await repo.advanceOrder(orderId: id, sellerId: 's1', to: s);
    }
    await pumpApp(tester, db, signInAsSeller: true);
    await tester.tap(find.text('Commandes'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(Key('order-$id')));
    await tester.tap(find.byKey(Key('order-$id')));
    await tester.pumpAndSettle();
    await tapStep(tester, OrderStatus.refused);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('stepSubmit')))
          .onPressed,
      isNull,
    );
    await tester.enterText(find.byKey(const Key('stepNote')), 'Rfadh el colis');
    await tester.pump();
    await tester.tap(find.byKey(const Key('stepSubmit')));
    await tester.pumpAndSettle();
    expect(db.orders[id]!.status, OrderStatus.refused);
    expect(db.orders[id]!.statusNote, 'Rfadh el colis');
    expect(find.textContaining('Rfadh el colis'), findsWidgets);
  });

  testWidgets('buyer confirms the package arrived', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    final id = await confirmedOrder(db);
    final repo = FakeOrderRepository(db);
    for (final s in [
      OrderStatus.preparing,
      OrderStatus.ready,
      OrderStatus.shipped,
    ]) {
      await repo.advanceOrder(orderId: id, sellerId: 's1', to: s);
    }
    await repo.advanceOrder(
      orderId: id,
      sellerId: 's1',
      to: OrderStatus.delivered,
      cashMillimes: 63000,
      collectedBy: CashCollector.courier,
    );
    await pumpApp(tester, db, signInAsSeller: false);
    await tester.tap(find.text('Commandes'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('myOrder-$id')));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('confirmReceipt')));
    await tester.tap(find.byKey(const Key('confirmReceipt')));
    await tester.pumpAndSettle();
    expect(db.orders[id]!.status, OrderStatus.completed);
    expect(find.byKey(const Key('confirmReceipt')), findsNothing);
  });
}
