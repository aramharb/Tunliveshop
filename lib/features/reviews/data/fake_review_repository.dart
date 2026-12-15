import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/reviews/data/review_repository.dart';
import 'package:souk_live/features/reviews/domain/review.dart';

class FakeReviewRepository implements ReviewRepository {
  FakeReviewRepository(this._db);

  final FakeBackend _db;

  @override
  Stream<List<Review>> watchSellerReviews(String sellerId) => _db.watch(
    () =>
        _db.reviews.values
            .where((r) => r.sellerId == sellerId && !r.hidden)
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
  );

  @override
  Stream<ShopRating> watchShopRating(String sellerId) => _db.watch(
    () => shopRating(_db.reviews.values.where((r) => r.sellerId == sellerId)),
  );

  @override
  Stream<Review?> watchOrderReview(String orderId) => _db.watch(
    () => _db.reviews.values.where((r) => r.orderId == orderId).firstOrNull,
  );

  @override
  Future<Result<Review>> submitReview({
    required String id,
    required String buyerId,
    required String orderId,
    required ReviewDraft draft,
  }) async {
    await _db.delay();
    final existing = _db.reviews[id];
    if (existing != null) return Ok(existing);
    syncFakeOrders(_db);
    final order = _db.orders[orderId];
    if (order == null) return const Err(RuleFailure(RuleCode.notFound));
    if (order.buyerId != buyerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    if (!canReview(order, buyerId)) {
      return const Err(RuleFailure(RuleCode.wrongOrderStatus));
    }
    if (_db.reviews.values.any((r) => r.orderId == orderId)) {
      return const Err(RuleFailure(RuleCode.alreadyReviewed));
    }
    if (checkReview(draft) case final code?) return Err(RuleFailure(code));
    final body = draft.body.trim();
    final review = Review(
      id: id,
      orderId: orderId,
      sellerId: order.sellerId,
      buyerId: buyerId,
      stars: draft.stars,
      aspects: draft.aspects,
      body: body.isEmpty ? null : body,
      photoUrls: draft.photoUrls,
      createdAt: _db.clock(),
    );
    _db
      ..reviews[id] = review
      ..notifyUser(order.sellerId, NotificationKind.reviewReceived, {
        'review_id': id,
        'order_id': orderId,
        'seller_id': order.sellerId,
        'number': order.number,
        'stars': draft.stars,
      })
      ..notify();
    return Ok(review);
  }

  @override
  Future<Result<Review>> replyToReview({
    required String reviewId,
    required String sellerId,
    required String reply,
  }) async {
    await _db.delay();
    final review = _db.reviews[reviewId];
    if (review == null) return const Err(RuleFailure(RuleCode.notFound));
    if (review.sellerId != sellerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    final text = reply.trim();
    if (text.isEmpty || text.length > maxReviewLength) {
      return const Err(RuleFailure(RuleCode.invalidReview));
    }
    final next = review.copyWith(sellerReply: text, repliedAt: _db.clock());
    _db
      ..reviews[reviewId] = next
      ..notify();
    return Ok(next);
  }

  @override
  Future<Result<void>> reportReview({
    required String reviewId,
    required String reporterId,
    required String reason,
  }) async {
    await _db.delay();
    if (!_db.reviews.containsKey(reviewId)) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    final text = reason.trim();
    if (text.length < 3 || text.length > 500) {
      return const Err(RuleFailure(RuleCode.invalidReason));
    }
    _db.reports.add((
      reporterId: reporterId,
      targetType: 'review',
      targetId: reviewId,
      reason: text,
    ));
    _db.notify();
    return const Ok(null);
  }
}
