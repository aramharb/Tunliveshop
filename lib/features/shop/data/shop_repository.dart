import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/domain/ranking.dart';
import 'package:souk_live/features/shop/domain/shop.dart';

/// The seller lists on the home page (P3-02).
enum HomeSellerKind {
  /// Most followers.
  popular,

  /// Most Buy presses in the last 7 days.
  trending,

  /// Shops opened in the last 30 days, newest first.
  newcomers,
}

/// Sellers' shops (scope 2.2). Real implementation: `shops` table (P1-15).
abstract interface class ShopRepository {
  /// The shop of [sellerId], or null when the seller has not made one yet.
  Stream<Shop?> watchShop(String sellerId);

  /// Saves the caller's shop. Refuses an empty name, a bad phone or a
  /// delivery fee below 0 or above [maxDeliveryFeeMillimes].
  Future<Result<Shop>> saveShop({required String callerId, required Shop shop});

  /// Seller ids for one home list, best first, at most [limit]. Server:
  /// `home_sellers`.
  /// The caller's own indicators and ranking score (P3-03); notOwner for a
  /// buyer. Server: `seller_performance`.
  Future<Result<SellerStats>> myStats({required String callerId});

  Future<Result<List<String>>> homeSellers(
    HomeSellerKind kind, {
    int limit = 10,
  });
}
