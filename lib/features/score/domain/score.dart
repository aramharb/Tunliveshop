import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/reviews/domain/review.dart';

/// Points a buyer gets for a delivered order (scope 18.7).
const int buyerDeliveredPoints = 10;

/// Points a buyer loses when they do not answer or do not finish the
/// purchase (scope 18.7).
const int buyerFailedPoints = -10;

/// What a completed order adds to the seller's ledger. It is information
/// only: it does not move the 0 to 10 figure.
const int sellerOrderPoints = 1;

/// The seller's figure goes from 0 to this.
const double sellerPointsMax = 10;

/// Why a ledger line exists.
enum ScoreKind { order, rating, adminAdjustment, reversal }

/// One line of a person's points ledger (scope 18.7).
///
/// [informational] lines show what happened but do not change the figure:
/// the seller's "+1 per completed order" and the stars of each rating.
class ScoreEntry {
  const ScoreEntry({
    required this.userId,
    required this.kind,
    required this.points,
    required this.createdAt,
    this.orderId,
    this.reviewId,
    this.reason,
    this.informational = false,
  });

  final String userId;
  final ScoreKind kind;
  final int points;
  final DateTime createdAt;
  final String? orderId;
  final String? reviewId;

  /// Why an admin gave or took points.
  final String? reason;
  final bool informational;
}

/// The delivery went through: the seller confirmed it reached the buyer.
bool isDeliveredStatus(OrderStatus status) =>
    status == OrderStatus.delivered || status == OrderStatus.completed;

/// The buyer did not answer or did not finish the purchase: the order
/// expired before they checked out, they refused the package, or the
/// delivery failed. An order that expired after checkout waited for the
/// seller, so it is not the buyer's fault. A return after the delivery is not
/// one either: that order counts for nothing.
bool isBuyerFailure(Order order) => switch (order.status) {
  OrderStatus.expired => order.checkedOutAt == null,
  OrderStatus.refused || OrderStatus.deliveryFailed => true,
  OrderStatus.returning || OrderStatus.returned => order.deliveredAt == null,
  _ => false,
};

/// The points one order gives its buyer: +10 delivered, -10 failed, else 0.
int buyerPointsFor(Order order) {
  if (isDeliveredStatus(order.status)) return buyerDeliveredPoints;
  if (isBuyerFailure(order)) return buyerFailedPoints;
  return 0;
}

/// The seller's 0 to 10 figure from the average stars (0 stars is 0,
/// 5 stars is 10) and the admin's adjustments, with one decimal. Null when
/// there is no rating and no adjustment yet.
double? sellerPoints({required double? averageStars, int adjustment = 0}) {
  if (averageStars == null && adjustment == 0) return null;
  final raw = (averageStars ?? 0) * 2 + adjustment;
  final clamped = raw.clamp(0, sellerPointsMax).toDouble();
  return (clamped * 10).round() / 10;
}

/// `8.6`, or `-` when [points] is null.
String formatSellerPoints(double? points) =>
    points == null ? '-' : points.toStringAsFixed(1);

/// The ledger of a buyer: one line per order that moved the score, then the
/// admin's lines, newest first. Derived from the orders, so a status set
/// twice never counts twice and a reversed order drops out by itself.
List<ScoreEntry> buyerLedger({
  required String userId,
  required Iterable<Order> orders,
  required Iterable<ScoreEntry> adjustments,
}) => [
  for (final o in orders)
    if (o.buyerId == userId && buyerPointsFor(o) != 0)
      ScoreEntry(
        userId: userId,
        kind: ScoreKind.order,
        points: buyerPointsFor(o),
        createdAt: o.completedAt ?? o.deliveredAt ?? o.closedAt ?? o.createdAt,
        orderId: o.id,
      ),
  ...adjustments.where((e) => e.userId == userId),
]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

/// The ledger of a seller: +1 lines for completed orders, the stars of each
/// shown rating (as stars x 2), and the admin's lines, newest first.
List<ScoreEntry> sellerLedger({
  required String userId,
  required Iterable<Order> orders,
  required Iterable<Review> reviews,
  required Iterable<ScoreEntry> adjustments,
}) => [
  for (final o in orders)
    if (o.sellerId == userId && isDeliveredStatus(o.status))
      ScoreEntry(
        userId: userId,
        kind: ScoreKind.order,
        points: sellerOrderPoints,
        createdAt: o.completedAt ?? o.deliveredAt ?? o.createdAt,
        orderId: o.id,
        informational: true,
      ),
  for (final r in reviews)
    if (r.sellerId == userId && !r.hidden)
      ScoreEntry(
        userId: userId,
        kind: ScoreKind.rating,
        points: r.stars * 2,
        createdAt: r.createdAt,
        orderId: r.orderId,
        reviewId: r.id,
        informational: true,
      ),
  ...adjustments.where((e) => e.userId == userId),
]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

/// What counts in a ledger: everything that is not informational.
int ledgerTotal(Iterable<ScoreEntry> entries) =>
    entries.where((e) => !e.informational).fold(0, (s, e) => s + e.points);

/// Money in millimes of delivered orders, for the public money figures.
/// [totalOf] gives one order's total.
int deliveredMillimes(
  Iterable<Order> orders,
  int Function(Order order) totalOf,
) => orders
    .where((o) => isDeliveredStatus(o.status))
    .fold(0, (s, o) => s + totalOf(o));

/// Why a buyer reports a seller.
enum ReportReason { wrongProduct, abusive, neverDelivered, harassment, other }

/// A report is open until an admin looks at it.
enum ReportStatus { open, closed }

/// A buyer's report of a seller, sent to the admin (scope 18.7).
class SellerReport {
  const SellerReport({
    required this.id,
    required this.sellerId,
    required this.reporterId,
    required this.reason,
    required this.createdAt,
    this.note,
    this.status = ReportStatus.open,
  });

  final String id;
  final String sellerId;
  final String reporterId;
  final ReportReason reason;
  final DateTime createdAt;
  final String? note;
  final ReportStatus status;

  SellerReport copyWith({ReportStatus? status}) => SellerReport(
    id: id,
    sellerId: sellerId,
    reporterId: reporterId,
    reason: reason,
    createdAt: createdAt,
    note: note,
    status: status ?? this.status,
  );
}

/// The longest note a report or an admin reason may have.
const int maxScoreNoteLength = 300;

/// The public figures of one person's profile (scope 18.7).
class ProfileScore {
  const ProfileScore({
    required this.userId,
    required this.buyerScore,
    required this.moneyBoughtMillimes,
    required this.moneySoldMillimes,
    required this.sellerPoints,
    required this.ratingsCount,
    required this.averageStars,
    required this.isSeller,
    required this.closed,
    this.closedReason,
  });

  final String userId;

  /// Sum of the buyer's ledger.
  final int buyerScore;
  final int moneyBoughtMillimes;
  final int moneySoldMillimes;

  /// 0 to 10, or null with no rating yet.
  final double? sellerPoints;
  final int ratingsCount;
  final double? averageStars;

  /// Sells through an approved shop: only these can be reported or closed.
  final bool isSeller;
  final bool closed;
  final String? closedReason;
}
