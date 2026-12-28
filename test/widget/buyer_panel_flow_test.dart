import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

import '../support/pump_app.dart';

Future<FakeBackend> _openLive(
  WidgetTester tester, {
  void Function(FakeBackend db)? setUp,
}) async {
  final db = FakeBackend(latency: Duration.zero);
  addTearDown(db.dispose);
  setUp?.call(db);
  await pumpApp(tester, db, signInAsSeller: false);
  await openLives(tester);
  await tester.tap(find.byKey(const Key('live-l1')));
  await tester.pumpAndSettle();
  return db;
}

Future<void> _done(WidgetTester tester) =>
    tester.pump(const Duration(seconds: 5));

void main() {
  testWidgets('fixed price with stock: offer and Buy Now, then my order', (
    tester,
  ) async {
    await _openLive(tester);
    expect(find.byKey(const Key('pinnedOffer')), findsOneWidget);
    expect(find.byKey(const Key('buyNow')), findsOneWidget);
    expect(find.byKey(const Key('buyNowPrivacyNote')), findsOneWidget);
    expect(find.byKey(const Key('liveMaxBid')), findsNothing);

    await tester.tap(find.byKey(const Key('buyNow')));
    await tester.pumpAndSettle();
    await closeBuyChat(tester);

    // Holding the unit: one button to the order, no second Buy.
    expect(find.byKey(const Key('finishOrder')), findsOneWidget);
    expect(find.byKey(const Key('buyNow')), findsNothing);
    expect(find.byKey(const Key('pinnedOffer')), findsNothing);
    await _done(tester);
  });

  testWidgets('fixed price, every unit held: join the line, no offer', (
    tester,
  ) async {
    await _openLive(
      tester,
      setUp: (db) => db.items['s2-1'] = db.items['s2-1']!.copyWith(stock: 0),
    );
    expect(find.byKey(const Key('joinLineHint')), findsOneWidget);
    expect(find.textContaining('Dkhol fel saf'), findsOneWidget);
    expect(find.byKey(const Key('pinnedOffer')), findsNothing);
    await _done(tester);
  });

  testWidgets('auction not started: a waiting pill, no Buy', (tester) async {
    await _openLive(
      tester,
      setUp: (db) => db.items['s2-1'] = db.items['s2-1']!.copyWith(
        sellingMethod: SellingMethod.auction,
      ),
    );
    expect(find.byKey(const Key('buyerAuctionSoon')), findsOneWidget);
    expect(find.byKey(const Key('buyNow')), findsNothing);
    expect(find.byKey(const Key('pinnedOffer')), findsNothing);
    await _done(tester);
  });

  testWidgets('auction with pre-bidding open: one pre-bid button', (
    tester,
  ) async {
    await _openLive(
      tester,
      setUp: (db) {
        db.items['s2-1'] = db.items['s2-1']!.copyWith(
          sellingMethod: SellingMethod.auction,
        );
        db.preBidding.add(('l1', 's2-1'));
      },
    );
    expect(find.byKey(const Key('pinnedPreBid')), findsOneWidget);
    expect(find.byKey(const Key('buyNow')), findsNothing);
    await _done(tester);
  });

  testWidgets('verified-only live: a pill instead of the buttons', (
    tester,
  ) async {
    await _openLive(
      tester,
      setUp: (db) =>
          db.lives['l1'] = db.lives['l1']!.copyWith(verifiedBuyersOnly: true),
    );
    expect(find.byKey(const Key('buyerVerifiedOnly')), findsOneWidget);
    expect(find.byKey(const Key('buyNow')), findsNothing);
    await _done(tester);
  });
}
