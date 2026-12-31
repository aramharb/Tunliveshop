import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/domain/product_feed.dart';

/// Products on sale for the buyer's Accueil and shop pages (scope 14). Real implementation:
/// the `product_feed` RPC (P1-15).
abstract interface class ProductFeedRepository {
  /// Products that are active, in stock and not live-only, matching [filter],
  /// newest first then by id; then the items of buyers (ADR 0022), by their
  /// owner's points, only when the category was picked or searched for, or on
  /// the owner's own page. [after] is the previous page's
  /// [ProductFeedPage.next]; null loads the first page.
  Future<Result<ProductFeedPage>> load(
    ProductFeedFilter filter, {
    ProductFeedCursor? after,
  });
}
