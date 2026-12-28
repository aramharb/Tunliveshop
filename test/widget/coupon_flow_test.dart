import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/coupons/domain/coupon.dart';
import 'package:souk_live/features/orders/domain/order.dart';

import '../support/pump_app.dart';

/// P3-07: the seller makes a discount code in the studio; a buyer types it
/// at checkout and pays the lower cash total.
void main() {
  testWidgets('seller makes a discount code', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    db.shops['s1'] = db.shops['s2']!.copyWith(sellerId: 's1');
    await pumpApp(tester, db, signInAsSeller: true);
    await scrollTo(tester, find.byKey(const Key('coupons')));
    await tester.tap(find.byKey(const Key('coupons')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('couponsEmpty')), findsOneWidget);

    await tester.tap(find.byKey(const Key('newCoupon')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('couponCode')), 'x');
    await tester.enterText(find.byKey(const Key('couponValue')), '10');
    await tester.tap(find.byKey(const Key('couponCreate')));
    await tester.pumpAndSettle();
    expect(db.coupons, isEmpty);
    await tester.enterText(find.byKey(const Key('couponCode')), 'soldes10');
    await tester.tap(find.byKey(const Key('couponCreate')));
    await tester.pumpAndSettle();

    final coupon = db.coupons.values.single;
    expect(coupon.code, 'SOLDES10');
    expect(coupon.kind, DiscountKind.percent);
    expect(coupon.value, 10);
    expect(find.byKey(const Key('coupon-SOLDES10')), findsOneWidget);

    await tester.tap(find.byKey(const Key('coupon-SOLDES10')));
    await tester.pumpAndSettle();
    expect(db.coupons.values.single.active, isFalse);
  });

  testWidgets('buyer pays less with a code', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    final now = db.clock();
    db.coupons['c1'] = Coupon(
      id: 'c1',
      sellerId: 's2',
      code: 'SAMI10',
      kind: DiscountKind.percent,
      value: 10,
      createdAt: now,
      expiresAt: now.add(const Duration(days: 7)),
    );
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
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('checkoutCoupon')), 'nope');
    await tester.tap(find.byKey(const Key('checkoutCouponApply')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('checkoutDiscount')), findsNothing);
    await tester.enterText(find.byKey(const Key('checkoutCoupon')), 'sami10');
    await tester.tap(find.byKey(const Key('checkoutCouponApply')));
    await tester.pumpAndSettle();
    // 120 DT, minus 10 %, plus the 8 DT delivery fee.
    expect(
      tester.widget<Text>(find.byKey(const Key('checkoutDiscount'))).data,
      '-12.000 DT',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('checkoutTotal'))).data,
      '116.000 DT',
    );

    await scrollTo(tester, find.byKey(const Key('confirmOrder')));
    await tester.tap(find.byKey(const Key('confirmOrder')));
    await tester.pumpAndSettle();
    final order = db.orders.values.single;
    expect(order.status, OrderStatus.awaitingSeller);
    expect(order.couponCode, 'SAMI10');
  });
}
