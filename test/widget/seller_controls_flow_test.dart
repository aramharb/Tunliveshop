import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/live/presentation/seller_live_screen.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';

import '../support/pump_app.dart';

/// P4-04: the seller opens their live on a second phone as controls only,
/// pins the next product and sees the live's orders.
void main() {
  testWidgets('second phone pins and sees orders', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    db.lives['l9'] = db.lives['l1']!.copyWith(
      id: 'l9',
      sellerId: 's1',
      title: 'Fripe s1',
      productIds: const ['s1-1', 's1-2'],
      startedAt: db.clock().subtract(const Duration(minutes: 3)),
    );
    db.pinned.remove('l9');
    await FakePurchaseRepository(
      db,
    ).buyNow(purchaseId: 'p1', liveId: 'l9', itemId: 's1-1', buyerId: 'b1');
    final orderId = (await FakeOrderRepository(
      db,
    ).watchBuyerOrders('b1').first).single.order.id;

    await pumpApp(tester, db, signInAsSeller: true);
    await tester.tap(find.text('Go Live'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('studioLive-l9')));
    await tester.tap(find.byKey(const Key('studioLive-l9')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('openCamera')), findsOneWidget);
    await tester.tap(find.byKey(const Key('openControls')));
    await tester.pumpAndSettle();

    // Controls only: no camera screen on this phone.
    expect(find.byKey(const Key('controlsBanner')), findsOneWidget);
    expect(find.byType(SellerLiveScreen), findsNothing);

    await tester.tap(find.byKey(const Key('nextProduct')));
    await tester.pumpAndSettle();
    expect(db.pinned['l9'], isNotNull);
    expect(find.byKey(const Key('pinnedChip')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('tab-orders')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tab-orders')));
    await tester.pumpAndSettle();
    expect(find.byKey(Key('liveOrder-$orderId')), findsOneWidget);
  });
}
