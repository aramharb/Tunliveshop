import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/core/discount.dart';
import 'package:souk_live/core/result.dart';

export 'package:souk_live/core/discount.dart';

part 'coupon.freezed.dart';

/// Validity choices offered to the seller, in days (1 to 90 on the server).
const List<int> couponDayPicks = [1, 3, 7, 14, 30];

/// A seller's discount code (scope 2.10). Buyers type [code] at checkout;
/// the server checks every condition. Codes are not edited: the seller
/// switches one off and makes a new one.
@freezed
abstract class Coupon with _$Coupon {
  const factory Coupon({
    required String id,
    required String sellerId,
    required String code,
    required DiscountKind kind,
    required int value,
    required DateTime expiresAt,
    required DateTime createdAt,
    @Default(0) int minSubtotalMillimes,

    /// Orders that may use it in all; null for no limit.
    int? maxUses,
    @Default(true) bool oncePerBuyer,
    @Default(false) bool followersOnly,

    /// Only for buyers with a completed order in the shop (P3-09).
    @Default(false) bool returningOnly,

    /// A loyalty reward for this one buyer (P3-09); null for everyone.
    String? buyerId,

    /// The completed order that earned the reward.
    String? rewardOrderId,
    @Default(true) bool active,

    /// Orders sent with it and not cancelled or expired.
    @Default(0) int uses,
  }) = _Coupon;

  const Coupon._();

  bool isValidAt(DateTime now) => active && now.isBefore(expiresAt);
}

/// The code as stored: trimmed, upper case.
String normalizeCouponCode(String input) => input.trim().toUpperCase();

final RegExp _codePattern = RegExp(r'^[A-Z0-9]{3,20}$');

/// Checks the seller's settings, as `create_coupon` does.
Result<void> checkCouponSetup({
  required String code,
  required DiscountKind kind,
  required int value,
  required int minSubtotalMillimes,
  required int? maxUses,
  required int days,
}) {
  if (!_codePattern.hasMatch(normalizeCouponCode(code)) ||
      value <= 0 ||
      (kind == DiscountKind.percent && value > maxDiscountPercent) ||
      minSubtotalMillimes < 0 ||
      (maxUses != null && maxUses < 1) ||
      days < 1 ||
      days > 90) {
    return const Err(RuleFailure(RuleCode.invalidCoupon));
  }
  return const Ok(null);
}

/// What a coupon takes off a subtotal; never more than the subtotal. Same
/// rule as `coupon_discount` in SQL.
int couponDiscount(DiscountKind? kind, int? value, int subtotalMillimes) {
  if (kind == null || value == null || subtotalMillimes <= 0) return 0;
  final off = switch (kind) {
    DiscountKind.percent => (subtotalMillimes * value / 100).round(),
    DiscountKind.amount => value,
  };
  return off > subtotalMillimes ? subtotalMillimes : off;
}
