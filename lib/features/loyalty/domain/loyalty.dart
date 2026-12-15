import 'dart:math' as math;

import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/core/discount.dart';
import 'package:souk_live/core/result.dart';

export 'package:souk_live/core/discount.dart';

part 'loyalty.freezed.dart';

enum LoyaltyEntryKind { earned, reversed }

/// One line of a buyer's points history (scope 3.13): points earned when an
/// order completed, or taken back when it was returned. Points are
/// promotional only: never paid out or moved to someone else.
@freezed
abstract class LoyaltyEntry with _$LoyaltyEntry {
  const factory LoyaltyEntry({
    required String userId,
    required String orderId,
    required String sellerId,
    required LoyaltyEntryKind kind,
    required int points,
    required DateTime createdAt,
  }) = _LoyaltyEntry;
}

/// A seller's loyalty program (scope 2.19): every [ordersNeeded] completed
/// orders, the buyer gets a personal code worth [value], valid [days].
@freezed
abstract class LoyaltyProgram with _$LoyaltyProgram {
  const factory LoyaltyProgram({
    required String sellerId,
    required int ordersNeeded,
    required DiscountKind kind,
    required int value,
    required int days,
    @Default(true) bool active,
  }) = _LoyaltyProgram;
}

/// The seller's returning-buyer numbers, over delivered and completed
/// orders.
typedef SellerLoyaltyStats = ({
  int buyers,
  int returningBuyers,
  int orders,
  int returningOrders,
});

/// Points for what the buyer paid for products: 1 per whole dinar, as
/// `loyalty_points_for` in SQL.
int loyaltyPointsFor(int paidMillimes) => math.max(paidMillimes, 0) ~/ 1000;

enum LoyaltyBadge {
  firstOrder(1),
  bronze(100),
  silver(500),
  gold(2000);

  const LoyaltyBadge(this.points);

  /// Points needed; the first order badge needs any completed order.
  final int points;
}

/// Badges unlocked with [points] in hand and [completedOrders] ever.
List<LoyaltyBadge> loyaltyBadges({
  required int points,
  required int completedOrders,
}) => [
  for (final b in LoyaltyBadge.values)
    if (b == LoyaltyBadge.firstOrder ? completedOrders > 0 : points >= b.points)
      b,
];

/// The next points badge and how many points are missing, or null at gold.
({LoyaltyBadge badge, int missing})? nextLoyaltyBadge(int points) {
  for (final b in LoyaltyBadge.values.skip(1)) {
    if (points < b.points) return (badge: b, missing: b.points - points);
  }
  return null;
}

const List<int> loyaltyOrderPicks = [2, 3, 5, 10];
const List<int> loyaltyDayPicks = [14, 30, 60, 90];

/// The program settings `set_loyalty_program` accepts.
Result<void> checkLoyaltyProgram({
  required int ordersNeeded,
  required DiscountKind kind,
  required int value,
  required int days,
}) =>
    ordersNeeded >= 2 &&
        ordersNeeded <= 20 &&
        value > 0 &&
        (kind != DiscountKind.percent || value <= maxDiscountPercent) &&
        days >= 7 &&
        days <= 90
    ? const Ok(null)
    : const Err(RuleFailure(RuleCode.invalidLoyalty));
