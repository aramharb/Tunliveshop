import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/coupons/domain/coupon.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/reviews/domain/review.dart';
import 'package:souk_live/features/score/data/score_repository.dart';
import 'package:souk_live/features/score/domain/score.dart';

/// What the buyer pays for one order: the reserved lines, less the coupon,
/// plus the delivery fee.
int fakeOrderTotal(FakeBackend db, Order order) {
  final subtotal = db.purchases.values
      .where(
        (p) => p.orderId == order.id && p.status == PurchaseStatus.reserved,
      )
      .fold(0, (s, p) => s + p.priceMillimes);
  return subtotal -
      couponDiscount(order.couponKind, order.couponValue, subtotal) +
      (order.deliveryFeeMillimes ?? 0);
}

/// The admin's point lines that belong to the seller side or the buyer side
/// of [userId]: a seller's go to the 0 to 10 figure, any other person's to
/// the buyer score.
Iterable<ScoreEntry> _adjustments(
  FakeBackend db,
  String userId, {
  required bool seller,
}) => (db.users[userId]?.isSeller ?? false) == seller
    ? db.scoreAdjustments.where((e) => e.userId == userId)
    : const [];

/// The buyer's ledger: delivered and failed orders, and the admin's lines.
List<ScoreEntry> fakeBuyerLedger(FakeBackend db, String userId) => buyerLedger(
  userId: userId,
  orders: db.orders.values,
  adjustments: _adjustments(db, userId, seller: false),
);

/// The seller's ledger: completed orders, ratings, and the admin's lines.
List<ScoreEntry> fakeSellerLedger(FakeBackend db, String userId) =>
    sellerLedger(
      userId: userId,
      orders: db.orders.values,
      reviews: db.reviews.values,
      adjustments: _adjustments(db, userId, seller: true),
    );

/// Both ledgers of one person, newest first, for the admin.
List<ScoreEntry> fakeFullLedger(FakeBackend db, String userId) =>
    [...fakeBuyerLedger(db, userId), ...fakeSellerLedger(db, userId)]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

/// The public figures of [userId]'s profile.
ProfileScore fakeProfileScore(FakeBackend db, String userId) {
  final rating = shopRating(
    db.reviews.values.where((r) => r.sellerId == userId),
  );
  final adjustment = ledgerTotal(_adjustments(db, userId, seller: true));
  final delivered = db.orders.values.where((o) => isDeliveredStatus(o.status));
  return ProfileScore(
    userId: userId,
    buyerScore: ledgerTotal(fakeBuyerLedger(db, userId)),
    moneyBoughtMillimes: deliveredMillimes(
      delivered.where((o) => o.buyerId == userId),
      (o) => fakeOrderTotal(db, o),
    ),
    moneySoldMillimes: deliveredMillimes(
      delivered.where((o) => o.sellerId == userId),
      (o) => fakeOrderTotal(db, o),
    ),
    sellerPoints: sellerPoints(
      averageStars: rating.average,
      adjustment: adjustment,
    ),
    ratingsCount: rating.count,
    averageStars: rating.average,
    isSeller: db.users[userId]?.isSeller ?? false,
    closed: fakeIsClosed(db, userId),
    closedReason: db.closedSellers[userId],
  );
}

/// A closed seller cannot go live, add products or take new orders. Their
/// open orders still go on (scope 18.7).
RuleCode? fakeClosedRefusal(FakeBackend db, String sellerId) =>
    fakeIsClosed(db, sellerId) ? RuleCode.sellerClosed : null;

bool fakeIsClosed(FakeBackend db, String sellerId) =>
    db.closedSellers.containsKey(sellerId);

bool _hasOpenReport(FakeBackend db, String reporterId, String sellerId) =>
    db.sellerReports.values.any(
      (r) =>
          r.reporterId == reporterId &&
          r.sellerId == sellerId &&
          r.status == ReportStatus.open,
    );

/// Mock-mode scores, money figures and seller reports.
class FakeScoreRepository implements ScoreRepository {
  FakeScoreRepository(this._db);

  final FakeBackend _db;

  @override
  Stream<ProfileScore> watchProfileScore(String userId) =>
      _db.watch(() => fakeProfileScore(_db, userId));

  @override
  Stream<bool> watchHasOpenReport({
    required String reporterId,
    required String sellerId,
  }) => _db.watch(() => _hasOpenReport(_db, reporterId, sellerId));

  @override
  Future<Result<SellerReport>> reportSeller({
    required String id,
    required String reporterId,
    required String sellerId,
    required ReportReason reason,
    String? note,
  }) async {
    await _db.delay();
    final existing = _db.sellerReports[id];
    if (existing != null) return Ok(existing);
    final seller = _db.users[sellerId];
    if (seller == null || !seller.isSeller) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    if (reporterId == sellerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    final text = note?.trim() ?? '';
    if (text.length > maxScoreNoteLength) {
      return const Err(RuleFailure(RuleCode.invalidReason));
    }
    if (_hasOpenReport(_db, reporterId, sellerId)) {
      return const Err(RuleFailure(RuleCode.alreadyReported));
    }
    final report = SellerReport(
      id: id,
      sellerId: sellerId,
      reporterId: reporterId,
      reason: reason,
      note: text.isEmpty ? null : text,
      createdAt: _db.clock(),
    );
    _db
      ..sellerReports[id] = report
      ..notify();
    return Ok(report);
  }
}
