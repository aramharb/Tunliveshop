import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/discovery/domain/browsing.dart';
import 'package:souk_live/features/discovery/domain/ranking.dart';
import 'package:souk_live/features/reviews/domain/review.dart';
import 'package:souk_live/features/score/data/fake_score_repository.dart';
import 'package:souk_live/features/shop/domain/shop.dart';

/// Mock-mode `seller_stats`. Fake users have no sign-up date, so every
/// follower counts here (the server leaves out accounts under 7 days).
SellerStats fakeSellerStats(FakeBackend db, String sellerId) {
  final rating = shopRating(
    db.reviews.values.where((r) => r.sellerId == sellerId),
  );
  return sellerStatsFrom(
    sellerId: sellerId,
    now: db.clock(),
    orders: db.orders.values,
    events: db.orderEvents,
    requests: db.orderRequests.values,
    ratingAverage: rating.average,
    ratingCount: rating.count,
    followers: db.follows.values.where((s) => s.contains(sellerId)).length,
  );
}

/// Mock-mode `recommended_lives` for [userId].
List<Recommendation> fakeRecommendations(
  FakeBackend db,
  String userId, {
  int limit = 20,
}) {
  final now = db.clock();
  final followed = db.follows[userId] ?? const <String>{};
  final interests = <String>{
    for (final p in db.purchases.values)
      if (p.buyerId == userId) ?db.items[p.itemId]?.category,
    for (final b in db.bookmarks)
      if (b.userId == userId) ...[
        if (b.itemId != null) ?db.items[b.itemId]?.category,
        if (b.liveId != null) ?db.lives[b.liveId]?.category,
      ],
    for (final l in db.lives.values)
      if (followed.contains(l.sellerId)) l.category,
    // What the buyer searched for and opened lately (owner, 29 Dec 2026).
    ...interestProfile(
      now: now,
      signals: [
        for (final e in db.browsing)
          if (e.userId == userId) signalOf(e),
      ],
    ).topCategories(),
  };
  final followedCategories = {
    for (final id in followed) ...?db.shops[id]?.categories.map(groupOf),
  };
  final similar = {
    for (final s in db.shops.values)
      if (!followed.contains(s.sellerId) &&
          s.categories.map(groupOf).any(followedCategories.contains))
        s.sellerId,
  };
  final newSellers = {
    for (final s in db.shops.values)
      if (s.createdAt != null &&
          s.createdAt!.isAfter(now.subtract(const Duration(days: newShopDays))))
        s.sellerId,
  };
  final scores = <String, double>{};
  return recommendLives(
    userId: userId,
    now: now,
    lives: db.lives.values.where((l) => !fakeIsClosed(db, l.sellerId)),
    followed: followed,
    interests: interests,
    similarSellers: similar,
    newSellers: newSellers,
    sellerScore: (id) =>
        scores.putIfAbsent(id, () => fakeSellerStats(db, id).score),
    limit: limit,
  );
}
