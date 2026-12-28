import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/features/profile/domain/tunisia.dart';

part 'product_feed.freezed.dart';

/// A product added in this many last days is shown as new.
const int newProductDays = 7;

/// A product as a card of the Accueil shows it (scope 14). For an auction,
/// [priceMillimes] is the starting price.
@freezed
abstract class FeedProduct with _$FeedProduct {
  const factory FeedProduct({
    required String id,
    required String sellerId,
    required String title,
    required int priceMillimes,
    required DateTime createdAt,
    String? photoUrl,

    /// Where the seller's shop is; null when the seller has not said.
    Governorate? governorate,
  }) = _FeedProduct;
}

/// What the Accueil shows. Null means "any".
@freezed
abstract class ProductFeedFilter with _$ProductFeedFilter {
  const factory ProductFeedFilter({
    String? category,
    Governorate? governorate,
  }) = _ProductFeedFilter;
}

/// Where the next page starts: right after this product. A position instead
/// of a page number, so products added while scrolling repeat nothing.
@freezed
abstract class ProductFeedCursor with _$ProductFeedCursor {
  const factory ProductFeedCursor({
    required DateTime createdAt,
    required String id,
  }) = _ProductFeedCursor;
}

/// One page of the feed; [next] is null on the last page.
class ProductFeedPage {
  const ProductFeedPage({required this.products, required this.next});

  final List<FeedProduct> products;
  final ProductFeedCursor? next;
}

/// The small label on a photo.
enum FeedBadge { fresh, nearby }

/// At most one label; new wins over nearby.
FeedBadge? feedBadge(
  FeedProduct product, {
  required DateTime now,
  required Governorate? buyerGovernorate,
}) {
  if (now.difference(product.createdAt) <
      const Duration(days: newProductDays)) {
    return FeedBadge.fresh;
  }
  return buyerGovernorate != null && product.governorate == buyerGovernorate
      ? FeedBadge.nearby
      : null;
}
