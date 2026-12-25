import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/loyalty/domain/loyalty.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';

import '../support/delivered_order.dart';
import '../support/pump_app.dart';

/// P3-09: the buyer sees points and badges after a completed order; the
/// seller sets a loyalty program in the studio.
void main() {
  testWidgets('buyer sees points, badges and the reward code', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    db.loyaltyPrograms['s2'] = const LoyaltyProgram(
      sellerId: 's2',
      ordersNeeded: 2,
      kind: DiscountKind.amount,
      value: 5000,
      days: 30,
    );
    db.lives['l7'] = db.lives['l1']!.copyWith(id: 'l7');
    for (final live in ['l1', 'l7']) {
      final id = await deliveredOrder(db, liveId: live, purchaseId: 'p-$live');
      await FakeOrderRepository(db).confirmReceipt(orderId: id, buyerId: 'b1');
    }
    await pumpApp(tester, db, signInAsSeller: false);
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('loyalty')));
    await tester.tap(find.byKey(const Key('loyalty')));
    await tester.pumpAndSettle();

    expect(find.text('110 points'), findsOneWidget);
    expect(find.text('Mazelek 390 points 3al badge Argent'), findsOneWidget);
    final reward = db.coupons.values.single;
    expect(find.byKey(Key('reward-${reward.code}')), findsOneWidget);
    expect(find.textContaining('-5.000 DT'), findsOneWidget);
  });

  testWidgets('seller sets a loyalty program', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    db.shops['s1'] = db.shops['s2']!.copyWith(sellerId: 's1');
    await pumpApp(tester, db, signInAsSeller: true);
    await scrollTo(tester, find.byKey(const Key('sellerLoyalty')));
    await tester.tap(find.byKey(const Key('sellerLoyalty')));
    await tester.pumpAndSettle();
    expect(find.text('0 men 0 clients raj3ou'), findsOneWidget);

    await tester.tap(find.byKey(const Key('loyaltyActive')));
    await tester.tap(find.byKey(const Key('loyaltyOrders-5')));
    await tester.enterText(find.byKey(const Key('loyaltyValue')), '95');
    await scrollTo(tester, find.byKey(const Key('loyaltySave')));
    await tester.tap(find.byKey(const Key('loyaltySave')));
    await tester.pump();
    expect(db.loyaltyPrograms, isEmpty);
    await scrollTo(tester, find.byKey(const Key('loyaltyValue')));
    await tester.enterText(find.byKey(const Key('loyaltyValue')), '15');
    await scrollTo(tester, find.byKey(const Key('loyaltySave')));
    await tester.tap(find.byKey(const Key('loyaltySave')));
    await tester.pumpAndSettle();
    final program = db.loyaltyPrograms['s1']!;
    expect(program.active, isTrue);
    expect(program.ordersNeeded, 5);
    expect(program.value, 15);
    expect(program.days, 30);
  });
}
