import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/text/arabizi.dart';
import 'package:souk_live/features/discovery/data/browsing_repository.dart';
import 'package:souk_live/features/discovery/data/fake_product_feed_repository.dart';
import 'package:souk_live/features/discovery/data/fake_ranking.dart';
import 'package:souk_live/features/discovery/domain/browsing.dart';
import 'package:souk_live/features/discovery/domain/product_feed.dart';

/// Mock-mode history. Same rules as the server's `record_browse`,
/// `for_you_products` and `clear_browsing_history`.
class FakeBrowsingRepository implements BrowsingRepository {
  FakeBrowsingRepository(this._db);

  final FakeBackend _db;

  @override
  Future<Result<void>> record({
    required String userId,
    required BrowseKind kind,
    String? query,
    String? itemId,
    String? liveId,
    String? sellerId,
    String? category,
    List<String> tags = const [],
  }) async {
    final event = fakeBrowseEvent(
      _db,
      userId: userId,
      kind: kind,
      query: query,
      itemId: itemId,
      liveId: liveId,
      sellerId: sellerId,
      category: category,
      tags: tags,
    );
    if (event != null) addBrowseEvent(_db, event);
    return const Ok(null);
  }

  @override
  Future<Result<List<FeedProduct>>> forYou({
    required String userId,
    int limit = 20,
  }) async {
    await _db.delay();
    final picked = fakeForYou(_db, userId, limit: limit);
    return Ok([for (final id in picked) fakeFeedProduct(_db, _db.items[id]!)]);
  }

  @override
  Future<Result<void>> clear({required String userId}) async {
    await _db.delay();
    _db.browsing.removeWhere((e) => e.userId == userId);
    _db.notify();
    return const Ok(null);
  }
}

/// The step as the server writes it, or null when it is not kept: an
/// unknown target, the buyer's own product, live or shop, or an empty search.
BrowseEvent? fakeBrowseEvent(
  FakeBackend db, {
  required String userId,
  required BrowseKind kind,
  String? query,
  String? itemId,
  String? liveId,
  String? sellerId,
  String? category,
  List<String> tags = const [],
}) {
  final at = db.clock();
  switch (kind) {
    case BrowseKind.product:
      final item = db.items[itemId];
      if (item == null || item.sellerId == userId) return null;
      return BrowseEvent(
        userId: userId,
        kind: kind,
        at: at,
        itemId: item.id,
        sellerId: item.sellerId,
        category: item.category,
        tags: item.tags,
        size: item.size,
        priceMillimes: item.priceMillimes,
      );
    case BrowseKind.live:
      final live = db.lives[liveId];
      if (live == null || live.sellerId == userId) return null;
      return BrowseEvent(
        userId: userId,
        kind: kind,
        at: at,
        liveId: live.id,
        sellerId: live.sellerId,
        category: live.category,
        tags: live.tags,
      );
    case BrowseKind.shop:
      if (sellerId == null ||
          sellerId == userId ||
          !(db.users[sellerId]?.isSeller ?? false)) {
        return null;
      }
      return BrowseEvent(
        userId: userId,
        kind: kind,
        at: at,
        sellerId: sellerId,
      );
    case BrowseKind.search:
      final words = normalizeArabizi(query ?? '');
      final clipped = words.length > 100 ? words.substring(0, 100) : words;
      // Same shape check as the server; ids are never typed by hand.
      final known =
          category != null && RegExp(r'^[a-z]+(\.[a-z]+)?$').hasMatch(category)
          ? category
          : null;
      if (clipped.isEmpty && known == null && tags.isEmpty) return null;
      return BrowseEvent(
        userId: userId,
        kind: kind,
        at: at,
        query: clipped.isEmpty ? null : clipped,
        category: known,
        tags: tags.take(10).toList(),
      );
  }
}

/// Adds [event] unless the same step was written within [browseRepeatGap],
/// then keeps the [browseKeep] newest steps of the buyer within
/// [browseWindow].
void addBrowseEvent(FakeBackend db, BrowseEvent event) {
  final mine = db.browsing.where((e) => e.userId == event.userId);
  final repeat = mine.any(
    (e) => e.sameAs(event) && event.at.difference(e.at) < browseRepeatGap,
  );
  if (repeat) return;
  db.browsing.add(event);
  final since = event.at.subtract(browseWindow);
  final kept = db.browsing
      .where((e) => e.userId == event.userId && e.at.isAfter(since))
      .toList()
      .reversed
      .take(browseKeep)
      .toSet();
  db.browsing.removeWhere((e) => e.userId == event.userId && !kept.contains(e));
}

/// Everything that says what [userId] likes: history, bookmarks, purchases.
List<Signal> fakeSignals(FakeBackend db, String userId) => [
  for (final e in db.browsing)
    if (e.userId == userId) signalOf(e),
  for (final b in db.bookmarks)
    if (b.userId == userId) ...[
      if (db.items[b.itemId] case final item?)
        (
          kind: SignalKind.bookmark,
          at: b.createdAt,
          category: item.category,
          tags: item.tags,
          size: item.size,
          sellerId: item.sellerId,
          priceMillimes: item.priceMillimes,
          query: null,
        ),
      if (db.lives[b.liveId] case final live?)
        (
          kind: SignalKind.bookmark,
          at: b.createdAt,
          category: live.category,
          tags: live.tags,
          size: null,
          sellerId: live.sellerId,
          priceMillimes: null,
          query: null,
        ),
    ],
  for (final p in db.purchases.values)
    if (p.buyerId == userId)
      if (db.items[p.itemId] case final item?)
        (
          kind: SignalKind.purchase,
          at: p.createdAt,
          category: item.category,
          tags: item.tags,
          size: item.size,
          sellerId: item.sellerId,
          priceMillimes: item.priceMillimes,
          query: null,
        ),
];

/// [userId]'s profile, as `for_you_products` builds it.
InterestProfile fakeInterestProfile(FakeBackend db, String userId) =>
    interestProfile(now: db.clock(), signals: fakeSignals(db, userId));

/// Mock-mode `for_you_products`: product ids, the sellers' best first, then
/// the items of buyers (ADR 0022).
List<String> fakeForYou(FakeBackend db, String userId, {int limit = 20}) {
  final now = db.clock();
  final bought = {
    for (final p in db.purchases.values)
      if (p.buyerId == userId) p.itemId,
  };
  final justSeen = {
    for (final e in db.browsing)
      if (e.userId == userId &&
          e.kind == BrowseKind.product &&
          now.difference(e.at) < browseJustSeen)
        ?e.itemId,
  };
  List<ForYouCandidate> candidates({required bool fromBuyers}) => [
    for (final item in db.items.values)
      if (fakeOnSale(db, item) &&
          fakeFromBuyer(db, item) == fromBuyers &&
          item.sellerId != userId &&
          !bought.contains(item.id))
        (
          id: item.id,
          sellerId: item.sellerId,
          category: item.category,
          tags: item.tags,
          size: item.size,
          priceMillimes: item.priceMillimes,
          createdAt: fakeAddedAt(db, item),
          searchText: productSearchText(
            item.title,
            item.description,
            item.category,
          ),
        ),
  ];
  final profile = fakeInterestProfile(db, userId);
  final scores = <String, double>{};
  return [
    for (final p in [
      ...recommendProducts(
        now: now,
        candidates: candidates(fromBuyers: false),
        profile: profile,
        followed: db.follows[userId] ?? const {},
        justSeen: justSeen,
        sellerScore: (id) =>
            scores.putIfAbsent(id, () => fakeSellerStats(db, id).score),
        limit: limit,
      ),
      ...recommendBuyerItems(
        candidates: candidates(fromBuyers: true),
        profile: profile,
        justSeen: justSeen,
        points: (id) => fakeBuyerPoints(db, id),
      ),
    ])
      p.id,
  ];
}
