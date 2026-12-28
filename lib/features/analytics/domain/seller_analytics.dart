import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/features/finance/domain/finance.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

part 'seller_analytics.freezed.dart';

/// A live or a category with the value it sold.
@freezed
abstract class Ranked with _$Ranked {
  const factory Ranked({
    required String key,
    required String label,
    required int valueMillimes,
    required int count,

    /// For a live: its buyers per peak viewer, 0 to 1 (P3-11).
    double? conversion,
  }) = _Ranked;
}

/// The seller's basic performance over a range (scope 2.18, basic). Rates are
/// 0 to 1, null when there is nothing to divide by.
@freezed
abstract class SellerAnalytics with _$SellerAnalytics {
  const factory SellerAnalytics({
    required int orderCount,

    /// Value of orders that went ahead (confirmed or later, not lost).
    required int salesMillimes,
    required int completedOrders,
    required int productsSold,
    required int? averageOrderMillimes,
    required int? averageAuctionMillimes,
    required double? confirmationRate,
    required double? deliverySuccessRate,
    required double? cancellationRate,
    required double? refusalRate,
    required double? returnRate,
    required double? repeatBuyerRate,

    /// Best first, at most 5.
    required List<Ranked> topLives,
    required List<Ranked> topCategories,

    /// Products by pieces sold, best first, at most 5 (P3-11).
    @Default(<Ranked>[]) List<Ranked> topProducts,

    /// Buyers per peak viewer over the lives with orders in the range.
    double? conversionRate,

    /// People who started following in the range.
    @Default(0) int newFollowers,
  }) = _SellerAnalytics;
}

const _ahead = {
  OrderStatus.confirmed,
  OrderStatus.preparing,
  OrderStatus.ready,
  OrderStatus.shipped,
  OrderStatus.outForDelivery,
  OrderStatus.deliveryFailed,
  OrderStatus.delivered,
  OrderStatus.completed,
};
const _done = {OrderStatus.delivered, OrderStatus.completed};
const _returned = {OrderStatus.returning, OrderStatus.returned};

double? _rate(int part, int whole) => whole == 0 ? null : part / whole;

/// Basic analytics of the [orders] made in [from, to). [items] gives each
/// product's category.
SellerAnalytics sellerAnalytics({
  required Iterable<OrderSummary> orders,
  Map<String, SellerItem> items = const {},
  Map<String, LiveSession> lives = const {},
  Iterable<DateTime> followTimes = const [],
  DateTime? from,
  DateTime? to,
}) {
  bool inside(DateTime t) =>
      (from == null || !t.isBefore(from)) && (to == null || t.isBefore(to));
  final inRange = [
    for (final o in orders)
      if ((from == null || !o.order.createdAt.isBefore(from)) &&
          (to == null || o.order.createdAt.isBefore(to)))
        o,
  ];
  // Orders the buyer checked out: the seller had to answer them.
  final answered = inRange
      .where((o) => o.order.status != OrderStatus.open)
      .where((o) => o.order.checkedOutAt != null)
      .toList();
  final ahead = inRange.where((o) => _ahead.contains(o.order.status)).toList();
  final done = inRange.where((o) => _done.contains(o.order.status)).length;
  final refused = inRange
      .where((o) => o.order.status == OrderStatus.refused)
      .length;
  final returned = inRange
      .where((o) => _returned.contains(o.order.status))
      .length;
  final cancelled = inRange
      .where((o) => o.order.status == OrderStatus.cancelled)
      .length;
  final confirmedOnce = inRange
      .where((o) => o.order.sellerConfirmedAt != null)
      .length;
  final sales = ahead.fold(0, (s, o) => s + o.totalMillimes);
  final auctionLines = [
    for (final o in ahead)
      for (final l in o.lines)
        if (l.method == SellingMethod.auction) l.priceMillimes,
  ];
  final buyerOrders = <String, int>{};
  for (final o in ahead) {
    buyerOrders.update(o.order.buyerId, (n) => n + 1, ifAbsent: () => 1);
  }
  final byLive = <String, Ranked>{};
  final categories = <String, Ranked>{};
  final products = <String, Ranked>{};
  final liveBuyers = <String, Set<String>>{};
  for (final o in ahead) {
    // Orders made outside a live have no live to rank or viewers to convert.
    if (o.order.liveId case final liveId?) {
      liveBuyers.putIfAbsent(liveId, () => {}).add(o.order.buyerId);
      final l = byLive[liveId];
      byLive[liveId] = Ranked(
        key: liveId,
        label: o.liveTitle,
        valueMillimes: (l?.valueMillimes ?? 0) + o.subtotalMillimes,
        count: (l?.count ?? 0) + o.lines.length,
      );
    }
    for (final line in o.lines) {
      final cat = items[line.itemId]?.category ?? '';
      final c = categories[cat];
      categories[cat] = Ranked(
        key: cat,
        label: cat,
        valueMillimes: (c?.valueMillimes ?? 0) + line.priceMillimes,
        count: (c?.count ?? 0) + 1,
      );
      final p = products[line.itemId];
      products[line.itemId] = Ranked(
        key: line.itemId,
        label: items[line.itemId]?.title ?? '',
        valueMillimes: (p?.valueMillimes ?? 0) + line.priceMillimes,
        count: (p?.count ?? 0) + 1,
      );
    }
  }
  double? liveConversion(String liveId) {
    final peak = lives[liveId]?.peakViewerCount ?? 0;
    if (peak == 0) return null;
    return ((liveBuyers[liveId]?.length ?? 0) / peak).clamp(0, 1).toDouble();
  }

  final peaks = [
    for (final id in liveBuyers.keys)
      if ((lives[id]?.peakViewerCount ?? 0) > 0) id,
  ];
  final peakTotal = peaks.fold(0, (n, id) => n + lives[id]!.peakViewerCount);
  final buyerTotal = peaks.fold(0, (n, id) => n + liveBuyers[id]!.length);
  List<Ranked> top(Map<String, Ranked> m) =>
      (m.values.toList()
            ..sort((a, b) => b.valueMillimes.compareTo(a.valueMillimes)))
          .take(5)
          .toList();
  final delivered = done + refused + returned;
  return SellerAnalytics(
    orderCount: inRange.length,
    salesMillimes: sales,
    completedOrders: done,
    productsSold: ahead.fold(0, (s, o) => s + o.lines.length),
    averageOrderMillimes: ahead.isEmpty ? null : sales ~/ ahead.length,
    averageAuctionMillimes: auctionLines.isEmpty
        ? null
        : auctionLines.reduce((a, b) => a + b) ~/ auctionLines.length,
    confirmationRate: _rate(confirmedOnce, answered.length),
    deliverySuccessRate: _rate(done, delivered),
    cancellationRate: _rate(cancelled, inRange.length),
    refusalRate: _rate(refused, delivered),
    returnRate: _rate(returned, delivered),
    repeatBuyerRate: _rate(
      buyerOrders.values.where((n) => n > 1).length,
      buyerOrders.length,
    ),
    topLives: [
      for (final r in top(byLive))
        r.copyWith(conversion: liveConversion(r.key)),
    ],
    topProducts:
        (products.values.toList()..sort((a, b) {
              final byCount = b.count.compareTo(a.count);
              return byCount != 0
                  ? byCount
                  : b.valueMillimes.compareTo(a.valueMillimes);
            }))
            .take(5)
            .toList(),
    conversionRate: peakTotal == 0
        ? null
        : (buyerTotal / peakTotal).clamp(0, 1).toDouble(),
    newFollowers: followTimes.where(inside).length,
    topCategories: top({
      for (final e in categories.entries)
        if (e.key.isNotEmpty) e.key: e.value,
    }),
  );
}

/// The period just before [range] ends at [now] started, of the same kind,
/// to compare with (scope 2.18 "compare performance across periods"). Null
/// for all time.
({DateTime from, DateTime to})? previousPeriod(
  FinanceRange range,
  DateTime now,
) {
  final start = financeRangeStart(range, now);
  if (start == null) return null;
  final from = switch (range) {
    FinanceRange.today => DateTime(start.year, start.month, start.day - 1),
    FinanceRange.week => DateTime(start.year, start.month, start.day - 7),
    FinanceRange.month => DateTime(start.year, start.month - 1),
    FinanceRange.year => DateTime(start.year - 1),
    FinanceRange.all => start,
  };
  return (from: from, to: start);
}

/// The analytics as CSV (RFC 4180, CRLF) for a spreadsheet (scope 2.18
/// "export analytical reports"). Amounts in dinars with 3 decimals, rates
/// from 0 to 1 with 4 decimals.
String sellerAnalyticsCsv(SellerAnalytics a, {SellerAnalytics? previous}) {
  String cell(Object? v) {
    final s = '${v ?? ''}';
    return RegExp(r'[",\r\n]').hasMatch(s) ? '"${s.replaceAll('"', '""')}"' : s;
  }

  String dt(int? millimes) {
    if (millimes == null) return '';
    final sign = millimes < 0 ? '-' : '';
    final m = millimes.abs();
    return '$sign${m ~/ 1000}.${(m % 1000).toString().padLeft(3, '0')}';
  }

  String rate(double? r) => r == null ? '' : r.toStringAsFixed(4);
  List<(String, String)> rows(SellerAnalytics x) => [
    ('sales_dt', dt(x.salesMillimes)),
    ('orders', '${x.orderCount}'),
    ('completed_orders', '${x.completedOrders}'),
    ('products_sold', '${x.productsSold}'),
    ('average_order_dt', dt(x.averageOrderMillimes)),
    ('average_auction_dt', dt(x.averageAuctionMillimes)),
    ('confirmation_rate', rate(x.confirmationRate)),
    ('delivery_success_rate', rate(x.deliverySuccessRate)),
    ('cancellation_rate', rate(x.cancellationRate)),
    ('refusal_rate', rate(x.refusalRate)),
    ('return_rate', rate(x.returnRate)),
    ('repeat_buyer_rate', rate(x.repeatBuyerRate)),
    ('conversion_rate', rate(x.conversionRate)),
    ('new_followers', '${x.newFollowers}'),
  ];
  final before = previous == null ? null : rows(previous);
  final now = rows(a);
  return [
    'metric,value,previous_period',
    for (var i = 0; i < now.length; i++)
      '${now[i].$1},${now[i].$2},${before?[i].$2 ?? ''}',
    '',
    'kind,name,value_dt,count,conversion_rate',
    for (final r in a.topLives)
      'live,${cell(r.label)},${dt(r.valueMillimes)},${r.count},${rate(r.conversion)}',
    for (final r in a.topCategories)
      'category,${cell(r.label)},${dt(r.valueMillimes)},${r.count},',
    for (final r in a.topProducts)
      'product,${cell(r.label)},${dt(r.valueMillimes)},${r.count},',
  ].join('\r\n');
}
