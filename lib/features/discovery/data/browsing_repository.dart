import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/domain/browsing.dart';
import 'package:souk_live/features/discovery/domain/product_feed.dart';

/// Each buyer's own history and what is picked from it (owner, 29 Dec 2026).
/// A buyer only ever reads, adds to or clears their own history. Real
/// implementation: `record_browse`, `for_you_products` and
/// `clear_browsing_history` (P1-15).
abstract interface class BrowsingRepository {
  /// Adds one step to [userId]'s history. For a product, live or shop only
  /// the id is needed: the details come from the product, live or shop
  /// itself. A search gives its [query] and the [category] and [tags] it
  /// names or picked. Steps on one's own products, lives or shop, and the
  /// same step again within [browseRepeatGap], are not kept.
  Future<Result<void>> record({
    required String userId,
    required BrowseKind kind,
    String? query,
    String? itemId,
    String? liveId,
    String? sellerId,
    String? category,
    List<String> tags = const [],
  });

  /// "Lik inti": products on sale picked from [userId]'s history,
  /// bookmarks, purchases and followed sellers, best first. After the
  /// [limit] products of sellers, up to [forYouBuyerPlaces] items of buyers.
  Future<Result<List<FeedProduct>>> forYou({
    required String userId,
    int limit = 20,
  });

  /// Deletes all of [userId]'s history (bookmarks and purchases stay).
  Future<Result<void>> clear({required String userId});
}
