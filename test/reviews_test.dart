import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/reviews/data/fake_review_repository.dart';
import 'package:souk_live/features/reviews/domain/review.dart';

import 'profile_test.dart' show failsWith;
import 'support/delivered_order.dart';

/// P3-05: review only after delivery, once, by the buyer; the seller answers.
void main() {
  late FakeBackend db;
  late FakeReviewRepository repo;

  setUp(() {
    db = FakeBackend(latency: Duration.zero);
    repo = FakeReviewRepository(db);
  });
  tearDown(() => db.dispose());

  test('checkReview and canReview', () {
    expect(checkReview(const ReviewDraft()), RuleCode.invalidReview);
    expect(checkReview(const ReviewDraft(stars: 4)), isNull);
    expect(
      checkReview(
        const ReviewDraft(stars: 4, aspects: {ReviewAspect.packaging: 6}),
      ),
      RuleCode.invalidReview,
    );
    expect(
      checkReview(ReviewDraft(stars: 4, body: 'x' * 1001)),
      RuleCode.invalidReview,
    );
    expect(
      checkReview(const ReviewDraft(stars: 4, photoUrls: ['a', 'b', 'c', 'd'])),
      RuleCode.invalidReview,
    );
    final o = Order(
      id: 'o',
      number: 1,
      liveId: 'l',
      sellerId: 's',
      buyerId: 'b',
      createdAt: DateTime(2026),
    );
    expect(canReview(o.copyWith(status: OrderStatus.shipped), 'b'), isFalse);
    expect(canReview(o.copyWith(status: OrderStatus.delivered), 'b'), isTrue);
    expect(canReview(o.copyWith(status: OrderStatus.completed), 's'), isFalse);
  });

  test('shop rating leaves hidden reviews out', () {
    Review r(int stars, {bool hidden = false}) => Review(
      id: '$stars$hidden',
      orderId: 'o',
      sellerId: 's',
      buyerId: 'b',
      stars: stars,
      createdAt: DateTime(2026),
      hidden: hidden,
    );
    expect(shopRating([]), (average: null, count: 0));
    expect(shopRating([r(5), r(4), r(4), r(1, hidden: true)]), (
      average: 4.33,
      count: 3,
    ));
  });

  test('only the buyer of a delivered order, once', () async {
    final id = await deliveredOrder(db);
    const draft = ReviewDraft(
      stars: 5,
      aspects: {ReviewAspect.quality: 4},
      body: '  Behi  ',
    );
    expect(
      await repo.submitReview(
        id: 'r0',
        buyerId: 'b2',
        orderId: id,
        draft: draft,
      ),
      failsWith(RuleCode.notOwner),
    );
    final ok = await repo.submitReview(
      id: 'r1',
      buyerId: 'b1',
      orderId: id,
      draft: draft,
    );
    expect((ok as Ok<Review>).value.body, 'Behi');
    expect(
      await repo.submitReview(
        id: 'r2',
        buyerId: 'b1',
        orderId: id,
        draft: draft,
      ),
      failsWith(RuleCode.alreadyReviewed),
    );
    expect(await repo.watchShopRating('s2').first, (average: 5.0, count: 1));
    final told = db.notifications.singleWhere(
      (n) => n.kind == NotificationKind.reviewReceived,
    );
    expect((told.userId, told.data['stars']), ('s2', 5));

    expect(
      await repo.replyToReview(reviewId: 'r1', sellerId: 's1', reply: 'x'),
      failsWith(RuleCode.notOwner),
    );
    await repo.replyToReview(reviewId: 'r1', sellerId: 's2', reply: ' Merci ');
    expect(db.reviews['r1']!.sellerReply, 'Merci');

    expect(
      await repo.reportReview(reviewId: 'r1', reporterId: 'b2', reason: 'x'),
      failsWith(RuleCode.invalidReason),
    );
    await repo.reportReview(reviewId: 'r1', reporterId: 'b2', reason: 'Kdheb');
    expect(db.reports.single.targetType, 'review');
  });

  test('not before delivery', () async {
    db.orders['o9'] = Order(
      id: 'o9',
      number: 9,
      liveId: 'l1',
      sellerId: 's2',
      buyerId: 'b1',
      createdAt: DateTime(2026),
      status: OrderStatus.shipped,
    );
    expect(
      await repo.submitReview(
        id: 'r',
        buyerId: 'b1',
        orderId: 'o9',
        draft: const ReviewDraft(stars: 3),
      ),
      failsWith(RuleCode.wrongOrderStatus),
    );
  });
}
