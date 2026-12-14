import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

/// Seller articles. Real implementation: Supabase `items` table (Milestone 4).
abstract interface class ItemRepository {
  Stream<List<SellerItem>> watchSellerItems(String sellerId);

  Future<SellerItem?> getItem(String itemId);

  Future<Result<SellerItem>> saveItem(SellerItem item);
}
