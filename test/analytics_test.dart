import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/features/analytics/domain/live_summary.dart';
import 'package:souk_live/features/analytics/domain/seller_analytics.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/finance/domain/finance.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

/// P2-09: post-live summary and basic seller analytics.
void main() {
  SellerItem item(String id, int code, String category) => SellerItem(
    id: id,
    sellerId: 's',
    code: code,
    title: 'Item $code',
    category: category,
    priceMillimes: 10000,
    stock: 1,
  );
  final items = {
    for (final i in [
      item('i1', 1, 'women'),
      item('i2', 2, 'men'),
      item('i3', 3, 'women'),
      item('i4', 4, 'kids'),
    ])
      i.id: i,
  };

  group('liveSummary', () {
    final live = LiveSession(
      id: 'l',
      sellerId: 's',
      title: 'Fripe',
      category: 'women',
      status: LiveStatus.ended,
      startedAt: DateTime(2026, 12, 10, 20),
      endedAt: DateTime(2026, 12, 10, 21, 5, 30),
      peakViewerCount: 10,
      productIds: const ['i1', 'i2', 'i3', 'i4'],
    );
    Purchase p(
      String id,
      String itemId,
      String buyer,
      int price, {
      PurchaseStatus status = PurchaseStatus.reserved,
      String? auction,
      String liveId = 'l',
    }) => Purchase(
      id: id,
      liveId: liveId,
      itemId: itemId,
      buyerId: buyer,
      sellerId: 's',
      priceMillimes: price,
      position: 1,
      status: status,
      createdAt: DateTime(2026, 12, 10, 20, int.parse(id.substring(1))),
      auctionId: auction,
    );

    test('sales, unsold, buyers, value and audience', () {
      final s = liveSummary(
        live: live,
        items: items,
        purchases: [
          p('p1', 'i1', 'b1', 20000),
          p('p2', 'i1', 'b2', 20000, status: PurchaseStatus.backup),
          p('p3', 'i2', 'b2', 15000),
          p('p4', 'i3', 'b1', 30000, auction: 'a1'),
          p('p5', 'i4', 'b3', 9000, liveId: 'other'),
        ],
        auctions: [
          Auction(
            id: 'a1',
            liveId: 'l',
            itemId: 'i3',
            sellerId: 's',
            startPriceMillimes: 10000,
            minIncrementMillimes: 1000,
            mode: AuctionMode.standard,
            startedAt: DateTime(2026, 12, 10, 20, 30),
            endsAt: DateTime(2026, 12, 10, 20, 31),
            status: AuctionStatus.sold,
            highestBidMillimes: 30000,
            highestBidderId: 'b1',
            bidderCount: 3,
          ),
        ],
        commentCount: 42,
        reactionCount: 7,
      );
      expect(s.duration, const Duration(hours: 1, minutes: 5, seconds: 30));
      expect(s.sold.map((l) => l.itemId), ['i1', 'i2', 'i3']);
      expect(s.sold.last.byAuction, isTrue);
      expect(s.unsold.map((i) => i.id), ['i4']);
      expect(s.orderValueMillimes, 65000);
      expect(s.buyers.map((b) => (b.buyerId, b.itemCount, b.totalMillimes)), [
        ('b1', 2, 50000),
        ('b2', 1, 15000),
      ]);
      expect(s.buyNowRequests, 3);
      expect(s.conversion, 0.2);
      expect(s.auctions, hasLength(1));
      expect((s.commentCount, s.reactionCount), (42, 7));

      final csv = liveSummaryCsv(s, (id) => id == 'b1' ? 'Amel, T' : id);
      final rows = csv.split('\r\n');
      expect(rows.first, 'code,product,buyer,price_dt,method');
      expect(rows[1], '1,Item 1,"Amel, T",20.000,buy_now');
      expect(rows[3], '3,Item 3,"Amel, T",30.000,auction');
      expect(rows.last, '4,Item 4,,,unsold');
    });

    test('no viewers: no conversion; not started: no duration', () {
      final s = liveSummary(
        live: live.copyWith(peakViewerCount: 0, startedAt: null),
        items: items,
        purchases: const [],
      );
      expect(s.conversion, isNull);
      expect(s.duration, isNull);
      expect(s.unsold, hasLength(4));
    });
  });

  group('sellerAnalytics', () {
    OrderSummary o(
      String id,
      OrderStatus status,
      String buyer,
      List<(String, int, SellingMethod)> lines, {
      String live = 'l1',
      DateTime? at,
      bool confirmed = true,
    }) => OrderSummary(
      order: Order(
        id: id,
        number: 1,
        liveId: live,
        sellerId: 's',
        buyerId: buyer,
        createdAt: at ?? DateTime(2026, 12, 10),
        status: status,
        deliveryFeeMillimes: 7000,
        checkedOutAt: DateTime(2026, 12, 10),
        sellerConfirmedAt: confirmed ? DateTime(2026, 12, 10) : null,
      ),
      lines: [
        for (final (itemId, price, method) in lines)
          OrderLine(
            purchaseId: 'p-$id-$itemId',
            itemId: itemId,
            code: 1,
            title: itemId,
            method: method,
            priceMillimes: price,
          ),
      ],
      buyerName: buyer,
      liveTitle: live,
    );
    const fixed = SellingMethod.fixedPrice;
    const auction = SellingMethod.auction;
    final orders = [
      o('1', OrderStatus.completed, 'b1', [('i1', 20000, fixed)]),
      o('2', OrderStatus.delivered, 'b1', [('i3', 30000, auction)], live: 'l2'),
      o('3', OrderStatus.shipped, 'b2', [
        ('i2', 10000, fixed),
        ('i4', 50000, auction),
      ]),
      o('4', OrderStatus.refused, 'b3', [('i2', 1000, fixed)]),
      o('5', OrderStatus.cancelled, 'b4', [
        ('i2', 1000, fixed),
      ], confirmed: false),
      o('6', OrderStatus.returned, 'b2', [('i1', 1000, fixed)]),
      o('7', OrderStatus.completed, 'b9', [
        ('i1', 99000, fixed),
      ], at: DateTime(2026, 11, 20)),
    ];

    test('figures and rates of the range', () {
      final a = sellerAnalytics(
        orders: orders,
        items: items,
        from: DateTime(2026, 12),
      );
      expect(a.orderCount, 6);
      // 1, 2, 3 go ahead: 27000 + 37000 + 67000
      expect(a.salesMillimes, 131000);
      expect(a.completedOrders, 2);
      expect(a.productsSold, 4);
      expect(a.averageOrderMillimes, 131000 ~/ 3);
      expect(a.averageAuctionMillimes, 40000);
      expect(a.confirmationRate, 5 / 6);
      // delivered or completed 2, refused 1, returned 1
      expect(a.deliverySuccessRate, 0.5);
      expect(a.refusalRate, 0.25);
      expect(a.returnRate, 0.25);
      expect(a.cancellationRate, 1 / 6);
      // b1 has 2 orders that went ahead, b2 has 1
      expect(a.repeatBuyerRate, 0.5);
      expect(a.topLives.map((r) => (r.key, r.valueMillimes)), [
        ('l1', 80000),
        ('l2', 30000),
      ]);
      expect(a.topCategories.map((r) => r.key), ['women', 'kids', 'men']);
    });

    test('empty range', () {
      final a = sellerAnalytics(orders: const []);
      expect(a.averageOrderMillimes, isNull);
      expect(a.confirmationRate, isNull);
      expect(a.topLives, isEmpty);
    });
  });

  test('previousPeriod', () {
    final now = DateTime(2026, 12, 15, 18);
    expect(previousPeriod(FinanceRange.month, now), (
      from: DateTime(2026, 11),
      to: DateTime(2026, 12),
    ));
    expect(previousPeriod(FinanceRange.today, now), (
      from: DateTime(2026, 12, 14),
      to: DateTime(2026, 12, 15),
    ));
    expect(previousPeriod(FinanceRange.week, now), (
      from: DateTime(2026, 12, 2),
      to: DateTime(2026, 12, 9),
    ));
    expect(previousPeriod(FinanceRange.year, now)!.from, DateTime(2025));
    expect(previousPeriod(FinanceRange.all, now), isNull);
  });
}
