import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/coupons/data/fake_coupon_repository.dart';
import 'package:souk_live/features/loyalty/data/fake_loyalty_repository.dart';
import 'package:souk_live/features/loyalty/domain/loyalty.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';

import 'profile_test.dart' show failsWith;
import 'support/delivered_order.dart';

/// P3-09: points when an order completes, badges, the seller's reward code,
/// codes for returning buyers and returning-buyer numbers.
void main() {
  late FakeBackend db;
  late FakeLoyaltyRepository loyalty;
  late FakeOrderRepository orders;

  setUp(() {
    db = FakeBackend(latency: Duration.zero);
    loyalty = FakeLoyaltyRepository(db);
    orders = FakeOrderRepository(db);
    db.items['s2-2'] = db.items['s2-2']!.copyWith(stock: 10);
    for (final id in ['l7', 'l8', 'l9']) {
      db.lives[id] = db.lives['l1']!.copyWith(id: id);
    }
  });
  tearDown(() => db.dispose());

  /// b1 buys s2-2 (55 DT) in [live]; the order is delivered and confirmed.
  Future<String> completed(String live) async {
    final id = await deliveredOrder(db, liveId: live, purchaseId: 'p-$live');
    await orders.confirmReceipt(orderId: id, buyerId: 'b1');
    expect(db.orders[id]!.status, OrderStatus.completed);
    return id;
  }

  int points() => db.loyaltyPoints
      .where((e) => e.userId == 'b1')
      .fold(0, (s, e) => s + e.points);

  test('rules', () {
    expect(loyaltyPointsFor(55999), 55);
    expect(loyaltyPointsFor(-1), 0);
    expect(loyaltyBadges(points: 0, completedOrders: 0), isEmpty);
    expect(loyaltyBadges(points: 120, completedOrders: 2), [
      LoyaltyBadge.firstOrder,
      LoyaltyBadge.bronze,
    ]);
    expect(nextLoyaltyBadge(120), (badge: LoyaltyBadge.silver, missing: 380));
    expect(nextLoyaltyBadge(2000), isNull);
    expect(
      checkLoyaltyProgram(
        ordersNeeded: 1,
        kind: DiscountKind.percent,
        value: 10,
        days: 30,
      ),
      failsWith(RuleCode.invalidLoyalty),
    );
  });

  test('points on completion, not before; back on a return', () async {
    final id = await deliveredOrder(db);
    expect(points(), 0);
    await orders.confirmReceipt(orderId: id, buyerId: 'b1');
    expect(points(), 55);
    expect(
      (await loyalty.watchEntries('b1').first).single.kind,
      LoyaltyEntryKind.earned,
    );

    putFakeOrder(db, db.orders[id]!.copyWith(status: OrderStatus.returning));
    expect(points(), 0);
    putFakeOrder(db, db.orders[id]!.copyWith(status: OrderStatus.completed));
    expect(points(), 0);
  });

  test('the seller program gives a personal code every 2 orders', () async {
    expect(
      await loyalty.setProgram(
        sellerId: 's1',
        ordersNeeded: 2,
        kind: DiscountKind.percent,
        value: 10,
        days: 30,
        active: true,
      ),
      failsWith(RuleCode.notOwner),
    );
    await loyalty.setProgram(
      sellerId: 's2',
      ordersNeeded: 2,
      kind: DiscountKind.percent,
      value: 10,
      days: 30,
      active: true,
    );
    await completed('l1');
    expect(db.coupons, isEmpty);
    final second = await completed('l7');
    final reward = db.coupons.values.single;
    expect(reward.buyerId, 'b1');
    expect(reward.rewardOrderId, second);
    expect(reward.code, matches(RegExp(r'^MERCI[0-9A-F]{6}$')));
    expect(
      db.notifications.where(
        (n) =>
            n.userId == 'b1' &&
            n.kind == NotificationKind.loyaltyReward &&
            n.data['code'] == reward.code,
      ),
      hasLength(1),
    );
    final coupons = FakeCouponRepository(db);
    expect((await coupons.watchMyRewards('b1').first).single.code, reward.code);
    expect(await coupons.watchMine('s2').first, isEmpty);

    // b1 uses it on the next order; nobody else can.
    await FakePurchaseRepository(
      db,
    ).buyNow(purchaseId: 'p-next', liveId: 'l8', itemId: 's2-2', buyerId: 'b1');
    final next = (await orders.watchBuyerOrders('b1').first)
        .singleWhere((o) => o.order.liveId == 'l8')
        .order
        .id;
    expect(
      await coupons.preview(buyerId: 'b1', orderId: next, code: reward.code),
      isA<Ok<int>>().having((r) => r.value, 'discount', 5500),
    );
    await FakePurchaseRepository(
      db,
    ).buyNow(purchaseId: 'p-b2', liveId: 'l8', itemId: 's2-2', buyerId: 'b2');
    final other = (await orders.watchBuyerOrders('b2').first)
        .singleWhere((o) => o.order.liveId == 'l8')
        .order
        .id;
    expect(
      await coupons.preview(buyerId: 'b2', orderId: other, code: reward.code),
      failsWith(RuleCode.couponNotValid),
    );

    // A code for returning buyers: b1 yes, b2 no.
    await coupons.create(
      id: 'c-fidele',
      sellerId: 's2',
      code: 'FIDELE',
      kind: DiscountKind.amount,
      value: 3000,
      minSubtotalMillimes: 0,
      maxUses: null,
      oncePerBuyer: true,
      followersOnly: false,
      days: 7,
      returningOnly: true,
    );
    expect(
      await coupons.preview(buyerId: 'b1', orderId: next, code: 'FIDELE'),
      isA<Ok<int>>(),
    );
    expect(
      await coupons.preview(buyerId: 'b2', orderId: other, code: 'FIDELE'),
      failsWith(RuleCode.couponReturningOnly),
    );

    // Switched off: no more rewards.
    await loyalty.setProgram(
      sellerId: 's2',
      ordersNeeded: 2,
      kind: DiscountKind.percent,
      value: 10,
      days: 30,
      active: false,
    );
    await completed('l9');
    expect(db.coupons.values.where((c) => c.buyerId != null), hasLength(1));
    expect(await loyalty.watchStats('s2').first, (
      buyers: 1,
      returningBuyers: 1,
      orders: 3,
      returningOrders: 2,
    ));
  });
}
