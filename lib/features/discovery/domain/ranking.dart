import 'dart:math' as math;

import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/domain/order_request.dart';

/// Orders this old or newer count toward a seller's score.
const Duration rankingWindow = Duration(days: 90);

/// A shop needs this many shown reviews before its stars count.
const int minReviewsForRating = 3;

/// A seller's indicators over the last [rankingWindow] (scope 2.19, 4.4) and
/// the score built from them. Same formula as `seller_stats` in SQL.
class SellerStats {
  const SellerStats({
    this.ratingAverage,
    this.ratingCount = 0,
    this.delivered = 0,
    this.failed = 0,
    this.pastCheckout = 0,
    this.sellerCancels = 0,
    this.complaints = 0,
    this.followers = 0,
  });

  final double? ratingAverage;
  final int ratingCount;

  /// Delivered or completed.
  final int delivered;

  /// Reached the door but refused, failed or sent back.
  final int failed;

  /// Orders past checkout (not open, not expired).
  final int pastCheckout;
  final int sellerCancels;

  /// Reports accepted by the seller or resolved by the owner.
  final int complaints;

  /// Followers whose account is older than 7 days.
  final int followers;

  /// Delivered share of orders that reached the door; null with none.
  double? get deliveryRate =>
      delivered + failed == 0 ? null : delivered / (delivered + failed);

  /// Share of orders past checkout that the seller cancelled; null with none.
  double? get cancelRate =>
      pastCheckout == 0 ? null : sellerCancels / pastCheckout;

  /// 0 to 100, one decimal: rating 40, delivery 25, cancels 15, complaints 10,
  /// followers 10. New sellers start with fair marks, not zero.
  double get score {
    final rating = ratingCount >= minReviewsForRating
        ? (ratingAverage ?? 0) / 5 * 40
        : 24.0;
    final delivery = deliveryRate == null ? 20.0 : deliveryRate! * 25;
    final cancels = cancelRate == null ? 15.0 : (1 - cancelRate!) * 15;
    final complaintPart = delivered == 0 && complaints == 0
        ? 10.0
        : 10 * (1 - math.min(1, complaints * 5 / math.max(delivered, 1)));
    final popularity =
        10 * math.min(1, math.log(1 + followers) / math.log(1001));
    final total = rating + delivery + cancels + complaintPart + popularity;
    return (total * 10).round() / 10;
  }
}

/// Counts a seller's indicators from their orders, events and requests.
SellerStats sellerStatsFrom({
  required String sellerId,
  required DateTime now,
  required Iterable<Order> orders,
  required Iterable<OrderEvent> events,
  required Iterable<OrderRequest> requests,
  required double? ratingAverage,
  required int ratingCount,
  required int followers,
}) {
  final since = now.subtract(rankingWindow);
  final mine = orders
      .where((o) => o.sellerId == sellerId && o.createdAt.isAfter(since))
      .toList();
  bool cancelledBySeller(Order o) =>
      o.status == OrderStatus.cancelled &&
      events.any(
        (e) =>
            e.orderId == o.id &&
            e.status == OrderStatus.cancelled &&
            e.actorId == sellerId,
      );
  return SellerStats(
    ratingAverage: ratingAverage,
    ratingCount: ratingCount,
    delivered: mine
        .where(
          (o) =>
              o.status == OrderStatus.delivered ||
              o.status == OrderStatus.completed,
        )
        .length,
    failed: mine
        .where(
          (o) => const {
            OrderStatus.refused,
            OrderStatus.deliveryFailed,
            OrderStatus.returning,
            OrderStatus.returned,
          }.contains(o.status),
        )
        .length,
    pastCheckout: mine
        .where(
          (o) =>
              o.status != OrderStatus.open && o.status != OrderStatus.expired,
        )
        .length,
    sellerCancels: mine.where(cancelledBySeller).length,
    complaints: requests
        .where(
          (r) =>
              r.sellerId == sellerId &&
              r.kind == RequestKind.report &&
              (r.status == RequestStatus.accepted ||
                  r.status == RequestStatus.resolved) &&
              r.createdAt.isAfter(since),
        )
        .length,
    followers: followers,
  );
}

/// Why a live is recommended, strongest first; shown under it.
enum RecommendReason { followed, interest, similar, newSeller, popular }

typedef Recommendation = ({
  String liveId,
  double score,
  RecommendReason reason,
});

/// Lives for "Lik inti" (scope 4.4), best first. Same weights as
/// `recommended_lives` in SQL: followed seller 30, a category the buyer
/// bought, bookmarked or follows 20, a seller with shop categories like a
/// followed one 10, a new shop 8, on air 10, viewers up to 10, and 0.3 x the
/// seller's score. Interests also hold the strongest categories the buyer
/// searched for or opened lately (`forYouLiveCategories`). Categories are
/// compared by group: buying a dress brings every clothes live. The caller's own lives and lives more than 7 days away
/// are left out.
List<Recommendation> recommendLives({
  required String userId,
  required DateTime now,
  required Iterable<LiveSession> lives,
  required Set<String> followed,
  required Set<String> interests,
  required Set<String> similarSellers,
  required Set<String> newSellers,
  required double Function(String sellerId) sellerScore,
  int limit = 20,
}) {
  final horizon = now.add(const Duration(days: 7));
  final interestGroups = interests.map(groupOf).toSet();
  final out = <Recommendation>[];
  for (final l in lives) {
    if (l.sellerId == userId) continue;
    final onAir = l.status == LiveStatus.live;
    final soon =
        l.status == LiveStatus.scheduled &&
        l.scheduledAt != null &&
        !l.scheduledAt!.isAfter(horizon);
    if (!onAir && !soon) continue;
    final isFollowed = followed.contains(l.sellerId);
    final isInterest = interestGroups.contains(groupOf(l.category));
    final isSimilar = similarSellers.contains(l.sellerId);
    final isNew = newSellers.contains(l.sellerId);
    final score =
        (isFollowed ? 30 : 0) +
        (isInterest ? 20 : 0) +
        (isSimilar ? 10 : 0) +
        (isNew ? 8 : 0) +
        (onAir ? 10 : 0) +
        math.min(10, math.log(1 + l.viewerCount) * 2) +
        sellerScore(l.sellerId) * 0.3;
    out.add((
      liveId: l.id,
      score: (score * 10).round() / 10,
      reason: isFollowed
          ? RecommendReason.followed
          : isInterest
          ? RecommendReason.interest
          : isSimilar
          ? RecommendReason.similar
          : isNew
          ? RecommendReason.newSeller
          : RecommendReason.popular,
    ));
  }
  out.sort((a, b) {
    final byScore = b.score.compareTo(a.score);
    return byScore != 0 ? byScore : a.liveId.compareTo(b.liveId);
  });
  return out.take(limit.clamp(1, 50)).toList();
}
