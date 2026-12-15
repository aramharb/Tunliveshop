import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/features/analytics/domain/live_summary.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

part 'live_stats.freezed.dart';

/// The numbers the seller follows while on air (scope 2.13). Values are in
/// millimes; "estimated" because a held product may still be refused.
@freezed
abstract class LiveStats with _$LiveStats {
  const factory LiveStats({
    required int viewers,
    required int peakViewers,
    required Duration? duration,

    /// Every Buy now tap that reached the server, backups included.
    required int purchaseRequests,

    /// Products held by a buyer right now.
    required int productsPurchased,

    /// The live's orders that are still going ahead.
    required int activeOrders,
    required int grossMillimes,
    required int auctionMillimes,
    required int fixedPriceMillimes,
    required int newFollowers,
    required int reactions,
    required int comments,
    required int shares,

    /// The three biggest spenders.
    required List<LiveBuyer> topBuyers,

    /// Bidders in the auction running now.
    required int activeBidders,

    /// Pieces left of the live's products.
    required int stockRemaining,

    /// Buyers per peak viewer, 0 to 1; null without viewers.
    required double? conversion,
  }) = _LiveStats;
}

const _gone = {OrderStatus.expired, OrderStatus.cancelled};

/// Adds the live up from what its seller already reads. [followTimes] are
/// when each follower followed; those since the live started are new.
LiveStats liveStats({
  required LiveSession live,
  required Iterable<Purchase> purchases,
  required Map<String, SellerItem> items,
  required DateTime now,
  Iterable<Auction> auctions = const [],
  Iterable<OrderSummary> orders = const [],
  Iterable<DateTime> followTimes = const [],
  int commentCount = 0,
  int reactionCount = 0,
  int shareCount = 0,
}) {
  final summary = liveSummary(
    live: live,
    purchases: purchases,
    items: items,
    auctions: auctions,
    orders: orders,
    commentCount: commentCount,
    reactionCount: reactionCount,
  );
  final start = live.startedAt;
  final end = live.endedAt ?? now;
  final auctionValue = summary.sold
      .where((s) => s.byAuction)
      .fold(0, (sum, s) => sum + s.priceMillimes);
  final running = summary.auctions.where(
    (a) => a.status == AuctionStatus.running,
  );
  return LiveStats(
    viewers: live.viewerCount,
    peakViewers: live.peakViewerCount,
    duration: start == null ? null : end.difference(start),
    purchaseRequests: purchases.where((p) => p.liveId == live.id).length,
    productsPurchased: summary.sold.length,
    activeOrders: orders
        .where(
          (o) => o.order.liveId == live.id && !_gone.contains(o.order.status),
        )
        .length,
    grossMillimes: summary.orderValueMillimes,
    auctionMillimes: auctionValue,
    fixedPriceMillimes: summary.orderValueMillimes - auctionValue,
    newFollowers: start == null
        ? 0
        : followTimes
              .where((t) => !t.isBefore(start) && !t.isAfter(end))
              .length,
    reactions: reactionCount,
    comments: commentCount,
    shares: shareCount,
    topBuyers: summary.buyers.take(3).toList(),
    activeBidders: running.fold(0, (n, a) => n + a.bidderCount),
    stockRemaining: [
      for (final id in live.productIds)
        if (items[id] case final item?) item.stock,
    ].fold(0, (a, b) => a + b),
    conversion: summary.conversion,
  );
}
