import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/share/share_service.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';

import '../support/pump_app.dart';
import '../support/recording_share.dart';

/// P2-03: the seller sets the shipment, shares the labels, then records the
/// cash the delivery company handed over.
void main() {
  testWidgets('shipment, labels and cash settlement', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    db.lives['l9'] = db.lives['l1']!.copyWith(id: 'l9', sellerId: 's1');
    await FakePurchaseRepository(db)
        .buyNow(purchaseId: 'p1', liveId: 'l9', itemId: 's1-1', buyerId: 'b1');
    final repo = FakeOrderRepository(db);
    final id = (await repo.watchBuyerOrders('b1').first).single.order.id;
    await repo.checkout(orderId: id, buyerId: 'b1', addressId: 'a-b1-1');
    await repo.confirmOrder(orderId: id, sellerId: 's1');

    final share = RecordingShare();
    await pumpApp(
      tester,
      db,
      signInAsSeller: true,
      overrides: [shareServiceProvider.overrideWithValue(share)],
    );
    await tester.tap(find.text('Commandes'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(Key('order-$id')));
    await tester.tap(find.byKey(Key('order-$id')));
    await tester.pumpAndSettle();

    await scrollTo(tester, find.byKey(const Key('orderShipment')));
    await tester.tap(find.byKey(const Key('orderShipment')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('shipmentCarrier')), 'Aramex');
    await tester.enterText(find.byKey(const Key('shipmentTracking')), 'TN77');
    await tester.tap(find.byKey(const Key('shipmentPackages')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('shipmentSave')));
    await tester.pumpAndSettle();
    final shipped = db.orders[id]!;
    expect(
      (shipped.carrier, shipped.trackingNumber, shipped.packageCount),
      ('Aramex', 'TN77', 2),
    );
    expect(find.textContaining('Aramex · TN77 · 2 colis'), findsOneWidget);

    await scrollTo(tester, find.byKey(const Key('printLabel')));
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('printLabel')));
      await Future<void>.delayed(const Duration(seconds: 1));
    });
    await tester.pumpAndSettle();
    final label = share.byteFiles.values.single;
    expect(String.fromCharCodes(label.take(4)), '%PDF');

    for (final to in [
      OrderStatus.preparing,
      OrderStatus.ready,
      OrderStatus.shipped,
      OrderStatus.outForDelivery,
    ]) {
      await repo.advanceOrder(orderId: id, sellerId: 's1', to: to);
    }
    await repo.advanceOrder(
      orderId: id,
      sellerId: 's1',
      to: OrderStatus.delivered,
      cashMillimes: 120000,
      collectedBy: CashCollector.courier,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('cashReconcile')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('cashAwaiting')),
        matching: find.textContaining('120'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(Key('awaiting-$id')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('recordSettlement')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('settlementReference')),
      'VIR-9',
    );
    await tester.tap(find.byKey(const Key('settlementSubmit')));
    await tester.pumpAndSettle();

    expect(db.orders[id]!.settlementStatus, SettlementStatus.settled);
    expect(find.byKey(const Key('cashAwaitingEmpty')), findsOneWidget);
    final settlement = db.settlements.values.single;
    expect(settlement.reference, 'VIR-9');
    await scrollTo(tester, find.byKey(Key('settlement-${settlement.id}')));
    expect(find.textContaining('VIR-9'), findsOneWidget);
  });
}
