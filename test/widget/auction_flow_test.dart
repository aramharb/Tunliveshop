import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('buyer bids, the countdown ends, the winner is reserved', (
    tester,
  ) async {
    var now = DateTime(2026, 12, 15, 20);
    final db = FakeBackend(latency: Duration.zero, clock: () => now);
    addTearDown(db.dispose);
    db.items['s2-4'] = db.items['s2-4']!.copyWith(
      sellingMethod: SellingMethod.auction,
      priceMillimes: 20000,
    );
    // The seller (s2) started an auction in seed live l1.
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
    expect(find.byKey(const Key('auctionPanel')), findsOneWidget);
    expect(find.textContaining('el bidaya b 20.000 DT'), findsOneWidget);

    await tester.tap(find.byKey(const Key('bidMin')));
    await tester.pumpAndSettle();
    expect(db.auctions['a1']!.highestBidderId, 'b1');
    expect(find.textContaining('Enti akther wahed!'), findsOneWidget);

    // Someone else outbids with a custom amount... from another phone.
    db.auctions['a1'] = db.auctions['a1']!.copyWith(
      highestBidMillimes: 22000,
      highestBidderId: 'b2',
      bidderCount: 2,
    );
    db.notify();
    await tester.pump();
    await tester.tap(find.byKey(const Key('liveMaxBid')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('bidCustom')), '25');
    await tester.tap(find.byKey(const Key('bidSend')));
    await tester.pumpAndSettle();
    expect(db.auctions['a1']!.highestBidMillimes, 25000);

    // Time runs out; the panel asks the server to close it.
    now = now.add(const Duration(seconds: 31));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(db.auctions['a1']!.status, AuctionStatus.sold);
    final win = db.purchases.values.single;
    expect(win.buyerId, 'b1');
    expect(win.priceMillimes, 25000);
    expect(win.status, PurchaseStatus.reserved);
    expect(find.textContaining('Mabrouk! Rba7t'), findsOneWidget);
  });

  testWidgets('seller starts an auction from the live shop', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    db.items['s1-4'] = db.items['s1-4']!.copyWith(
      sellingMethod: SellingMethod.auction,
    );
    await pumpApp(tester, db, signInAsSeller: true);
    await tester.tap(find.text('Go Live'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('newLive')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('newLiveTitle')), 'Mzed');
    await scrollTo(tester, find.byKey(const Key('newLiveCreate')));
    await tester.tap(find.byKey(const Key('newLiveCreate')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('goLive')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('openLiveShop')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tab-auction')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('startAuction-s1-4')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('auctionDuration-60')));
    await tester.tap(find.text('wa9t fixe'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('auctionGo')));
    await tester.pumpAndSettle();

    final a = db.auctions.values.single;
    expect(a.mode, AuctionMode.suddenDeath);
    expect(a.endsAt.difference(a.startedAt), const Duration(seconds: 60));
    expect(db.pinned[a.liveId], 's1-4');

    await tester.tapAt(const Offset(180, 60));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('auctionPanel')), findsOneWidget);
    await tester.tap(find.byKey(const Key('endLive')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmEndLive')));
    await tester.pumpAndSettle();
  });
}
