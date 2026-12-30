import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/reviews/domain/review.dart';

import '../support/delivered_order.dart';
import '../support/pump_app.dart';

/// P3-05: after delivery the buyer rates the order; the shop shows the
/// average and the review, which another buyer can report.
void main() {
  testWidgets('rate a delivered order, see it on the shop', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    final id = await deliveredOrder(db);
    await pumpApp(tester, db, signInAsSeller: false, nearBuyer: false);

    await tester.tap(find.text('Commandes'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('myOrder-$id')));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('writeReview')));
    await tester.tap(find.byKey(const Key('writeReview')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<FilledButton>(find.byKey(const Key('reviewSend'))).enabled,
      isFalse,
    );
    await tester.tap(find.byKey(const Key('stars-4')));
    await tester.tap(find.byKey(const Key('aspect-packaging-5')));
    await tester.enterText(find.byKey(const Key('reviewBody')), 'Behi barcha');
    await tester.pump();
    await scrollTo(tester, find.byKey(const Key('reviewSend')));
    await tester.tap(find.byKey(const Key('reviewSend')));
    await tester.pumpAndSettle();

    final review = db.reviews.values.single;
    expect(review.stars, 4);
    expect(review.aspects, {ReviewAspect.packaging: 5});
    expect(find.byKey(const Key('writeReview')), findsNothing);
    await scrollTo(tester, find.byKey(Key('review-${review.id}')));
    expect(find.text('Behi barcha'), findsOneWidget);

    // The shop page shows the average and the review.
    db.reviews[review.id] = review.copyWith(sellerReply: 'Ya3tik sa77a');
    db.notify();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lawwej'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('live-l1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('openShop')));
    await tester.pumpAndSettle();
    expect(find.text('4.0 (1 avis)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('shopTabAbout')));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(Key('reviewReply-${review.id}')));
    expect(find.text('Jweb el vendeur: Ya3tik sa77a'), findsOneWidget);
    // The buyer who wrote it cannot report their own review.
    expect(find.byKey(Key('reportReview-${review.id}')), findsNothing);
  });
}
