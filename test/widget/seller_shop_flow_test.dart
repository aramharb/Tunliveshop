import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/app_language.dart';
import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/discovery/presentation/product_photo.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/offers/domain/price_offer.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/reviews/domain/review.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/shop/presentation/shop_edit_screen.dart';

import '../support/pump_app.dart';
import '../support/recording_feed.dart';

Finder _key(String key) => find.byKey(Key(key));

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(_key(key));
  await tester.pumpAndSettle();
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

/// P4-16: the shop page shows products like Accueil; the product page has
/// the tags, the place, the delivery price and the two buttons.
void main() {
  late FakeBackend db;
  late RecordingFeed feed;

  setUp(() {
    db = FakeBackend(latency: Duration.zero);
    feed = RecordingFeed(db);
  });
  tearDown(() => db.dispose());

  Future<void> open(WidgetTester tester, String route) async {
    // Not awaited: push completes when the page is left.
    // ignore: discarded_futures
    GoRouter.of(tester.element(find.byType(Scaffold).first)).push<void>(route);
    await tester.pumpAndSettle();
  }

  Future<void> start(
    WidgetTester tester,
    String route, {
    bool asSeller = false,
    List<Override> overrides = const [],
  }) async {
    await pumpApp(
      tester,
      db,
      signInAsSeller: asSeller,
      overrides: [
        productFeedRepositoryProvider.overrideWithValue(feed),
        ...overrides,
      ],
    );
    feed.queries.clear();
    await open(tester, route);
  }

  /// The page itself, not the line of figures that scrolls sideways.
  Finder shopList() => find
      .descendant(of: _key('shopPage'), matching: find.byType(Scrollable))
      .first;

  /// 30 products for s2: 20 on the first page.
  void thirtyProducts() {
    final base = db.items['s2-1']!;
    for (var i = 10; i < 36; i++) {
      db.items['x$i'] = base.copyWith(id: 'x$i', code: i, title: 'Sbadri $i');
      db.itemCreatedAt['x$i'] = db.clock();
    }
  }

  group('shop page', () {
    testWidgets('30 products, one ticket per row: more on scroll, only of '
        'this seller', (tester) async {
      thirtyProducts();
      await start(tester, AppRoutes.shopFor('s2'));
      final first = tester.getRect(_key('product-x35'));
      // The whole width of the page, one under the other.
      expect(first.width, 360);
      await tester.drag(shopList(), Offset(0, -first.height));
      await tester.pumpAndSettle();
      final a = tester.getRect(_key('product-x35'));
      final b = tester.getRect(_key('product-x34'));
      expect(b.left, a.left);
      expect(b.top, greaterThanOrEqualTo(a.bottom));
      expect(
        find.descendant(of: _key('product-x35'), matching: find.text('#035')),
        findsOneWidget,
      );
      // High on the page, even with the wide letters of the test font.
      expect(first.top, lessThan(600));
      expect(feed.queries, hasLength(1));
      expect(find.text('120 DT'), findsWidgets);

      await tester.scrollUntilVisible(
        _key('product-s2-4'),
        400,
        scrollable: shopList(),
      );
      await tester.pumpAndSettle();
      expect(feed.queries, hasLength(2));
      expect({for (final q in feed.queries) q.$1.sellerId}, {'s2'});

      // The tabs stay; the other one starts from its top, and asks nothing.
      await tester.tap(_key('shopTabAbout'));
      await tester.pumpAndSettle();
      expect(_key('shopDescription').hitTestable(), findsOneWidget);
      expect(feed.queries, hasLength(2));
      await tester.tap(_key('shopTabProducts'));
      await tester.pumpAndSettle();
      expect(_key('product-x35').hitTestable(), findsOneWidget);
    });

    testWidgets('an auction shows a starting price; hidden products do not '
        'show; a tap opens the product', (tester) async {
      db.items['s2-1'] = db.items['s2-1']!.copyWith(liveOnly: true);
      db.items['s2-2'] = db.items['s2-2']!.copyWith(stock: 0);
      db.items['s2-3'] = db.items['s2-3']!.copyWith(
        priceMillimes: 15000,
        sellingMethod: SellingMethod.auction,
      );
      await start(tester, AppRoutes.shopFor('s2'));
      expect(find.text('Men 15 DT'), findsOneWidget);
      expect(_key('product-s2-1'), findsNothing);
      expect(_key('product-s2-2'), findsNothing);
      await scrollTo(tester, _key('product-s2-4'));
      await _tap(tester, 'product-s2-4');
      expect(_key('productPage'), findsOneWidget);
      expect(find.text('Sabbat 3ers dhahbi'), findsOneWidget);
      expect(_key('bookmark-s2-4'), findsOneWidget);
    });

    testWidgets('photos change by themselves', (tester) async {
      final dir = Directory.systemTemp.createTempSync('seller_shop');
      addTearDown(() => dir.deleteSync(recursive: true));
      final paths = [
        for (final n in ['a', 'b', 'c']) '${dir.path}/$n.png',
      ];
      await start(tester, AppRoutes.shopFor('s2'));
      await tester.runAsync(() async {
        final recorder = ui.PictureRecorder();
        Canvas(recorder).drawColor(Colors.teal, BlendMode.src);
        final picture = await recorder.endRecording().toImage(4, 4);
        final bytes = await picture.toByteData(format: ui.ImageByteFormat.png);
        final card = _key('product-s2-1');
        for (final path in paths) {
          File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
          final photo = find.descendant(
            of: card,
            matching: find.byType(ProductPhoto),
          );
          final context = tester.element(photo.first);
          final width = tester.getSize(photo.first).width;
          await precacheImage(
            ProductPhoto.imageFor(context, path, width)!,
            context,
          );
        }
      });
      db.items['s2-1'] = db.items['s2-1']!.copyWith(photoUrls: paths);
      await _back(tester);
      // The photos start with the page: no pumpAndSettle from here on.
      GoRouter.of(
        tester.element(find.byType(Scaffold).first),
        // ignore: discarded_futures
      ).push<void>(AppRoutes.shopFor('s2'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      final seen = <String?>{};
      for (var i = 0; i < 100; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        seen.add(
          tester
              .widgetList<ProductPhoto>(
                find.descendant(
                  of: _key('product-s2-1'),
                  matching: find.byType(ProductPhoto),
                ),
              )
              .last
              .url,
        );
      }
      expect(seen, paths.toSet());
      expect(_key('shopPage'), findsOneWidget, reason: 'nobody tapped');
    });

    testWidgets('everything the old page had can still be reached', (
      tester,
    ) async {
      final now = db.clock();
      db.shops['s2'] = db.shops['s2']!.copyWith(
        conditions: ItemCondition.values,
        deliveryPolicy: 'Kol nhar',
        exchangePolicy: 'Nbadlou el 9yes',
      );
      for (final (id, days) in [('l7', 7), ('l8', 1), ('l9', 3)]) {
        db.addLive(
          LiveSession(
            id: id,
            sellerId: 's2',
            title: 'Live $id',
            category: 'sbabet',
            status: LiveStatus.scheduled,
            scheduledAt: now.add(Duration(days: days)),
          ),
        );
      }
      db.reviews['r1'] = Review(
        id: 'r1',
        orderId: 'o1',
        sellerId: 's2',
        buyerId: 'b2',
        stars: 5,
        body: 'Mezyen',
        createdAt: now,
      );
      await start(tester, AppRoutes.shopFor('s2'));
      for (final key in [
        'shareShop',
        'sellerVerified',
        'shopRating',
        'followerCount',
        'follow',
        'messageSeller',
        'shopPlace',
        'shopDeliveryFee',
        'shopDeliveryTime',
        // On now, then the soonest.
        'shopLive-l1',
        'shopLive-l8',
        'bookmark-l8',
      ]) {
        expect(_key(key), findsOneWidget, reason: key);
      }
      expect(find.text('Sabbat Sami'), findsWidgets);
      expect(find.text('Sfax'), findsOneWidget);
      expect(_key('shopLive-l9'), findsNothing);
      expect(_key('editMyShop'), findsNothing);

      await _tap(tester, 'shopTabAbout');
      for (final key in [
        'shopConditionChip-brandNew',
        'shopConditionChip-secondHand',
        'shopDescription',
        'shopPhone',
        'shopLive-l9',
        'shopLive-l7',
        'review-r1',
      ]) {
        await scrollTo(tester, _key(key));
        expect(_key(key), findsOneWidget, reason: key);
      }
      for (final (title, text) in [
        ('El livraison', 'Kol nhar'),
        ('El retour', 'Rajja3 fi 3 iyem ken el 9yes mayjich.'),
        ('El tabdil', 'Nbadlou el 9yes'),
      ]) {
        await scrollTo(tester, find.text(title));
        await tester.tap(find.text(title));
        await tester.pumpAndSettle();
        expect(find.text(text), findsOneWidget);
      }
    });

    testWidgets('no lives and no products', (tester) async {
      db.items.removeWhere((_, i) => i.sellerId == 's6');
      await start(tester, AppRoutes.shopFor('s6'));
      expect(find.text('Mafamma 7atta produit'), findsOneWidget);
      expect(find.byIcon(Icons.videocam), findsNothing);
      await _tap(tester, 'shopTabAbout');
      expect(_key('shopNoReviews'), findsOneWidget);
    });

    testWidgets('products that do not load can be tried again', (tester) async {
      await pumpApp(
        tester,
        db,
        signInAsSeller: false,
        overrides: [productFeedRepositoryProvider.overrideWithValue(feed)],
      );
      feed.offline = true;
      await open(tester, AppRoutes.shopFor('s2'));
      expect(find.text('Sabbat Sami'), findsWidgets);
      expect(_key('marketEmpty'), findsNothing);
      feed.offline = false;
      await _tap(tester, 'marketRetry');
      expect(_key('product-s2-1'), findsOneWidget);
    });

    testWidgets('the seller edits their shop from its page', (tester) async {
      await start(tester, AppRoutes.shopFor('s1'), asSeller: true);
      expect(_key('messageSeller'), findsNothing);
      await _tap(tester, 'editMyShop');
      await tester.enterText(_key('shopName'), 'Lina Fripe');
      await tester.pumpAndSettle();
      await _tap(tester, 'shopCategory-hwayej');
      await scrollTo(tester, _key('saveShop'));
      await tester.tap(_key('saveShop'));
      await tester.pumpAndSettle();
      expect(_key('shopPage'), findsOneWidget);
      expect(find.text('Lina Fripe'), findsWidgets);
    });

    testWidgets('nobody else opens the form', (tester) async {
      await start(tester, AppRoutes.editShopFor('s2'));
      expect(find.byType(ShopEditScreen), findsNothing);
      expect(_key('shopPage'), findsOneWidget);
    });
  });

  group('product page', () {
    void buyerIn(Governorate governorate) => db.addresses['a-b1-1'] = db
        .addresses['a-b1-1']!
        .copyWith(governorate: governorate);

    testWidgets('delivery: the fee of the buyer\'s governorate', (
      tester,
    ) async {
      buyerIn(Governorate.sousse);
      db.shops['s2'] = db.shops['s2']!.copyWith(
        deliveryFees: {Governorate.sousse: 6500, Governorate.sfax: 5000},
        freeDeliveryFromMillimes: 100000,
      );
      await start(tester, AppRoutes.productFor('s2-2'));
      expect(find.text('Livraison l Sousse: 6.500 DT'), findsOneWidget);
      expect(find.text('Sfax'), findsOneWidget);
      // 120 DT reaches the free delivery of the shop.
      await open(tester, AppRoutes.productFor('s2-1'));
      expect(find.text('Livraison bilech'), findsOneWidget);
    });

    testWidgets('delivery without an address: the lowest fee', (tester) async {
      db.addresses.clear();
      await start(tester, AppRoutes.productFor('s2-2'));
      expect(find.text('Livraison men 5.000 DT'), findsOneWidget);
    });

    testWidgets('tags by their name, and the code', (tester) async {
      await start(tester, AppRoutes.productFor('s2-2'));
      expect(
        find.descendant(of: _key('productTags'), matching: find.byType(Chip)),
        findsNWidgets(3),
      );
      expect(find.text('#002'), findsOneWidget);
      expect(find.text('Techri ken fel live mta3 el bayya3'), findsNothing);
      // No tags: no empty row.
      await open(tester, AppRoutes.productFor('s6-1'));
      expect(_key('productTags'), findsNothing);
    });

    testWidgets('Echri taw makes an order', (tester) async {
      await start(tester, AppRoutes.shopFor('s2'));
      await scrollTo(tester, _key('product-s2-2'));
      await _tap(tester, 'product-s2-2');
      // Always visible, without scrolling.
      expect(_key('productBuy').hitTestable(), findsOneWidget);
      expect(_key('productPropose').hitTestable(), findsOneWidget);
      await tester.tap(_key('productBuy'));
      await tester.pumpAndSettle();
      await scrollTo(tester, _key('confirmDirect'));
      await tester.tap(_key('confirmDirect'));
      await tester.pumpAndSettle();
      expect(db.orders.values.single.status, OrderStatus.awaitingSeller);
      expect(db.items['s2-2']!.stock, 3);
    });

    testWidgets('buying the last piece takes the buttons away', (tester) async {
      await start(tester, AppRoutes.productFor('s2-1'));
      await tester.tap(_key('productBuy'));
      await tester.pumpAndSettle();
      await scrollTo(tester, _key('confirmDirect'));
      await tester.tap(_key('confirmDirect'));
      await tester.pumpAndSettle();
      await _back(tester);
      expect(_key('productSoldOut'), findsOneWidget);
      expect(_key('productBuy'), findsNothing);
    });

    testWidgets('Proposi soum sends the offer as a message', (tester) async {
      await start(tester, AppRoutes.productFor('s2-2'));
      await tester.tap(_key('productPropose'));
      await tester.pumpAndSettle();
      await tester.enterText(_key('offerAmount'), '40');
      await tester.tap(_key('offerSend'));
      await tester.pumpAndSettle();
      final offer = db.offers.values.single;
      expect(offer.status, OfferStatus.pending);
      expect(offer.amountMillimes, 40000);
      expect(db.directMessages.single.offerId, offer.id);
      expect(find.text('Proposition 3la Sandale jeld'), findsOneWidget);
      expect(_key('threadList'), findsOneWidget);
      await _back(tester);
      expect(_key('productPage'), findsOneWidget);
    });

    testWidgets('no buttons: auction, live only, inactive, sold out', (
      tester,
    ) async {
      final item = db.items['s2-2']!;
      db.items.addAll({
        'n1': item.copyWith(id: 'n1', sellingMethod: SellingMethod.auction),
        'n2': item.copyWith(id: 'n2', liveOnly: true),
        'n3': item.copyWith(id: 'n3', status: ItemStatus.inactive),
        'n4': item.copyWith(id: 'n4', stock: 0),
      });
      await start(tester, AppRoutes.productFor('s2-2'));
      expect(_key('productBuy'), findsOneWidget);
      for (final (id, onlyInLive) in [
        ('n1', true),
        ('n2', true),
        ('n3', false),
        ('n4', false),
      ]) {
        await open(tester, AppRoutes.productFor(id));
        expect(_key('productBuy'), findsNothing, reason: id);
        expect(_key('productPropose'), findsNothing, reason: id);
        expect(
          find.text('Techri ken fel live mta3 el bayya3'),
          onlyInLive ? findsOneWidget : findsNothing,
          reason: id,
        );
        await _back(tester);
      }
    });

    testWidgets('no buttons on the seller\'s own product', (tester) async {
      await start(tester, AppRoutes.productFor('s1-1'), asSeller: true);
      expect(_key('productPage'), findsOneWidget);
      expect(_key('productBuy'), findsNothing);
      expect(_key('productPropose'), findsNothing);
      await open(tester, AppRoutes.productFor('s2-2'));
      expect(_key('productBuy'), findsOneWidget);
    });
  });

  for (final language in AppLanguage.values) {
    testWidgets('small phone, big text, long names (${language.code})', (
      tester,
    ) async {
      db.shops['s2'] = db.shops['s2']!.copyWith(
        name: 'Sabbat Sami w wledou lel sbabet el kol',
        city: 'Sakiet Ezzit el jdida',
        conditions: ItemCondition.values,
      );
      db.items['s2-2'] = db.items['s2-2']!.copyWith(
        title: 'Sandale jeld kahwi b talon 3ali lel 3ers wel sahra',
        priceMillimes: 1234567890,
      );
      await start(
        tester,
        AppRoutes.shopFor('s2'),
        overrides: [savedLanguageProvider.overrideWithValue(language)],
      );
      tester.view.physicalSize = const Size(960, 1700);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Arabic starts from the right.
      await scrollTo(tester, _key('shopTabProducts'));
      final rtl = language == AppLanguage.arabic;
      final products = tester.getCenter(_key('shopTabProducts')).dx;
      final about = tester.getCenter(_key('shopTabAbout')).dx;
      expect(products > about, rtl);

      await _tap(tester, 'shopTabAbout');
      await scrollTo(tester, _key('shopNoReviews'));
      expect(tester.takeException(), isNull);
      await _tap(tester, 'shopTabProducts');
      await scrollTo(tester, _key('product-s2-2'));
      await _tap(tester, 'product-s2-2');
      await scrollTo(tester, _key('productShop'));
      expect(tester.takeException(), isNull);
      expect(_key('productBuy').hitTestable(), findsOneWidget);
      final buy = tester.getCenter(_key('productBuy')).dx;
      final propose = tester.getCenter(_key('productPropose')).dx;
      expect(buy < propose, rtl);
    });
  }
}
