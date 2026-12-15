import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';

import '../support/pump_app.dart';

/// P2-05: the buyer is told an order changed, follows it step by step and
/// sees the shipment details.
void main() {
  testWidgets('badge, dot and the delivery path', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    final repo = FakeOrderRepository(db);
    await FakePurchaseRepository(db)
        .buyNow(purchaseId: 'p1', liveId: 'l1', itemId: 's2-2', buyerId: 'b1');
    final id = (await repo.watchBuyerOrders('b1').first)
        .singleWhere((o) => o.order.liveId == 'l1')
        .order
        .id;
    await repo.checkout(orderId: id, buyerId: 'b1', addressId: 'a-b1-1');
    await repo.confirmOrder(orderId: id, sellerId: 's2');
    for (final to in [
      OrderStatus.preparing,
      OrderStatus.ready,
      OrderStatus.shipped,
    ]) {
      await repo.advanceOrder(orderId: id, sellerId: 's2', to: to);
    }
    await repo.setShipment(
      orderId: id,
      sellerId: 's2',
      carrier: 'Aramex',
      trackingNumber: 'TN5',
      packages: 1,
    );
    final unseen = (await repo.watchBuyerOrders('b1').first)
        .where((o) => o.hasUpdate)
        .length;
    expect(unseen, greaterThan(0));

    await pumpApp(tester, db, signInAsSeller: false);
    expect(
      find.descendant(
        of: find.byKey(const Key('navOrders')),
        matching: find.text('$unseen'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Commandes'));
    await tester.pumpAndSettle();
    expect(find.byKey(Key('orderUpdate-$id')), findsOneWidget);
    expect(find.textContaining('Aramex · TN5'), findsOneWidget);

    await tester.tap(find.byKey(Key('myOrder-$id')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('orderTracker')), findsOneWidget);
    expect(
      tester.getSemantics(find.byKey(const Key('track-shipped'))).label,
      endsWith('current'),
    );
    expect(
      tester.getSemantics(find.byKey(const Key('track-preparing'))).label,
      endsWith('done'),
    );
    await scrollTo(tester, find.byKey(const Key('orderShipment')));
    expect(find.textContaining('Aramex · TN5'), findsOneWidget);
    expect(find.byKey(const Key('orderShipment')), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byKey(Key('orderUpdate-$id')), findsNothing);
    if (unseen == 1) expect(find.byKey(const Key('ordersBadge')), findsNothing);
  });
}
