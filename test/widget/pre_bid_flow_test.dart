import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/env/app_env.dart';
import 'package:souk_live/core/env/env_providers.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/auctions/data/fake_auction_repository.dart';
import 'package:souk_live/features/live/presentation/live_shop_sheet.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/aeb_fallback_localizations.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

import '../support/pump_app.dart';

/// P4-02: the seller opens pre-bidding, a buyer pre-bids from the live
/// shop, the seller sees the count and the pre-bid opens the auction.
void main() {
  testWidgets('pre-bid from the shop opens the auction', (tester) async {
    final now = DateTime(2026, 12, 18, 20);
    final db = FakeBackend(latency: Duration.zero, clock: () => now);
    addTearDown(db.dispose);
    db.items['s2-4'] = db.items['s2-4']!.copyWith(
      sellingMethod: SellingMethod.auction,
      priceMillimes: 20000,
    );
    db.lives['l1'] = db.lives['l1']!.copyWith(productIds: ['s2-1', 's2-4']);

    // The seller turns pre-bidding on from the live shop.
    db.currentUserId = 's2';
    Future<void> sellerShop() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appEnvProvider.overrideWithValue(const AppEnv(mode: AppMode.mock)),
            fakeBackendProvider.overrideWithValue(db),
          ],
          child: const MaterialApp(
            locale: Locale('aeb'),
            localizationsDelegates: aebLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: LiveShopSheet(liveId: 'l1', asSeller: true)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tab-auction')));
      await tester.pumpAndSettle();
    }

    await sellerShop();
    await tester.tap(find.byKey(const Key('preBidding-s2-4')));
    await tester.pumpAndSettle();
    expect(db.preBidding, contains(('l1', 's2-4')));

    // A buyer pre-bids from the live shop.
    db.currentUserId = null;
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, db, signInAsSeller: false);
    await openLives(tester);
    await tester.tap(find.byKey(const Key('live-l1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('openLiveShop')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tab-auction')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('preBid-s2-4')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('autoBidMax')), '30');
    await tester.tap(find.byKey(const Key('autoBidSave')));
    await tester.pumpAndSettle();
    expect(db.preBids[('l1', 's2-4', 'b1')]?.maxMillimes, 30000);
    expect(
      find.textContaining('Mozeyda 9bal: 7atta 30.000 DT'),
      findsOneWidget,
    );

    // The seller sees how many pre-bid, never how much.
    db.currentUserId = 's2';
    await sellerShop();
    expect(find.textContaining('1 mzeydin'), findsOneWidget);
    expect(find.textContaining('30.000'), findsNothing);

    // The auction starts: the pre-bid is the opening bid.
    final started = await FakeAuctionRepository(db).startAuction(
      callerId: 's2',
      liveId: 'l1',
      itemId: 's2-4',
      startPriceMillimes: 20000,
      minIncrementMillimes: 1000,
      duration: const Duration(seconds: 60),
      mode: AuctionMode.standard,
    );
    expect(started, isA<Ok<Auction>>());
    final auction = db.auctions.values.single;
    expect(auction.highestBidderId, 'b1');
    expect(auction.highestBidMillimes, 20000);
    expect(db.preBids, isEmpty);
  });
}
