import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/coupons/data/fake_coupon_repository.dart';
import 'package:souk_live/features/coupons/domain/coupon.dart';
import 'package:souk_live/features/loyalty/data/loyalty_repository.dart';
import 'package:souk_live/features/loyalty/domain/loyalty.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/features/orders/domain/order.dart';

/// Mock-mode loyalty with the rules of the `loyalty_on_order` trigger and
/// `set_loyalty_program`.
class FakeLoyaltyRepository implements LoyaltyRepository {
  FakeLoyaltyRepository(this._db);

  final FakeBackend _db;

  @override
  Stream<List<LoyaltyEntry>> watchEntries(String userId) => _db.watch(
    () =>
        _db.loyaltyPoints.where((e) => e.userId == userId).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
  );

  @override
  Stream<LoyaltyProgram?> watchProgram(String sellerId) =>
      _db.watch(() => _db.loyaltyPrograms[sellerId]);

  @override
  Future<Result<LoyaltyProgram>> setProgram({
    required String sellerId,
    required int ordersNeeded,
    required DiscountKind kind,
    required int value,
    required int days,
    required bool active,
  }) async {
    await _db.delay();
    if (!_db.shops.containsKey(sellerId)) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    if (checkLoyaltyProgram(
          ordersNeeded: ordersNeeded,
          kind: kind,
          value: value,
          days: days,
        )
        case Err(:final failure)) {
      return Err(failure);
    }
    final program = LoyaltyProgram(
      sellerId: sellerId,
      ordersNeeded: ordersNeeded,
      kind: kind,
      value: value,
      days: days,
      active: active,
    );
    _db
      ..loyaltyPrograms[sellerId] = program
      ..notify();
    return Ok(program);
  }

  @override
  Stream<SellerLoyaltyStats> watchStats(String sellerId) =>
      _db.watch(() => fakeLoyaltyStats(_db, sellerId));
}

/// As `seller_loyalty_stats()`: delivered and completed orders by buyer.
SellerLoyaltyStats fakeLoyaltyStats(FakeBackend db, String sellerId) {
  final perBuyer = <String, int>{};
  for (final o in db.orders.values) {
    if (o.sellerId == sellerId &&
        (o.status == OrderStatus.delivered ||
            o.status == OrderStatus.completed)) {
      perBuyer[o.buyerId] = (perBuyer[o.buyerId] ?? 0) + 1;
    }
  }
  final counts = perBuyer.values;
  return (
    buyers: counts.length,
    returningBuyers: counts.where((n) => n >= 2).length,
    orders: counts.fold(0, (s, n) => s + n),
    returningOrders: counts.where((n) => n >= 2).fold(0, (s, n) => s + n - 1),
  );
}

/// What the `loyalty_on_order` trigger does when an order changes status:
/// points and a seller reward when it completes for the first time, points
/// back when it leaves completed.
void fakeLoyaltyOnOrder(FakeBackend db, Order? before, Order after) {
  final wasCompleted = before?.status == OrderStatus.completed;
  final isCompleted = after.status == OrderStatus.completed;
  final entries = db.loyaltyPoints.where((e) => e.orderId == after.id);
  if (isCompleted && !wasCompleted) {
    if (entries.isNotEmpty) return;
    final subtotal = fakeOrderSubtotal(db, after.id);
    final paid =
        subtotal -
        couponDiscount(after.couponKind, after.couponValue, subtotal);
    final points = loyaltyPointsFor(paid);
    if (points > 0) {
      db.loyaltyPoints.add(
        LoyaltyEntry(
          userId: after.buyerId,
          orderId: after.id,
          sellerId: after.sellerId,
          kind: LoyaltyEntryKind.earned,
          points: points,
          createdAt: db.clock(),
        ),
      );
    }
    _reward(db, after);
  } else if (wasCompleted && !isCompleted) {
    final earned = entries
        .where((e) => e.kind == LoyaltyEntryKind.earned)
        .firstOrNull;
    if (earned != null &&
        !entries.any((e) => e.kind == LoyaltyEntryKind.reversed)) {
      db.loyaltyPoints.add(
        earned.copyWith(
          kind: LoyaltyEntryKind.reversed,
          points: -earned.points,
          createdAt: db.clock(),
        ),
      );
    }
  }
}

void _reward(FakeBackend db, Order order) {
  final program = db.loyaltyPrograms[order.sellerId];
  if (program == null || !program.active) return;
  final count = db.orders.values
      .where(
        (o) =>
            o.buyerId == order.buyerId &&
            o.sellerId == order.sellerId &&
            o.status == OrderStatus.completed,
      )
      .length;
  if (count == 0 || count % program.ordersNeeded != 0) return;
  if (db.coupons.values.any((c) => c.rewardOrderId == order.id)) return;
  final now = db.clock();
  final n = db.coupons.length + 1;
  final code = 'MERCI${(0xA00000 + n * 7919).toRadixString(16).toUpperCase()}';
  final coupon = Coupon(
    id: 'reward-${order.id}',
    sellerId: order.sellerId,
    code: code,
    kind: program.kind,
    value: program.value,
    maxUses: 1,
    buyerId: order.buyerId,
    rewardOrderId: order.id,
    createdAt: now,
    expiresAt: now.add(Duration(days: program.days)),
  );
  db.coupons[coupon.id] = coupon;
  db.notifyUser(order.buyerId, NotificationKind.loyaltyReward, {
    'coupon_id': coupon.id,
    'code': code,
    'seller_id': order.sellerId,
    'shop': db.shops[order.sellerId]?.name,
    'kind': program.kind.name,
    'value': program.value,
  });
}
