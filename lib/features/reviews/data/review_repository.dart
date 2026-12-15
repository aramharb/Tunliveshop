import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/reviews/domain/review.dart';

/// Reviews of sellers (P3-05).
abstract interface class ReviewRepository {
  /// Shown reviews of a shop, newest first.
  Stream<List<Review>> watchSellerReviews(String sellerId);

  /// The shop's average and count (`shops.rating_avg`, `rating_count`).
  Stream<ShopRating> watchShopRating(String sellerId);

  /// The review of one order, if its buyer wrote one.
  Stream<Review?> watchOrderReview(String orderId);

  /// Idempotent on [id]. Refused unless [buyerId] bought the order and it
  /// was delivered, and only once per order.
  Future<Result<Review>> submitReview({
    required String id,
    required String buyerId,
    required String orderId,
    required ReviewDraft draft,
  });

  /// The seller's answer; a new one replaces the old.
  Future<Result<Review>> replyToReview({
    required String reviewId,
    required String sellerId,
    required String reply,
  });

  /// Sends a review to the owner's report list (3 to 500 characters).
  Future<Result<void>> reportReview({
    required String reviewId,
    required String reporterId,
    required String reason,
  });
}
