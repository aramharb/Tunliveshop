import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/data/fake_live_repository.dart';
import 'package:souk_live/features/discovery/domain/ranking.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/shop/data/fake_shop_repository.dart';

/// P3-03: seller score and live recommendations.
void main() {
  final now = DateTime(2026, 12, 17, 20);

  test('a new seller starts with fair marks', () {
    expect(const SellerStats().score, 69.0);
    expect(const SellerStats().deliveryRate, isNull);
  });

  test('score weights rating, delivery, cancels, complaints, followers', () {
    const good = SellerStats(
      ratingAverage: 5,
      ratingCount: 10,
      delivered: 10,
      pastCheckout: 10,
      followers: 1000,
    );
    expect(good.score, 100.0);
    const bad = SellerStats(
      ratingAverage: 2,
      ratingCount: 3,
      delivered: 5,
      failed: 5,
      pastCheckout: 20,
      sellerCancels: 10,
      complaints: 1,
    );
    // 16 + 12.5 + 7.5 + 0 + 0
    expect(bad.score, 36.0);
    // Two reviews are not enough for the stars to count.
    expect(
      const SellerStats(ratingAverage: 1, ratingCount: 2).score,
      const SellerStats().score,
    );
  });

  test('stats count only the seller cancels and recent orders', () {
    Order order(String id, OrderStatus s, {int daysAgo = 1}) => Order(
      id: id,
      number: 1,
      liveId: 'l',
      sellerId: 's',
      buyerId: 'b',
      createdAt: now.subtract(Duration(days: daysAgo)),
      status: s,
    );
    final stats = sellerStatsFrom(
      sellerId: 's',
      now: now,
      orders: [
        order('1', OrderStatus.delivered),
        order('2', OrderStatus.refused),
        order('3', OrderStatus.cancelled),
        order('4', OrderStatus.cancelled),
        order('5', OrderStatus.expired),
        order('6', OrderStatus.delivered, daysAgo: 120),
      ],
      events: [
        OrderEvent(
          orderId: '3',
          status: OrderStatus.cancelled,
          at: now,
          actorId: 's',
        ),
        OrderEvent(
          orderId: '4',
          status: OrderStatus.cancelled,
          at: now,
          actorId: 'b',
        ),
      ],
      requests: const [],
      ratingAverage: null,
      ratingCount: 0,
      followers: 0,
    );
    expect(
      (stats.delivered, stats.failed, stats.pastCheckout, stats.sellerCancels),
      (1, 1, 4, 1),
    );
  });

  test('recommendations: followed, interest, similar; never my own', () {
    LiveSession live(String id, String seller, String category, int viewers) =>
        LiveSession(
          id: id,
          sellerId: seller,
          title: id,
          category: category,
          status: LiveStatus.live,
          viewerCount: viewers,
        );
    final picks = recommendLives(
      userId: 'me',
      now: now,
      lives: [
        live('mine', 'me', 'a', 100),
        live('f', 'followed', 'x', 0),
        live('i', 'other', 'shoes', 0),
        live('s', 'alike', 'y', 0),
        live('p', 'big', 'z', 500),
        LiveSession(
          id: 'far',
          sellerId: 'followed',
          title: 'far',
          category: 'x',
          status: LiveStatus.scheduled,
          scheduledAt: now.add(const Duration(days: 9)),
        ),
      ],
      followed: {'followed'},
      interests: {'shoes'},
      similarSellers: {'alike'},
      newSellers: const {},
      sellerScore: (_) => 69,
    );
    expect([for (final p in picks) p.liveId], ['f', 'i', 'p', 's']);
    expect(picks.first.reason, RecommendReason.followed);
    expect(picks.last.reason, RecommendReason.similar);
  });

  test(
    'fake repositories: stats for sellers only, picks from follows',
    () async {
      final db = FakeBackend(latency: Duration.zero, clock: () => now);
      addTearDown(db.dispose);
      final shops = FakeShopRepository(db);
      expect(await shops.myStats(callerId: 'b1'), isA<Err<SellerStats>>());
      expect(await shops.myStats(callerId: 's2'), isA<Ok<SellerStats>>());

      db.follows['b1'] = {'s3'};
      final r = await FakeLiveRepository(db).recommended(userId: 'b1');
      final picks = (r as Ok<List<Recommendation>>).value;
      expect(picks.first.liveId, 'l2');
      expect(picks.first.reason, RecommendReason.followed);
    },
  );
}
