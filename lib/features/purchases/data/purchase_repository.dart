import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';

/// Buy Now in a live. Real implementation: the `buy_now` and
/// `pass_to_next` database functions, called through Edge Functions (P1-14).
abstract interface class PurchaseRepository {
  /// Idempotent on [purchaseId] and on (buyer, product, live): pressing twice
  /// never buys twice (FE-15). Refused with [RuleCode.soldOut] when no unit is
  /// left and the line of backups is full.
  Future<Result<Purchase>> buyNow({
    required String purchaseId,
    required String liveId,
    required String itemId,
    required String buyerId,
  });

  /// The seller passes over a buyer who did not confirm. A reserved unit goes
  /// to the next backup in line, or back to the stock if there is none.
  /// Refused with [RuleCode.lastLine] outside a live: cancel the order.
  Future<Result<void>> passToNext({
    required String purchaseId,
    required String sellerId,
  });

  Stream<List<Purchase>> watchForLive(String liveId);

  /// Every purchase in the seller's lives that still waits on the seller.
  /// Purchases outside a live are left out: they have no line of buyers and
  /// are handled as orders (ADR 0021).
  Stream<List<Purchase>> watchOpenForSeller(String sellerId);

  /// The buyer's own purchases in one live.
  Stream<List<Purchase>> watchBuyerInLive({
    required String buyerId,
    required String liveId,
  });
}
