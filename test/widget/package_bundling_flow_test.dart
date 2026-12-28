import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';

import '../support/pump_app.dart';

/// P4-05: a buyer who already has an order of the seller waiting to leave
/// checks out a second live's order to the same address: it joins the
/// package and pays no delivery fee.
void main() {
  testWidgets('second live order joins the package', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    // An earlier live of the same seller, already checked out.
    db.lives['l0'] = db.lives['l1']!.copyWith(
      id: 'l0',
      status: LiveStatus.live,
      productIds: const ['s2-2'],
    );
    await FakePurchaseRepository(db)
        .buyNow(purchaseId: 'p0', liveId: 'l0', itemId: 's2-2', buyerId: 'b1');
    final repo = FakeOrderRepository(db);
    final first = (await repo.watchBuyerOrders('b1').first).single.order;
    await repo.checkout(orderId: first.id, buyerId: 'b1', addressId: 'a-b1-1');
    db.addLive(db.lives['l0']!.copyWith(status: LiveStatus.ended));

    await pumpApp(tester, db, signInAsSeller: false);
    await openLives(tester);
    await tester.tap(find.byKey(const Key('live-l1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('buyNow')));
    await tester.pumpAndSettle();
    await closeBuyChat(tester);
    await tester.tap(find.byKey(const Key('liveWallet')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('goCheckout')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('checkoutFee'))).data,
      '0.000 DT',
    );
    expect(find.byKey(const Key('checkoutPackage')), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('confirmOrder')));
    await tester.tap(find.byKey(const Key('confirmOrder')));
    await tester.pumpAndSettle();
    final second = db.orders.values.singleWhere((o) => o.liveId == 'l1');
    expect(second.packageLeadId, first.id);
    expect(second.deliveryFeeMillimes, 0);
  });
}
