import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/fake/fake_seed.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/reviews/data/fake_review_repository.dart';
import 'package:souk_live/features/reviews/domain/review.dart';
import 'package:souk_live/features/score/data/fake_score_repository.dart';
import 'package:souk_live/features/score/domain/score.dart';

import 'profile_test.dart' show failsWith;
import 'support/delivered_order.dart';

/// Scope 18.7: points, ledger, money figures and reports of sellers.
void main() {
  late FakeBackend db;
  late FakeScoreRepository repo;
  late DateTime now;

  setUp(() {
    now = DateTime(2026, 12, 31, 12);
    db = FakeBackend(latency: Duration.zero, clock: () => now);
    repo = FakeScoreRepository(db);
  });
  tearDown(() => db.dispose());

  Order order(
    OrderStatus status, {
    DateTime? checkedOutAt,
    DateTime? deliveredAt,
  }) => Order(
    id: 'o-$status',
    number: 1,
    liveId: null,
    sellerId: 's2',
    buyerId: 'b1',
    createdAt: now,
    status: status,
    checkedOutAt: checkedOutAt,
    deliveredAt: deliveredAt,
  );

  test('buyer points: +10 delivered, -10 failed by the buyer, else 0', () {
    for (final status in OrderStatus.values) {
      expect(buyerPointsFor(order(status)), switch (status) {
        OrderStatus.delivered || OrderStatus.completed => 10,
        OrderStatus.expired ||
        OrderStatus.refused ||
        OrderStatus.deliveryFailed ||
        OrderStatus.returning ||
        OrderStatus.returned => -10,
        _ => 0,
      }, reason: status.name);
    }
    // It expired waiting for the seller.
    expect(buyerPointsFor(order(OrderStatus.expired, checkedOutAt: now)), 0);
    // Sent back after the delivery, for example a wrong product.
    expect(buyerPointsFor(order(OrderStatus.returned, deliveredAt: now)), 0);
  });

  test('seller points: stars x 2, one decimal, 0 to 10, "-" without any', () {
    String shown(double? stars, [int adjustment = 0]) => formatSellerPoints(
      sellerPoints(averageStars: stars, adjustment: adjustment),
    );
    expect(shown(null), '-');
    expect(shown(0), '0.0');
    expect(shown(4.3), '8.6');
    expect(shown(4.33), '8.7');
    expect(shown(5), '10.0');
    expect(shown(4.3, -2), '6.6');
    expect(shown(4.3, 5), '10.0');
    expect(shown(1, -50), '0.0');
  });

  test('a delivered order: score, ledger, money, then the stars', () async {
    final before = fakeProfileScore(db, 'b1');
    expect(before.buyerScore, 0);
    expect(before.moneyBoughtMillimes, 0);

    final id = await deliveredOrder(db);
    // 55 DT and the delivery fee to Ariana.
    final fee = db.orders[id]!.deliveryFeeMillimes!;
    final buyer = await repo.watchProfileScore('b1').first;
    expect(buyer.buyerScore, 10);
    expect(buyer.moneyBoughtMillimes, 55000 + fee);
    expect(buyer.moneySoldMillimes, 0);
    expect(buyer.isSeller, isFalse);
    var seller = await repo.watchProfileScore('s2').first;
    expect(seller.moneySoldMillimes, 55000 + fee);
    expect(seller.moneyBoughtMillimes, 0);
    expect(seller.sellerPoints, isNull);
    expect(seller.isSeller, isTrue);
    final line = fakeSellerLedger(db, 's2').single;
    expect((line.points, line.informational), (1, true));

    final reviews = FakeReviewRepository(db);
    Future<Result<Review>> rate(String reviewId) => reviews.submitReview(
      id: reviewId,
      buyerId: 'b1',
      orderId: id,
      draft: const ReviewDraft(stars: 4),
    );
    expect(await rate('r1'), isA<Ok<Review>>());
    expect(await rate('r2'), failsWith(RuleCode.alreadyReviewed));
    seller = await repo.watchProfileScore('s2').first;
    expect(seller.sellerPoints, 8);
    expect(fakeSellerLedger(db, 's2').map((e) => e.kind).toSet(), {
      ScoreKind.order,
      ScoreKind.rating,
    });

    // Sent back: neither points nor money any more.
    db.orders[id] = db.orders[id]!.copyWith(status: OrderStatus.returning);
    final after = fakeProfileScore(db, 'b1');
    expect((after.buyerScore, after.moneyBoughtMillimes), (0, 0));
  });

  test('money counts delivered orders only; the score can go negative', () {
    for (final (i, status) in [
      OrderStatus.confirmed,
      OrderStatus.shipped,
      OrderStatus.refused,
      OrderStatus.deliveryFailed,
    ].indexed) {
      db.orders['o$i'] = order(status).copyWith(id: 'o$i');
    }
    db.scoreAdjustments.addAll([
      for (final (user, points) in [('b1', -3), ('s2', 2)])
        ScoreEntry(
          userId: user,
          kind: ScoreKind.adminAdjustment,
          points: points,
          createdAt: now,
          reason: 'test',
        ),
    ]);
    final buyer = fakeProfileScore(db, 'b1');
    expect(buyer.buyerScore, -23);
    expect(buyer.moneyBoughtMillimes, 0);
    expect(fakeProfileScore(db, 's2').sellerPoints, 2);
    expect(fakeProfileScore(db, 's2').buyerScore, 0);
    expect(fakeFullLedger(db, 'b1'), hasLength(3));
  });

  test('report a seller: fixed reason, one open report, retry safe', () async {
    Future<Result<SellerReport>> report(
      String id, {
      String by = 'b1',
      String on = 's2',
      String? note,
    }) => repo.reportSeller(
      id: id,
      reporterId: by,
      sellerId: on,
      reason: ReportReason.wrongProduct,
      note: note,
    );
    expect(await report('r0', by: 's2'), failsWith(RuleCode.notOwner));
    expect(await report('r0', on: 'b2'), failsWith(RuleCode.notFound));
    expect(
      await report('r0', note: 'x' * 301),
      failsWith(RuleCode.invalidReason),
    );
    expect(await report('r1', note: '  '), isA<Ok<SellerReport>>());
    expect(db.sellerReports['r1']!.note, isNull);
    expect(await report('r1'), isA<Ok<SellerReport>>());
    expect(await report('r2'), failsWith(RuleCode.alreadyReported));
    expect(
      await repo.watchHasOpenReport(reporterId: 'b1', sellerId: 's2').first,
      isTrue,
    );
    // Another seller, or another buyer, is another report.
    expect(await report('r3', on: 's3'), isA<Ok<SellerReport>>());
    expect(await report('r4', by: 'b2'), isA<Ok<SellerReport>>());

    db.sellerReports['r1'] = db.sellerReports['r1']!.copyWith(
      status: ReportStatus.closed,
    );
    expect(await report('r5'), isA<Ok<SellerReport>>());
    expect(db.sellerReports, hasLength(4));
  });

  test('the examples of the mock app: an admin, and only when asked', () {
    expect(db.users.values.where((u) => u.isAdmin), isEmpty);
    final demo = FakeBackend(clock: () => now, adminDemo: true);
    addTearDown(demo.dispose);
    expect(demo.users[FakeIds.devAdmin]!.isAdmin, isTrue);
    expect(fakeProfileScore(demo, 's2').sellerPoints, 9);
    expect(fakeProfileScore(demo, 'b2').buyerScore, 20);
    expect(fakeProfileScore(demo, 'b3').buyerScore, 0);
    expect(fakeProfileScore(demo, 'b4').buyerScore, -15);
    expect(fakeProfileScore(demo, 's7').closed, isTrue);
  });
}
