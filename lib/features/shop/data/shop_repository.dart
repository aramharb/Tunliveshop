import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/shop/domain/shop.dart';

/// Sellers' shops (scope 2.2). Real implementation: `shops` table (P1-15).
abstract interface class ShopRepository {
  /// The shop of [sellerId], or null when the seller has not made one yet.
  Stream<Shop?> watchShop(String sellerId);

  /// Saves the caller's shop. Refuses an empty name, a bad phone or a
  /// delivery fee below 0 or above [maxDeliveryFeeMillimes].
  Future<Result<Shop>> saveShop({required String callerId, required Shop shop});
}
