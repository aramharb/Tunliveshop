import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

/// The seller's inventory (scope 2.3). Real implementation: Supabase `items`
/// table, codes given by the `assign_item_code` trigger (P1-15).
abstract interface class ItemRepository {
  Stream<List<SellerItem>> watchSellerItems(String sellerId);

  Future<SellerItem?> getItem(String itemId);

  /// Creates the product when [item]'s id is new (the code is assigned here,
  /// whatever the caller sent) or updates it (the code never changes).
  /// Checked with `validateItem`; only the owner may update.
  Future<Result<SellerItem>> saveItem(SellerItem item);

  /// Copies a product as a new draft with a new code and full stock.
  Future<Result<SellerItem>> duplicateItem({
    required String sellerId,
    required String itemId,
  });

  /// Deletes a product nobody bought. Refused with [RuleCode.itemHasSales]
  /// once a unit was sold or a buyer holds or waits for one.
  Future<Result<void>> deleteItem({
    required String sellerId,
    required String itemId,
  });

  Future<Result<SellerItem>> setStatus({
    required String sellerId,
    required String itemId,
    required ItemStatus status,
  });

  /// itemId -> units held by buyers right now (reserved purchases).
  Stream<Map<String, int>> watchReservedCounts(String sellerId);
}
