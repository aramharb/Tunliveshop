import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/features/reviews/domain/review.dart';

part 'review_providers.g.dart';

@riverpod
Stream<List<Review>> sellerReviews(Ref ref, String sellerId) =>
    ref.watch(reviewRepositoryProvider).watchSellerReviews(sellerId);

@riverpod
Stream<ShopRating> shopRatingOf(Ref ref, String sellerId) =>
    ref.watch(reviewRepositoryProvider).watchShopRating(sellerId);

@riverpod
Stream<Review?> orderReview(Ref ref, String orderId) =>
    ref.watch(reviewRepositoryProvider).watchOrderReview(orderId);
