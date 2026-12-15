import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/coupons/data/fake_coupon_repository.dart';
import 'package:souk_live/features/coupons/domain/coupon.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';

import 'profile_test.dart' show failsWith;

/// P3-07: seller discount codes, checked and applied at checkout.
void main() {
  late FakeBackend db;
  late FakeCouponRepository coupons;
  late FakeOrderRepository orders;
  final now = DateTime(2026, 12, 17, 20);

  setUp(() {
    db = FakeBackend(latency: Duration.zero, clock: () => now);
    coupons = FakeCouponRepository(db);
    orders = FakeOrderRepository(db);
    // A second live of Sabbat Sami (s2), for a second order.
    db.lives['l9'] = db.lives['l1']!.copyWith(id: 'l9');
  });
  tearDown(() => db.dispose());

  Future<Result<Coupon>> create(
    String id,
    String code, {
    String seller = 's2',
    DiscountKind kind = DiscountKind.percent,
    int value = 10,
    int min = 0,
    int? maxUses,
    bool once = true,
    bool followers = false,
    int days = 7,
  }) => coupons.create(
    id: id,
    sellerId: seller,
    code: code,
    kind: kind,
    value: value,
    minSubtotalMillimes: min,
    maxUses: maxUses,
    oncePerBuyer: once,
    followersOnly: followers,
    days: days,
  );

  /// [buyer] buys s2-2 (55 DT) in [live]; returns the order id.
  Future<String> orderOf(String buyer, {String live = 'l1'}) async {
    await FakePurchaseRepository(db).buyNow(
      purchaseId: 'p-$buyer-$live',
      liveId: live,
      itemId: 's2-2',
      buyerId: buyer,
    );
    return (await orders.watchBuyerOrders(buyer).first)
        .singleWhere((o) => o.order.liveId == live)
        .order
        .id;
  }

  test('discount rule, same as SQL', () {
    expect(couponDiscount(DiscountKind.percent, 10, 55000), 5500);
    expect(couponDiscount(DiscountKind.amount, 60000, 55000), 55000);
    expect(couponDiscount(null, null, 55000), 0);
    expect(normalizeCouponCode(' soldes10 '), 'SOLDES10');
  });

  test('creating codes', () async {
    expect(await create('c0', 'no'), failsWith(RuleCode.invalidCoupon));
    expect(
      await create('c0', 'BIG', value: 95),
      failsWith(RuleCode.invalidCoupon),
    );
    expect(
      await create('c0', 'LONG', days: 91),
      failsWith(RuleCode.invalidCoupon),
    );
    expect(
      await create('c0', 'NOSHOP', seller: 'b1'),
      failsWith(RuleCode.notOwner),
    );
    final made = await create('c1', ' soldes10 ');
    expect((made as Ok<Coupon>).value.code, 'SOLDES10');
    expect(made.value.expiresAt, now.add(const Duration(days: 7)));
    expect(
      await create('c2', 'SOLDES10', kind: DiscountKind.amount, value: 5000),
      failsWith(RuleCode.couponCodeTaken),
    );
    expect(await create('c1', 'SOLDES10'), isA<Ok<Coupon>>());
    expect(db.coupons.length, 1);
  });

  test('checkout applies the code; once per buyer', () async {
    await create('c1', 'SOLDES10');
    final o1 = await orderOf('b1');
    expect(
      await coupons.preview(buyerId: 'b1', orderId: o1, code: 'nope'),
      failsWith(RuleCode.couponNotValid),
    );
    expect(
      await coupons.preview(buyerId: 'b2', orderId: o1, code: 'SOLDES10'),
      failsWith(RuleCode.notFound),
    );
    expect(
      await coupons.preview(buyerId: 'b1', orderId: o1, code: 'soldes10'),
      isA<Ok<int>>().having((r) => r.value, 'discount', 5500),
    );
    final sent = await orders.checkout(
      orderId: o1,
      buyerId: 'b1',
      addressId: 'a-b1-1',
      couponCode: 'soldes10',
    );
    final summary = (sent as Ok<OrderSummary>).value;
    expect(summary.order.couponCode, 'SOLDES10');
    expect(summary.discountMillimes, 5500);
    expect(
      summary.totalMillimes,
      55000 - 5500 + summary.order.deliveryFeeMillimes!,
    );
    expect((await coupons.watchMine('s2').first).single.uses, 1);

    final o2 = await orderOf('b1', live: 'l9');
    expect(
      await orders.checkout(
        orderId: o2,
        buyerId: 'b1',
        addressId: 'a-b1-1',
        couponCode: 'SOLDES10',
      ),
      failsWith(RuleCode.couponUsedUp),
    );
    // Without a code, it goes through at full price.
    final plain = await orders.checkout(
      orderId: o2,
      buyerId: 'b1',
      addressId: 'a-b1-1',
    );
    expect((plain as Ok<OrderSummary>).value.discountMillimes, 0);
  });

  test('minimum, followers only, uses in all, switched off, expired', () async {
    await create('c1', 'BIG', min: 60000);
    await create(
      'c2',
      'FANS',
      kind: DiscountKind.amount,
      value: 5000,
      followers: true,
      once: false,
    );
    await create('c3', 'FIRST', maxUses: 1, once: false);
    final o1 = await orderOf('b1');
    Future<Result<int>> preview(String code) =>
        coupons.preview(buyerId: 'b1', orderId: o1, code: code);

    expect(await preview('BIG'), failsWith(RuleCode.couponMinimum));
    expect(await preview('FANS'), failsWith(RuleCode.couponFollowersOnly));
    db.follows['b1'] = {'s2'};
    expect(await preview('FANS'), isA<Ok<int>>());

    final o2 = await orderOf('b1', live: 'l9');
    await orders.checkout(
      orderId: o2,
      buyerId: 'b1',
      addressId: 'a-b1-1',
      couponCode: 'FIRST',
    );
    expect(await preview('FIRST'), failsWith(RuleCode.couponUsedUp));

    await coupons.setActive(id: 'c2', sellerId: 's2', active: false);
    expect(await preview('FANS'), failsWith(RuleCode.couponNotValid));
    expect(
      await coupons.setActive(id: 'c2', sellerId: 's3', active: true),
      failsWith(RuleCode.notFound),
    );
    db.coupons['c2'] = db.coupons['c2']!.copyWith(
      active: true,
      expiresAt: now.subtract(const Duration(seconds: 1)),
    );
    expect(await preview('FANS'), failsWith(RuleCode.couponNotValid));
  });
}
