import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/orders/domain/order.dart';

part 'review.freezed.dart';

/// At most this many photos and characters in a review (P3-05).
const int maxReviewPhotos = 3;
const int maxReviewLength = 1000;

/// The detail marks a buyer may add to the overall stars (scope 3.12).
enum ReviewAspect { quality, communication, packaging, accuracy }

/// A buyer's review of one delivered order, and the seller's answer.
@freezed
abstract class Review with _$Review {
  const factory Review({
    required String id,
    required String orderId,
    required String sellerId,
    required String buyerId,
    required int stars,
    required DateTime createdAt,
    @Default(<ReviewAspect, int>{}) Map<ReviewAspect, int> aspects,
    String? body,
    @Default(<String>[]) List<String> photoUrls,
    String? sellerReply,
    DateTime? repliedAt,

    /// Hidden by the owner after a report; only its buyer still sees it.
    @Default(false) bool hidden,
  }) = _Review;
}

/// What the buyer fills in.
@freezed
abstract class ReviewDraft with _$ReviewDraft {
  const factory ReviewDraft({
    @Default(0) int stars,
    @Default(<ReviewAspect, int>{}) Map<ReviewAspect, int> aspects,
    @Default('') String body,
    @Default(<String>[]) List<String> photoUrls,
  }) = _ReviewDraft;
}

/// Null when the draft can be sent, otherwise why not.
RuleCode? checkReview(ReviewDraft d) {
  bool mark(int v) => v >= 1 && v <= 5;
  if (!mark(d.stars) ||
      !d.aspects.values.every(mark) ||
      d.body.trim().length > maxReviewLength ||
      d.photoUrls.length > maxReviewPhotos) {
    return RuleCode.invalidReview;
  }
  return null;
}

/// Only the buyer reviews, and only once the order was delivered.
bool canReview(Order order, String userId) =>
    order.buyerId == userId &&
    (order.status == OrderStatus.delivered ||
        order.status == OrderStatus.completed);

/// The shop's average of shown reviews; [average] is null with no review.
typedef ShopRating = ({double? average, int count});

ShopRating shopRating(Iterable<Review> reviews) {
  final shown = reviews.where((r) => !r.hidden).toList();
  if (shown.isEmpty) return (average: null, count: 0);
  final sum = shown.fold<int>(0, (s, r) => s + r.stars);
  return (
    average: (sum / shown.length * 100).round() / 100,
    count: shown.length,
  );
}
