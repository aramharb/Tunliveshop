import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/features/finance/domain/finance.dart';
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
  DateTime? from,
  DateTime? to,
}) {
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
  final lives = <String, Ranked>{};
  final categories = <String, Ranked>{};
  for (final o in ahead) {
    final l = lives[o.order.liveId];
    lives[o.order.liveId] = Ranked(
      key: o.order.liveId,
      label: o.liveTitle,
      valueMillimes: (l?.valueMillimes ?? 0) + o.subtotalMillimes,
      count: (l?.count ?? 0) + o.lines.length,
    );
    for (final line in o.lines) {
      final cat = items[line.itemId]?.category ?? '';
      final c = categories[cat];
      categories[cat] = Ranked(
        key: cat,
        label: cat,
        valueMillimes: (c?.valueMillimes ?? 0) + line.priceMillimes,
        count: (c?.count ?? 0) + 1,
      );
    }
  }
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
    topLives: top(lives),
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
