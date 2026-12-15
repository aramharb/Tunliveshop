import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/loyalty/domain/loyalty.dart';

/// Loyalty points and seller programs (P3-09). Real implementation: tables
/// `loyalty_points` and `loyalty_programs` (read), Edge Function `loyalty`
/// (setProgram) and the `seller_loyalty_stats()` RPC. The database writes
/// points and reward codes itself when orders complete.
abstract interface class LoyaltyRepository {
  /// The buyer's points history, newest first.
  Stream<List<LoyaltyEntry>> watchEntries(String userId);

  /// The seller's program, or null when they never set one.
  Stream<LoyaltyProgram?> watchProgram(String sellerId);

  /// Refused with `invalidLoyalty` out of range, `notOwner` without a shop.
  Future<Result<LoyaltyProgram>> setProgram({
    required String sellerId,
    required int ordersNeeded,
    required DiscountKind kind,
    required int value,
    required int days,
    required bool active,
  });

  /// The seller's returning-buyer numbers.
  Stream<SellerLoyaltyStats> watchStats(String sellerId);
}
