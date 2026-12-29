import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/data/product_feed_repository.dart';
import 'package:souk_live/features/discovery/domain/product_feed.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

/// Mock-mode feed. Same rules as the server's `product_feed`.
class FakeProductFeedRepository implements ProductFeedRepository {
  FakeProductFeedRepository(this._db);

  final FakeBackend _db;

  static const int pageSize = 20;

  @override
  Future<Result<ProductFeedPage>> load(
    ProductFeedFilter filter, {
    ProductFeedCursor? after,
  }) async {
    await _db.delay();
    final matches = [
      for (final item in _db.items.values)
        if (_onSale(item) && _matches(item, filter)) _toFeed(item),
    ]..sort((a, b) => _compare(a.createdAt, a.id, b.createdAt, b.id));
    final rest = after == null
        ? matches
        : matches
              .where(
                (p) =>
                    _compare(p.createdAt, p.id, after.createdAt, after.id) > 0,
              )
              .toList();
    final page = rest.take(pageSize).toList();
    return Ok(
      ProductFeedPage(
        products: page,
        next: rest.length > pageSize
            ? ProductFeedCursor(
                createdAt: page.last.createdAt,
                id: page.last.id,
              )
            : null,
      ),
    );
  }

  bool _onSale(SellerItem item) => fakeOnSale(_db, item);

  bool _matches(SellerItem item, ProductFeedFilter filter) =>
      (filter.sellerId == null || item.sellerId == filter.sellerId) &&
      (filter.category == null ||
          matchesCategory(item.category, filter.category!)) &&
      (filter.governorate == null ||
          _db.shops[item.sellerId]?.governorate == filter.governorate);

  FeedProduct _toFeed(SellerItem item) => fakeFeedProduct(_db, item);

  /// Newest first, then the highest id first.
  static int _compare(DateTime atA, String idA, DateTime atB, String idB) {
    final byDate = atB.compareTo(atA);
    return byDate != 0 ? byDate : idB.compareTo(idA);
  }
}

/// On sale outside a live: active, in stock, not live-only, from a seller.
bool fakeOnSale(FakeBackend db, SellerItem item) =>
    item.status == ItemStatus.active &&
    item.stock > 0 &&
    !item.liveOnly &&
    (db.users[item.sellerId]?.isSeller ?? false);

/// [item] as the feed sends it.
FeedProduct fakeFeedProduct(FakeBackend db, SellerItem item) => FeedProduct(
  id: item.id,
  sellerId: item.sellerId,
  title: item.title,
  priceMillimes: item.priceMillimes,
  sellingMethod: item.sellingMethod,
  // A product put straight in the fake backend has no date: it is old.
  createdAt: db.itemCreatedAt[item.id] ?? DateTime(2000),
  photoUrls: item.photoUrls.take(maxFeedPhotos).toList(),
  governorate: db.shops[item.sellerId]?.governorate,
  code: item.code,
  category: item.category,
  size: item.size,
  color: item.color,
  condition: item.condition,
  description: item.description,
);
