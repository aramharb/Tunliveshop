import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/coupons/domain/coupon.dart';

/// Seller discount codes (P3-07). Real implementation: `coupons` table (the
/// seller's own, read) and Edge Function `coupon` (create, setActive,
/// preview). Checkout applies the code (`order-checkout`).
abstract interface class CouponRepository {
  /// The seller's codes, newest first, with their use counts. Personal
  /// loyalty rewards are left out.
  Stream<List<Coupon>> watchMine(String sellerId);

  /// The buyer's personal loyalty reward codes, newest first (P3-09).
  Stream<List<Coupon>> watchMyRewards(String buyerId);

  /// Refused with `invalidCoupon`, `couponCodeTaken`, `limitReached`, or
  /// `notOwner` without a shop. Retrying with the same [id] adds nothing.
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
  });

  Future<Result<void>> setActive({
    required String id,
    required String sellerId,
    required bool active,
  });

  /// The discount [code] gives on the buyer's order now, or why it does not
  /// apply (`couponNotValid`, `couponMinimum`, `couponUsedUp`,
  /// `couponFollowersOnly`, `couponReturningOnly`).
  Future<Result<int>> preview({
    required String buyerId,
    required String orderId,
    required String code,
  });

  /// The same for one product bought outside a live, at its current price
  /// (ADR 0021).
  Future<Result<int>> previewDirect({
    required String buyerId,
    required String itemId,
    required String code,
  });
}
