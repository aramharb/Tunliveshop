import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/coupons/data/coupon_repository.dart';
import 'package:souk_live/features/coupons/domain/coupon.dart';
import 'package:souk_live/features/orders/domain/order.dart';

/// Mock-mode discount codes with the rules of `create_coupon` and
/// `check_coupon`.
class FakeCouponRepository implements CouponRepository {
  FakeCouponRepository(this._db);

  final FakeBackend _db;

  @override
  Stream<List<Coupon>> watchMine(String sellerId) => _db.watch(
    () =>
        [
          for (final c in _db.coupons.values)
            if (c.sellerId == sellerId && c.buyerId == null)
              c.copyWith(uses: fakeCouponUses(_db, c.id)),
        ]..sort((a, b) {
          final byDate = b.createdAt.compareTo(a.createdAt);
          return byDate != 0 ? byDate : a.code.compareTo(b.code);
        }),
  );

  @override
  Stream<List<Coupon>> watchMyRewards(String buyerId) => _db.watch(
    () => [
      for (final c in _db.coupons.values)
        if (c.buyerId == buyerId) c.copyWith(uses: fakeCouponUses(_db, c.id)),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
  );

  @override
  Future<Result<Coupon>> create({
    required String id,
    required String sellerId,
    required String code,
    required DiscountKind kind,
    required int value,
    required int minSubtotalMillimes,
    required int? maxUses,
    required bool oncePerBuyer,
    required bool followersOnly,
    required int days,
    bool returningOnly = false,
  }) async {
    await _db.delay();
    final existing = _db.coupons[id];
    if (existing != null) {
      return existing.sellerId == sellerId
          ? Ok(existing)
          : const Err(RuleFailure(RuleCode.notOwner));
    }
    if (!_db.shops.containsKey(sellerId)) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    if (checkCouponSetup(
          code: code,
          kind: kind,
          value: value,
          minSubtotalMillimes: minSubtotalMillimes,
          maxUses: maxUses,
          days: days,
        )
        case Err(:final failure)) {
      return Err(failure);
    }
    final normalized = normalizeCouponCode(code);
    final mine = _db.coupons.values.where((c) => c.sellerId == sellerId);
    if (mine.any((c) => c.code == normalized)) {
      return const Err(RuleFailure(RuleCode.couponCodeTaken));
    }
    final now = _db.clock();
    if (mine.where((c) => c.buyerId == null && c.isValidAt(now)).length >= 50) {
      return const Err(RuleFailure(RuleCode.limitReached));
    }
    final coupon = Coupon(
      id: id,
      sellerId: sellerId,
      code: normalized,
      kind: kind,
      value: value,
      minSubtotalMillimes: minSubtotalMillimes,
      maxUses: maxUses,
      oncePerBuyer: oncePerBuyer,
      followersOnly: followersOnly,
      returningOnly: returningOnly,
      createdAt: now,
      expiresAt: now.add(Duration(days: days)),
    );
    _db
      ..coupons[id] = coupon
      ..notify();
    return Ok(coupon);
  }

  @override
  Future<Result<void>> setActive({
    required String id,
    required String sellerId,
    required bool active,
  }) async {
    await _db.delay();
    final coupon = _db.coupons[id];
    if (coupon == null || coupon.sellerId != sellerId) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    _db
      ..coupons[id] = coupon.copyWith(active: active)
      ..notify();
    return const Ok(null);
  }

  @override
  Future<Result<int>> preview({
    required String buyerId,
    required String orderId,
    required String code,
  }) async {
    await _db.delay();
    return switch (checkFakeCoupon(
      _db,
      buyerId: buyerId,
      orderId: orderId,
      code: code,
    )) {
      Ok(value: final c) => Ok(
        couponDiscount(c.kind, c.value, fakeOrderSubtotal(_db, orderId)),
      ),
      Err(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<int>> previewDirect({
    required String buyerId,
    required String itemId,
    required String code,
  }) async {
    await _db.delay();
    final item = _db.items[itemId];
    if (item == null) return const Err(RuleFailure(RuleCode.notFound));
    return switch (checkFakeCouponFor(
      _db,
      buyerId: buyerId,
      sellerId: item.sellerId,
      subtotalMillimes: item.priceMillimes,
      code: code,
    )) {
      Ok(value: final c) => Ok(
        couponDiscount(c.kind, c.value, item.priceMillimes),
      ),
      Err(:final failure) => Err(failure),
    };
  }
}

/// The order's products, as `order_subtotal` in SQL.
int fakeOrderSubtotal(FakeBackend db, String orderId) => db.purchases.values
    .where((p) => p.orderId == orderId)
    .fold(0, (s, p) => s + p.priceMillimes);

/// Orders sent with the coupon and not cancelled or expired, as
/// `coupon_uses` in SQL.
int fakeCouponUses(
  FakeBackend db,
  String couponId, {
  String? buyerId,
  String? exceptOrderId,
}) => db.orders.values
    .where(
      (o) =>
          o.couponId == couponId &&
          (buyerId == null || o.buyerId == buyerId) &&
          o.id != exceptOrderId &&
          o.status != OrderStatus.open &&
          o.status != OrderStatus.expired &&
          o.status != OrderStatus.cancelled,
    )
    .length;

/// Whether [code] applies to the buyer's order now, as `check_coupon`.
Result<Coupon> checkFakeCoupon(
  FakeBackend db, {
  required String buyerId,
  required String orderId,
  required String code,
}) {
  final order = db.orders[orderId];
  if (order == null || order.buyerId != buyerId) {
    return const Err(RuleFailure(RuleCode.notFound));
  }
  return checkFakeCouponFor(
    db,
    buyerId: buyerId,
    sellerId: order.sellerId,
    subtotalMillimes: fakeOrderSubtotal(db, orderId),
    code: code,
    exceptOrderId: orderId,
  );
}

/// The same rules without an order, as `check_coupon_for`.
Result<Coupon> checkFakeCouponFor(
  FakeBackend db, {
  required String buyerId,
  required String sellerId,
  required int subtotalMillimes,
  required String code,
  String? exceptOrderId,
}) {
  final normalized = normalizeCouponCode(code);
  final coupon = db.coupons.values
      .where((c) => c.sellerId == sellerId && c.code == normalized)
      .firstOrNull;
  // Someone else's personal code answers like an unknown one.
  if (coupon == null ||
      !coupon.isValidAt(db.clock()) ||
      (coupon.buyerId != null && coupon.buyerId != buyerId)) {
    return const Err(RuleFailure(RuleCode.couponNotValid));
  }
  if (subtotalMillimes < coupon.minSubtotalMillimes) {
    return const Err(RuleFailure(RuleCode.couponMinimum));
  }
  if (coupon.followersOnly &&
      !(db.follows[buyerId]?.contains(sellerId) ?? false)) {
    return const Err(RuleFailure(RuleCode.couponFollowersOnly));
  }
  if (coupon.returningOnly &&
      !db.orders.values.any(
        (o) =>
            o.buyerId == buyerId &&
            o.sellerId == sellerId &&
            o.status == OrderStatus.completed,
      )) {
    return const Err(RuleFailure(RuleCode.couponReturningOnly));
  }
  final usedUp =
      (coupon.maxUses != null &&
          fakeCouponUses(db, coupon.id, exceptOrderId: exceptOrderId) >=
              coupon.maxUses!) ||
      (coupon.oncePerBuyer &&
          fakeCouponUses(
                db,
                coupon.id,
                buyerId: buyerId,
                exceptOrderId: exceptOrderId,
              ) >
              0);
  if (usedUp) return const Err(RuleFailure(RuleCode.couponUsedUp));
  return Ok(coupon);
}
