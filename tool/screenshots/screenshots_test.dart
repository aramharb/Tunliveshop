// Screenshots of the main screens in mock mode, for reviews of the look.
// Not part of the test suite (it lives outside test/). Run:
//   flutter test tool/screenshots/screenshots_test.dart --update-goldens
// The pictures land in tool/screenshots/out/ (ignored by git).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/auctions/data/fake_auction_repository.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/shop/domain/shop.dart';

import '../../test/support/pump_app.dart';

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final file = File(path);
    if (file.existsSync()) {
      loader.addFont(
        Future.value(ByteData.sublistView(file.readAsBytesSync())),
      );
    }
  }
  await loader.load();
}

Future<void> _loadFonts() async {
  const inter = '/usr/share/fonts/opentype/inter';
  const faces = [
    '$inter/Inter-Regular.otf',
    '$inter/Inter-Medium.otf',
    '$inter/Inter-SemiBold.otf',
    '$inter/Inter-Bold.otf',
  ];
  // Roboto: the Android text theme. FlutterTest: text with no family set
  // (button labels), which a phone draws in its own system font.
  await _loadFont('Roboto', faces);
  await _loadFont('FlutterTest', faces);
  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? '';
  await _loadFont('MaterialIcons', [
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
}

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('out/$name.png'),
  );
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('buyer screens', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db);
    await _shot(tester, '0-sign-in');
    await tester.tap(find.byKey(const Key('devLoginBuyer')));
    await _shot(tester, '1-home');
    await tester.tap(find.byKey(const Key('live-l1')));
    await _shot(tester, '2-live-room');
    await tester.tap(find.byKey(const Key('liveLeave')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('homeSearch')));
    await _shot(tester, '3-discover');
  });

  testWidgets('live room moments', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    // An auction running, with a giveaway slot filled (the slot is layout
    // only: giveaways themselves are not built).
    db.items['s2-4'] = db.items['s2-4']!.copyWith(
      sellingMethod: SellingMethod.auction,
      priceMillimes: 20000,
    );
    final auctions = FakeAuctionRepository(db);
    final started = await auctions.startAuction(
      callerId: 's2',
      liveId: 'l1',
      itemId: 's2-4',
      startPriceMillimes: 20000,
      minIncrementMillimes: 1000,
      duration: const Duration(seconds: 120),
      mode: AuctionMode.standard,
    );
    final auction = (started as Ok<Auction>).value;
    await auctions.placeBid(
      bidId: 'shot-bid',
      auctionId: auction.id,
      bidderId: 'b2',
      amountMillimes: 21000,
    );
    await pumpApp(
      tester,
      db,
      signInAsSeller: false,
      overrides: [
        liveGiveawayProvider('l1').overrideWith(
          (ref) => Stream.value((
            title: 'Giveaway',
            entries: 103,
            endsAt: DateTime.now().add(const Duration(minutes: 2, seconds: 10)),
            watchToWin: true,
          )),
        ),
      ],
    );
    await tester.tap(find.byKey(const Key('live-l1')));
    await _shot(tester, '6-live-auction');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('buy now and the winner overlay', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);
    await tester.tap(find.byKey(const Key('live-l1')));
    await tester.pumpAndSettle();
    await FakePurchaseRepository(db).buyNow(
      purchaseId: 'shot-buy',
      liveId: 'l1',
      itemId: 's2-1',
      buyerId: 'b2',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await _shot(tester, '7-live-winner');
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    db
      ..pinned['l1'] = 's2-2'
      ..notify();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('buyNow')));
    await _shot(tester, '8-buy-now-chat');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('buyer buttons per selling type', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    db.items['s2-1'] = db.items['s2-1']!.copyWith(stock: 0);
    for (final id in ['s2-3', 's2-4']) {
      db.items[id] = db.items[id]!.copyWith(
        sellingMethod: SellingMethod.auction,
        priceMillimes: 20000,
      );
    }
    db.preBidding.add(('l1', 's2-3'));
    await pumpApp(tester, db, signInAsSeller: false);
    await tester.tap(find.byKey(const Key('live-l1')));
    await tester.pumpAndSettle();

    Future<void> pin(String itemId, String name) async {
      db
        ..pinned['l1'] = itemId
        ..notify();
      await tester.pump(const Duration(seconds: 1));
      await _shot(tester, name);
    }

    await pin('s2-2', '18-btn-buy-now');
    await pin('s2-1', '19-btn-join-line');
    await pin('s2-3', '20-btn-pre-bid');
    await pin('s2-4', '21-btn-auction-soon');
    final auctions = FakeAuctionRepository(db);
    await auctions.startAuction(
      callerId: 's2',
      liveId: 'l1',
      itemId: 's2-4',
      startPriceMillimes: 20000,
      minIncrementMillimes: 1000,
      duration: const Duration(seconds: 120),
      mode: AuctionMode.standard,
    );
    await pin('s2-4', '22-btn-bidding');
    await pin('s2-2', '23-btn-buy-again');
    await tester.tap(find.byKey(const Key('buyNow')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('closeBuyChat')));
    await tester.pump(const Duration(seconds: 1));
    await _shot(tester, '23-btn-holding');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('account safety', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('accountSecurity')));
    await tester.tap(find.byKey(const Key('accountSecurity')));
    await _shot(tester, '9-account-security');
    await tester.tap(find.byKey(const Key('reportHacked')));
    await _shot(tester, '10-report-hacked');
    await tester.tap(find.byKey(const Key('reportHackedSend')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await _shot(tester, '11-account-frozen');
  });

  testWidgets('purchase chat', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: true);
    db.shops['s1'] = const Shop(sellerId: 's1', name: 'Dev Fripe');
    for (final (i, buyer) in ['b1', 'b2'].indexed) {
      final p = Purchase(
        id: 'p-shot-$i',
        liveId: 'l1',
        itemId: 's1-1',
        buyerId: buyer,
        sellerId: 's1',
        priceMillimes: 45000,
        position: i + 1,
        status: i == 0 ? PurchaseStatus.reserved : PurchaseStatus.backup,
        createdAt: db.clock(),
      );
      db.purchases[p.id] = p;
      notifyFakeBuyRequest(db, p);
    }
    db.notify();
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('notifications')));
    await _shot(tester, '12-buy-request');
  });

  testWidgets('buyer confirms and talks to the seller', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);
    await tester.tap(find.byKey(const Key('live-l1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('buyNow')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('closeBuyChat')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('liveWallet')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('goCheckout')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('confirmOrder')));
    await tester.tap(find.byKey(const Key('confirmOrder')));
    await _shot(tester, '13-order-sent');
    await tester.tap(find.byKey(const Key('talkToSeller')));
    await _shot(tester, '14-first-message');
  });

  testWidgets('seller screens', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: true);
    await _shot(tester, '4-seller-hub');
    await tester.tap(find.text('Go Live'));
    await _shot(tester, '5-go-live');
  });
}
