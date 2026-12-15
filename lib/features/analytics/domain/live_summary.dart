import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

part 'live_summary.freezed.dart';

/// One product a buyer holds after the live.
@freezed
abstract class SoldLine with _$SoldLine {
  const factory SoldLine({
    required String itemId,
    required int code,
    required String title,
    required String buyerId,
    required int priceMillimes,
    required bool byAuction,
  }) = _SoldLine;
}

/// One buyer's products in the live.
@freezed
abstract class LiveBuyer with _$LiveBuyer {
  const factory LiveBuyer({
    required String buyerId,
    required int itemCount,
    required int totalMillimes,
  }) = _LiveBuyer;
}

/// What a finished live brought (scope 2.14, basic 2.13).
@freezed
abstract class LiveSummary with _$LiveSummary {
  const factory LiveSummary({
    required Duration? duration,
    required int peakViewers,
    required List<SoldLine> sold,

    /// Products shown in the live that nobody holds.
    required List<SellerItem> unsold,
    required List<Auction> auctions,

    /// Biggest spender first.
    required List<LiveBuyer> buyers,

    /// Sum of the prices of [sold].
    required int orderValueMillimes,

    /// Delivery fees on the live's orders that are still going ahead.
    required int deliveryFeesMillimes,
    required int buyNowRequests,
    required int commentCount,
    required int reactionCount,
  }) = _LiveSummary;

  const LiveSummary._();

  /// Buyers per peak viewer, 0 to 1; null without viewers.
  double? get conversion =>
      peakViewers == 0 ? null : (buyers.length / peakViewers).clamp(0, 1);
}

const _dropped = {OrderStatus.expired, OrderStatus.cancelled};

/// Adds up the live from what the seller already reads: the purchases (a
/// reserved one is a sale), the items, the auctions, the orders and the chat.
LiveSummary liveSummary({
  required LiveSession live,
  required Iterable<Purchase> purchases,
  required Map<String, SellerItem> items,
  Iterable<Auction> auctions = const [],
  Iterable<OrderSummary> orders = const [],
  int commentCount = 0,
  int reactionCount = 0,
}) {
  final mine = purchases.where((p) => p.liveId == live.id).toList();
  final reserved =
      mine.where((p) => p.status == PurchaseStatus.reserved).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  final sold = [
    for (final p in reserved)
      SoldLine(
        itemId: p.itemId,
        code: items[p.itemId]?.code ?? 0,
        title: items[p.itemId]?.title ?? '',
        buyerId: p.buyerId,
        priceMillimes: p.priceMillimes,
        byAuction: p.auctionId != null,
      ),
  ];
  final soldIds = {for (final s in sold) s.itemId};
  final byBuyer = <String, LiveBuyer>{};
  for (final s in sold) {
    final b = byBuyer[s.buyerId];
    byBuyer[s.buyerId] = LiveBuyer(
      buyerId: s.buyerId,
      itemCount: (b?.itemCount ?? 0) + 1,
      totalMillimes: (b?.totalMillimes ?? 0) + s.priceMillimes,
    );
  }
  final start = live.startedAt;
  final end = live.endedAt;
  return LiveSummary(
    duration: start == null || end == null ? null : end.difference(start),
    peakViewers: live.peakViewerCount,
    sold: sold,
    unsold: [
      for (final id in live.productIds)
        if (!soldIds.contains(id) && items[id] != null) items[id]!,
    ],
    auctions: [
      for (final a in auctions)
        if (a.liveId == live.id) a,
    ],
    buyers: byBuyer.values.toList()
      ..sort((a, b) => b.totalMillimes.compareTo(a.totalMillimes)),
    orderValueMillimes: sold.fold(0, (s, l) => s + l.priceMillimes),
    deliveryFeesMillimes: orders
        .where(
          (o) =>
              o.order.liveId == live.id && !_dropped.contains(o.order.status),
        )
        .fold(0, (s, o) => s + (o.order.deliveryFeeMillimes ?? 0)),
    buyNowRequests: mine.where((p) => p.auctionId == null).length,
    commentCount: commentCount,
    reactionCount: reactionCount,
  );
}

/// The summary's sales as CSV (RFC 4180, CRLF) for a spreadsheet (scope 2.14
/// "export live session results").
String liveSummaryCsv(LiveSummary s, String Function(String) buyerName) {
  String cell(Object? v) {
    final t = '${v ?? ''}';
    return RegExp(r'[",\r\n]').hasMatch(t) ? '"${t.replaceAll('"', '""')}"' : t;
  }

  String dt(int m) => '${m ~/ 1000}.${(m % 1000).toString().padLeft(3, '0')}';
  return [
    'code,product,buyer,price_dt,method',
    for (final l in s.sold)
      [
        l.code,
        cell(l.title),
        cell(buyerName(l.buyerId)),
        dt(l.priceMillimes),
        if (l.byAuction) 'auction' else 'buy_now',
      ].join(','),
    for (final i in s.unsold)
      [i.code, cell(i.title), '', '', 'unsold'].join(','),
  ].join('\r\n');
}
