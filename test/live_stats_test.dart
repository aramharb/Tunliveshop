import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/analytics/domain/live_stats.dart';
import 'package:souk_live/features/analytics/domain/seller_analytics.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/social/data/fake_social_repository.dart';

/// P3-11: on-air numbers, conversion per live, best products, follower
/// growth and the analytics export.
void main() {
  SellerItem item(String id, int stock) => SellerItem(
    id: id,
    sellerId: 's',
    code: int.parse(id.substring(1)),
    title: 'Item $id',
    category: 'women',
    priceMillimes: 10000,
    stock: stock,
  );
  final items = {
    for (final i in [item('i1', 2), item('i2', 0), item('i3', 5)]) i.id: i,
  };
  final start = DateTime(2026, 12, 17, 20);
  final live = LiveSession(
    id: 'l1',
    sellerId: 's',
    title: 'Soldes',
    category: 'women',
    status: LiveStatus.live,
    startedAt: start,
    viewerCount: 12,
    peakViewerCount: 20,
    productIds: const ['i1', 'i2', 'i3'],
  );
  Purchase p(
    String id,
    String itemId,
    String buyer,
    int price, {
    PurchaseStatus status = PurchaseStatus.reserved,
    String? auction,
  }) => Purchase(
    id: id,
    liveId: 'l1',
    itemId: itemId,
    buyerId: buyer,
    sellerId: 's',
    priceMillimes: price,
    position: 1,
    status: status,
    createdAt: start,
    auctionId: auction,
  );

  test('live stats add up the live while on air', () {
    final s = liveStats(
      live: live,
      items: items,
      now: start.add(const Duration(minutes: 30, seconds: 5)),
      purchases: [
        p('p1', 'i1', 'b1', 20000),
        p('p2', 'i1', 'b2', 20000, status: PurchaseStatus.backup),
        p('p3', 'i2', 'b2', 15000),
        p('p4', 'i3', 'b3', 40000, auction: 'a1'),
        p('p5', 'i3', 'b1', 5000),
      ],
      auctions: [
        Auction(
          id: 'a2',
          liveId: 'l1',
          itemId: 'i3',
          sellerId: 's',
          startPriceMillimes: 10000,
          minIncrementMillimes: 1000,
          mode: AuctionMode.standard,
          startedAt: start,
          endsAt: start.add(const Duration(hours: 1)),
          status: AuctionStatus.running,
          bidderCount: 4,
        ),
      ],
      followTimes: [
        DateTime(2026, 12),
        start.add(const Duration(minutes: 2)),
        start.add(const Duration(minutes: 9)),
      ],
      commentCount: 30,
      reactionCount: 50,
      shareCount: 3,
    );
    expect(s.viewers, 12);
    expect(s.duration, const Duration(minutes: 30, seconds: 5));
    expect(s.purchaseRequests, 5);
    expect(s.productsPurchased, 4);
    expect(s.grossMillimes, 80000);
    expect(s.auctionMillimes, 40000);
    expect(s.fixedPriceMillimes, 40000);
    expect(s.newFollowers, 2);
    expect(s.shares, 3);
    expect(s.activeBidders, 4);
    expect(s.stockRemaining, 7);
    expect(s.topBuyers.map((b) => b.buyerId), ['b3', 'b1', 'b2']);
    expect(s.conversion, 3 / 20);
  });

  test('conversion per live, best products, new followers, export', () {
    Order order(String id, String liveId, String buyer) => Order(
      id: id,
      number: 1,
      liveId: liveId,
      sellerId: 's',
      buyerId: buyer,
      createdAt: DateTime(2026, 12, 10),
      status: OrderStatus.completed,
    );
    OrderSummary o(
      String id,
      String liveId,
      String buyer,
      List<String> lineItems,
    ) => OrderSummary(
      order: order(id, liveId, buyer),
      lines: [
        for (final i in lineItems)
          OrderLine(
            purchaseId: 'p-$id-$i',
            itemId: i,
            code: 1,
            title: i,
            method: SellingMethod.fixedPrice,
            priceMillimes: 10000,
          ),
      ],
      buyerName: buyer,
      liveTitle: liveId,
    );
    final lives = {
      'l1': live.copyWith(peakViewerCount: 10),
      'l2': live.copyWith(id: 'l2', peakViewerCount: 0),
    };
    final a = sellerAnalytics(
      orders: [
        o('1', 'l1', 'b1', ['i1', 'i3']),
        o('2', 'l1', 'b2', ['i3']),
        o('3', 'l2', 'b1', ['i2']),
      ],
      items: items,
      lives: lives,
      followTimes: [DateTime(2026, 11, 30), DateTime(2026, 12, 5)],
      from: DateTime(2026, 12),
    );
    expect(a.topLives.firstWhere((r) => r.key == 'l1').conversion, 0.2);
    expect(a.topLives.firstWhere((r) => r.key == 'l2').conversion, isNull);
    expect(a.conversionRate, 0.2);
    expect(a.topProducts.first.key, 'i3');
    expect(a.topProducts.first.count, 2);
    expect(a.newFollowers, 1);

    final csv = sellerAnalyticsCsv(a, previous: a);
    expect(csv.split('\r\n').first, 'metric,value,previous_period');
    expect(csv, contains('sales_dt,40.000,40.000'));
    expect(csv, contains('conversion_rate,0.2000,0.2000'));
    expect(csv, contains('product,Item i3,20.000,2,'));
  });

  test('fake follows keep their date and shares count once a person', () async {
    var now = DateTime(2026, 12, 17, 20);
    final db = FakeBackend(latency: Duration.zero, clock: () => now);
    addTearDown(db.dispose);
    final social = FakeSocialRepository(db);
    final before = (await social.watchFollowTimes('s2').first).length;
    now = now.add(const Duration(minutes: 1));
    await social.setFollow(userId: 'b3', sellerId: 's2', follow: true);
    final times = await social.watchFollowTimes('s2').first;
    expect(times.length, before + 1);
    expect(times, contains(now));
    await social.countLiveShare(liveId: 'l1', userId: 'b1');
    await social.countLiveShare(liveId: 'l1', userId: 'b1');
    await social.countLiveShare(liveId: 'l1', userId: 'b2');
    expect(await social.watchLiveShareCount('l1').first, 2);
  });
}
