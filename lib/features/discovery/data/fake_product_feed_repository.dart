import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/data/product_feed_repository.dart';
import 'package:souk_live/features/discovery/domain/browsing.dart';
import 'package:souk_live/features/discovery/domain/product_feed.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/score/data/fake_score_repository.dart';
import 'package:souk_live/features/score/domain/score.dart';
import 'package:souk_live/features/seller_items/domain/inventory.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/trust/data/fake_trust_repository.dart';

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
        if (fakeOnSale(_db, item) && _matches(item, filter))
          fakeFeedProduct(_db, item),
    ]..sort((a, b) => _compare(_position(a), _position(b)));
    final rest = after == null
        ? matches
        : matches.where((p) => _compare(_position(p), after) > 0).toList();
    final page = rest.take(pageSize).toList();
    return Ok(
      ProductFeedPage(
        products: page,
        next: rest.length > pageSize ? _position(page.last) : null,
      ),
    );
  }

  bool _matches(SellerItem item, ProductFeedFilter filter) =>
      (filter.sellerId == null || item.sellerId == filter.sellerId) &&
      (filter.category == null ||
          matchesCategory(item.category, filter.category!)) &&
      (filter.governorate == null ||
          fakeGovernorate(_db, item) == filter.governorate) &&
      // Buyers' items stay out of the open feed until their category was
      // searched for.
      (!fakeFromBuyer(_db, item) ||
          filter.sellerId != null ||
          filter.category != null ||
          _searched(item.category));

  bool _searched(String category) {
    final since = _db.clock().subtract(browseWindow);
    return _db.browsing.any(
      (e) =>
          e.userId == _db.currentUserId &&
          e.kind == BrowseKind.search &&
          e.at.isAfter(since) &&
          e.category != null &&
          matchesCategory(category, e.category!),
    );
  }

  static ProductFeedCursor _position(FeedProduct p) => ProductFeedCursor(
    createdAt: p.createdAt,
    id: p.id,
    fromBuyer: p.fromBuyer,
    sellerId: p.sellerId,
  );

  /// Sellers first, then the buyers with the highest score now, then newest,
  /// then the highest id.
  int _compare(ProductFeedCursor a, ProductFeedCursor b) {
    if (a.fromBuyer != b.fromBuyer) return a.fromBuyer ? 1 : -1;
    if (a.fromBuyer) {
      final byScore = fakeBuyerScore(
        _db,
        b.sellerId!,
      ).compareTo(fakeBuyerScore(_db, a.sellerId!));
      if (byScore != 0) return byScore;
    }
    final byDate = b.createdAt.compareTo(a.createdAt);
    return byDate != 0 ? byDate : b.id.compareTo(a.id);
  }
}

/// Whether [item] is in a buyer's mini boutique: its owner is not a seller
/// (ADR 0022).
bool fakeFromBuyer(FakeBackend db, SellerItem item) =>
    !(db.users[item.sellerId]?.isSeller ?? false);

/// The buyer score of scope 18.7, which orders the items of buyers (18.8). It
/// can be negative.
int fakeBuyerScore(FakeBackend db, String userId) =>
    ledgerTotal(fakeBuyerLedger(db, userId));

/// `items.created_at`. A product put straight in the fake backend has no
/// date: it is old.
DateTime fakeAddedAt(FakeBackend db, SellerItem item) =>
    db.itemCreatedAt[item.id] ?? DateTime(2000);

/// Where [item] is: the seller's shop decides, a buyer's item says it.
Governorate? fakeGovernorate(FakeBackend db, SellerItem item) =>
    fakeFromBuyer(db, item)
    ? item.governorate
    : db.shops[item.sellerId]?.governorate;

/// In the lists outside a live: active, in stock and not live-only. The items
/// of a frozen buyer and of a closed seller are left out.
bool fakeOnSale(FakeBackend db, SellerItem item) =>
    isOnSale(item) &&
    !item.liveOnly &&
    !fakeIsClosed(db, item.sellerId) &&
    !(fakeFromBuyer(db, item) && fakeIsFrozen(db, item.sellerId));

/// [item] as the feed sends it.
FeedProduct fakeFeedProduct(FakeBackend db, SellerItem item) => FeedProduct(
  id: item.id,
  sellerId: item.sellerId,
  title: item.title,
  priceMillimes: item.priceMillimes,
  sellingMethod: item.sellingMethod,
  createdAt: fakeAddedAt(db, item),
  photoUrls: item.photoUrls.take(maxFeedPhotos).toList(),
  governorate: fakeGovernorate(db, item),
  code: item.code,
  category: item.category,
  size: item.size,
  color: item.color,
  condition: item.condition,
  description: item.description,
  fromBuyer: fakeFromBuyer(db, item),
);
