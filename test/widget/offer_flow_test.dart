import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/offers/data/fake_offer_repository.dart';
import 'package:souk_live/features/offers/domain/price_offer.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';

import '../support/pump_app.dart';

/// P3-07: a buyer offers a price from the live shop and accepts the
/// seller's counter; the seller answers from the Offres panel.
void main() {
  testWidgets('buyer offers, then accepts the counter', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);
    await openLives(tester);
    await tester.tap(find.byKey(const Key('live-l1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('openLiveShop')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('offer-s2-2')),
      200,
      scrollable: find.descendant(
        of: find.byKey(const Key('shopList-buyNow')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(find.byKey(const Key('offer-s2-2')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('offerAmount')), '20');
    await tester.tap(find.byKey(const Key('offerSend')));
    await tester.pump();
    expect(db.offers, isEmpty);
    await tester.enterText(find.byKey(const Key('offerAmount')), '40');
    await tester.tap(find.byKey(const Key('offerSend')));
    await tester.pumpAndSettle();
    final offer = db.offers.values.single;
    expect(offer.amountMillimes, 40000);
    expect(offer.itemId, 's2-2');

    await tester.tapAt(const Offset(180, 60));
    await tester.pumpAndSettle();
    expect(find.byKey(Key('offerWithdraw-${offer.id}')), findsOneWidget);

    await FakeOfferRepository(db).answer(
      offerId: offer.id,
      callerId: 's2',
      answer: OfferAnswer.counter,
      counterMillimes: 48000,
    );
    await tester.pumpAndSettle();
    expect(find.text('El baye3 y9ollek 48.000 DT'), findsOneWidget);
    await tester.ensureVisible(find.byKey(Key('offerAccept-${offer.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('offerAccept-${offer.id}')));
    await tester.pumpAndSettle();
    final held = db.purchases.values.single;
    expect(held.priceMillimes, 48000);
    expect(held.status, PurchaseStatus.reserved);
    expect(find.byKey(const Key('buyerOffers')), findsNothing);
  });

  testWidgets('seller counters an offer from the Offres panel', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: true);
    await tester.tap(find.text('Go Live'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('newLive')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('newLiveTitle')), 'Soldes');
    await scrollTo(tester, find.byKey(const Key('newLiveCreate')));
    await tester.tap(find.byKey(const Key('newLiveCreate')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('goLive')));
    await tester.pumpAndSettle();

    final liveId = db.lives.values.firstWhere((l) => l.sellerId == 's1').id;
    // Robe a7mar (s1-1): 45 DT.
    await FakeOfferRepository(db).make(
      offerId: 'o1',
      buyerId: 'b1',
      liveId: liveId,
      itemId: 's1-1',
      amountMillimes: 30000,
    );
    await tester.pumpAndSettle();
    // The count of waiting offers is on the button, over the video.
    Finder waiting(String count) => find.descendant(
      of: find.byKey(const Key('tab-offers')),
      matching: find.text(count),
    );
    expect(waiting('1'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tab-offers')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sellerOffer-o1')), findsOneWidget);

    await tester.tap(find.byKey(const Key('offerCounter-o1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('counterAmount')), '45');
    await tester.tap(find.byKey(const Key('counterSend')));
    await tester.pump();
    expect(db.offers['o1']!.status, OfferStatus.pending);
    await tester.enterText(find.byKey(const Key('counterAmount')), '38');
    await tester.tap(find.byKey(const Key('counterSend')));
    await tester.pumpAndSettle();
    expect(db.offers['o1']!.status, OfferStatus.countered);
    expect(db.offers['o1']!.counterMillimes, 38000);
    expect(waiting('1'), findsNothing);
    expect(find.byKey(const Key('offerCounter-o1')), findsNothing);
  });
}
