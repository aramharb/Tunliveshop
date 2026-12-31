import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

part 'product_feed.freezed.dart';

/// A product added in this many last days is shown as new.
const int newProductDays = 7;

/// The feed sends at most this many photos per product.
const int maxFeedPhotos = 5;

/// A product as a card of the Accueil or a ticket of a shop page shows it
/// (scope 14). For an auction,
/// [priceMillimes] is the starting price.
@freezed
abstract class FeedProduct with _$FeedProduct {
  const factory FeedProduct({
    required String id,
    required String sellerId,
    required String title,
    required int priceMillimes,
    required DateTime createdAt,
    @Default(SellingMethod.fixedPrice) SellingMethod sellingMethod,

    /// In the seller's order, at most [maxFeedPhotos]; empty without photos.
    @Default(<String>[]) List<String> photoUrls,

    /// Where the seller's shop is, or the item itself for a buyer who sells
    /// (ADR 0022); null when the seller has not said.
    Governorate? governorate,

    /// The details a buyer sees on a shop page ticket (owner, 29 Dec 2026).
    /// Null when the seller did not give them.
    int? code,
    String? category,
    String? size,
    String? color,
    ItemCondition? condition,
    String? description,

    /// Listed by a buyer in their mini boutique, not by a seller (ADR 0022).
    @Default(false) bool fromBuyer,
  }) = _FeedProduct;
}

/// What the feed shows. Null means "any".
@freezed
abstract class ProductFeedFilter with _$ProductFeedFilter {
  const factory ProductFeedFilter({
    String? category,
    Governorate? governorate,

    /// Only the products of this seller: their shop page (scope 14).
    String? sellerId,
  }) = _ProductFeedFilter;
}

/// Where the next page starts: right after this product. A position instead
/// of a page number, so products added while scrolling repeat nothing.
///
/// Buyers' items come after every seller's product, ordered by the points of
/// their owner (ADR 0022). The points never leave the server: it works them
/// out again from [sellerId], so a page can repeat a product when they change.
@freezed
abstract class ProductFeedCursor with _$ProductFeedCursor {
  const factory ProductFeedCursor({
    required DateTime createdAt,
    required String id,
    @Default(false) bool fromBuyer,
    String? sellerId,
  }) = _ProductFeedCursor;
}

/// [shown] followed by the products of [next] it does not hold yet, by [id].
List<T> withoutRepeats<T>(
  List<T> shown,
  List<T> next,
  String Function(T product) id,
) {
  final known = {for (final p in shown) id(p)};
  return [
    ...shown,
    for (final p in next)
      if (known.add(id(p))) p,
  ];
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
