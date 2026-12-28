import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/app_language.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/chat/data/fake_chat_repository.dart';
import 'package:souk_live/features/flash_sales/domain/flash_sale.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/presentation/face_mask_providers.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/live/presentation/live_video_view.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';

import '../support/pump_app.dart';

/// The seller's live fills the screen and the controls float over it (owner,
/// 28 Dec 2026).
void main() {
  final now = DateTime(2026, 12, 28, 20);
  late FakeBackend db;

  setUp(() {
    db = FakeBackend(latency: Duration.zero, clock: () => now);
    addTearDown(db.dispose);
    db.lives['l9'] = db.lives['l1']!.copyWith(
      id: 'l9',
      sellerId: 's1',
      title: 'Fripe s1 b titre twil barcha barcha barcha',
      productIds: const ['s1-1', 's1-2'],
      startedAt: now,
    );
    db.pinned['l9'] = 's1-1';
  });

  /// A small phone with a status bar and a navigation bar.
  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(360, 640),
    AppLanguage language = AppLanguage.tounsi,
  }) async {
    await pumpApp(
      tester,
      db,
      signInAsSeller: true,
      overrides: [
        savedLanguageProvider.overrideWithValue(language),
        faceMaskSupportedProvider.overrideWith((ref) => true),
        fakeBuyerSimulatorProvider.overrideWith((ref, _) => null),
      ],
    );
    tester.view
      ..physicalSize = size * 3
      ..padding = const FakeViewPadding(top: 72, bottom: 72);
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .go(AppRoutes.sellerLiveFor('l9'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  void expectFullScreen(WidgetTester tester, Size size) =>
      expect(tester.getRect(find.byType(LiveVideoView)), Offset.zero & size);

  const railKeys = [
    'openLiveShop',
    'tab-buyers',
    'tab-offers',
    'tab-audience',
    'toggleMic',
    'toggleCamera',
    'switchCamera',
    'toggleFaceMask',
  ];
  const otherKeys = [
    'sellerLiveBack',
    'viewerCount',
    'elapsed',
    'openLiveStats',
    'linkQuality',
    'endLive',
    'chatInput',
    'unpinItem',
    'nextProduct',
  ];

  for (final language in [AppLanguage.tounsi, AppLanguage.arabic]) {
    testWidgets('${language.name}: the video fills a small screen, every '
        'control is on it, none overlap', (tester) async {
      const size = Size(360, 640);
      await open(tester, language: language);
      expectFullScreen(tester, size);

      // hitTestable: really on screen, with nothing over it.
      for (final key in [...railKeys, ...otherKeys]) {
        expect(find.byKey(Key(key)).hitTestable(), findsOneWidget, reason: key);
      }
      final rail = [
        for (final key in railKeys) tester.getRect(find.byKey(Key(key))),
      ];
      for (final key in otherKeys) {
        final rect = tester.getRect(find.byKey(Key(key)));
        for (final button in rail) {
          expect(rect.overlaps(button), isFalse, reason: key);
        }
      }
      // The side column is on the end side.
      final atEnd = rail.first.center.dx > size.width / 2;
      expect(atEnd, language != AppLanguage.arabic);

      // The keyboard moves the comment box up; the video stays put.
      await tester.tap(find.byKey(const Key('chatInput')));
      tester.view.viewInsets = const FakeViewPadding(bottom: 900);
      await tester.pumpAndSettle();
      expectFullScreen(tester, size);
      expect(find.byKey(const Key('chatInput')).hitTestable(), findsOneWidget);
      expect(
        tester.getRect(find.byKey(const Key('chatInput'))).bottom,
        lessThanOrEqualTo(340),
      );
      expect(find.byKey(const Key('nextProduct')), findsNothing);
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('nextProduct')).hitTestable(),
        findsOneWidget,
      );
    });
  }

  testWidgets('the lists open over the video, which keeps its size', (
    tester,
  ) async {
    const size = Size(360, 640);
    await FakePurchaseRepository(db)
        .buyNow(purchaseId: 'p1', liveId: 'l9', itemId: 's1-1', buyerId: 'b1');
    await open(tester);
    final video = tester.element(find.byType(LiveVideoView));

    for (final (button, content) in [
      ('tab-buyers', 'pass-p1'),
      ('tab-offers', 'sellerOffersEmpty'),
      ('tab-audience', 'audiencePanel'),
    ]) {
      await tester.tap(find.byKey(Key(button)));
      await tester.pumpAndSettle();
      expect(find.byKey(Key(content)), findsOneWidget, reason: button);
      expectFullScreen(tester, size);
      final panel = tester.widget<Material>(
        find.byKey(const Key('sellerPanel')),
      );
      expect(panel.color!.a, lessThan(1));
      await tester.tap(find.byKey(const Key('closeSellerPanel')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sellerPanel')), findsNothing);
    }

    // The phone's back button closes the list, not the live.
    await tester.tap(find.byKey(const Key('tab-buyers')));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sellerPanel')), findsNothing);
    expect(find.byKey(const Key('endLive')), findsOneWidget);

    await tester.tap(find.byKey(const Key('openLiveShop')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('liveShopSearch')), findsOneWidget);
    expectFullScreen(tester, size);
    expect(tester.element(find.byType(LiveVideoView)), same(video));
  });

  testWidgets('auction and flash sale fit above the product', (tester) async {
    db.auctions['a1'] = Auction(
      id: 'a1',
      liveId: 'l9',
      itemId: 's1-1',
      sellerId: 's1',
      startPriceMillimes: 20000,
      minIncrementMillimes: 1000,
      mode: AuctionMode.standard,
      startedAt: now,
      endsAt: now.add(const Duration(seconds: 30)),
    );
    await open(tester, size: const Size(393, 852));
    final product = tester.getRect(find.byKey(const Key('sellerDock')));
    expect(
      tester.getRect(find.byKey(const Key('auctionPanel'))).bottom,
      lessThanOrEqualTo(product.top),
    );

    db.flashSales['f1'] = FlashSale(
      id: 'f1',
      liveId: 'l9',
      itemId: 's1-2',
      sellerId: 's1',
      kind: DiscountKind.percent,
      value: 20,
      regularPriceMillimes: 55000,
      salePriceMillimes: 44000,
      quantity: 2,
      startedAt: now,
      endsAt: now.add(const Duration(minutes: 1)),
    );
    db.notify();
    await tester.pumpAndSettle();
    // Now on a small phone.
    tester.view.physicalSize = const Size(360, 640) * 3;
    await tester.pumpAndSettle();
    // Both at once scroll in their own box; the stop button stays reachable.
    await tester.ensureVisible(find.byKey(const Key('flashSaleEnd')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('flashSaleEnd')).hitTestable(), findsOneWidget);
    expect(find.byKey(const Key('chatInput')).hitTestable(), findsOneWidget);
  });

  testWidgets('comments and sales do not rebuild the video', (tester) async {
    await open(tester);
    final before = tester.widget(find.byType(LiveVideoView));
    await FakeChatRepository(db).sendComment(
      messageId: 'c1',
      liveId: 'l9',
      authorId: 'b1',
      text: 'b9addech?',
    );
    await FakePurchaseRepository(db)
        .buyNow(purchaseId: 'p1', liveId: 'l9', itemId: 's1-1', buyerId: 'b1');
    db.lives['l9'] = db.lives['l9']!.copyWith(viewerCount: 99);
    db.notify();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('chat-c1')), findsOneWidget);
    // A parent rebuild would have made a new widget.
    expect(tester.widget(find.byType(LiveVideoView)), same(before));
  });

  testWidgets('after the live: chat, buyers, offers and audience stay', (
    tester,
  ) async {
    db.lives['l9'] = db.lives['l9']!.copyWith(status: LiveStatus.ended);
    await open(tester);
    expect(find.byKey(const Key('endLive')), findsNothing);
    expect(find.byKey(const Key('chatInput')), findsNothing);
    expect(find.byKey(const Key('toggleMic')), findsNothing);
    expect(find.byKey(const Key('chatFilter-all')), findsOneWidget);
    for (final key in ['tab-buyers', 'tab-offers', 'tab-audience']) {
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sellerPanel')), findsOneWidget);
      await tester.tap(find.byKey(const Key('closeSellerPanel')));
      await tester.pumpAndSettle();
    }
  });
}
