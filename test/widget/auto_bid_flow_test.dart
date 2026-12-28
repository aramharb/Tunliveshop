import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/auctions/data/fake_auction_repository.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

import '../support/pump_app.dart';

/// P4-01: a buyer sets an automatic bid, it answers another bidder, then
/// the buyer stops it.
void main() {
  testWidgets('buyer sets and stops an automatic bid', (tester) async {
    final now = DateTime(2026, 12, 18, 20);
    final db = FakeBackend(latency: Duration.zero, clock: () => now);
    addTearDown(db.dispose);
    db.items['s2-4'] = db.items['s2-4']!.copyWith(
      sellingMethod: SellingMethod.auction,
      priceMillimes: 20000,
    );
    db.auctions['a1'] = Auction(
      id: 'a1',
      liveId: 'l1',
      itemId: 's2-4',
      sellerId: 's2',
      startPriceMillimes: 20000,
      minIncrementMillimes: 1000,
      mode: AuctionMode.standard,
      startedAt: now,
      endsAt: now.add(const Duration(seconds: 30)),
    );
    db.pinned['l1'] = 's2-4';

    await pumpApp(tester, db, signInAsSeller: false);
    await openLives(tester);
    await tester.tap(find.byKey(const Key('live-l1')));
    await tester.pumpAndSettle();
    // "Maximum" opens my own bid and the automatic bid.
    await tester.tap(find.byKey(const Key('liveMaxBid')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autoBidOpen')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('autoBidMax')), '30');
    await tester.tap(find.byKey(const Key('autoBidSave')));
    await tester.pumpAndSettle();
    expect(db.auctions['a1']!.highestBidderId, 'b1');
    expect(db.auctions['a1']!.highestBidMillimes, 20000);
    expect(find.text('Auto 7atta 30.000 DT'), findsOneWidget);

    // Another buyer bids from their phone: the automatic bid answers.
    await FakeAuctionRepository(db).placeBid(
      bidId: 'x',
      auctionId: 'a1',
      bidderId: 'b2',
      amountMillimes: 24000,
    );
    await tester.pump();
    expect(db.auctions['a1']!.highestBidderId, 'b1');
    expect(db.auctions['a1']!.highestBidMillimes, 25000);

    await tester.tap(find.byKey(const Key('liveMaxBid')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autoBidCancel')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('autoBidMine')), findsNothing);
    expect(db.autoBids, isEmpty);
  });
}
