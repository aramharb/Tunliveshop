import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/app_language.dart';
import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/data/fake_product_feed_repository.dart';
import 'package:souk_live/features/discovery/data/product_feed_repository.dart';
import 'package:souk_live/features/discovery/domain/product_feed.dart';
import 'package:souk_live/features/messages/data/fake_message_repository.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

import '../support/pump_app.dart';

/// Records every query, and fails while [offline].
class _RecordingFeed implements ProductFeedRepository {
  _RecordingFeed(FakeBackend db) : _inner = FakeProductFeedRepository(db);

  final FakeProductFeedRepository _inner;
  final List<(ProductFeedFilter, ProductFeedCursor?)> queries = [];
  bool offline = false;

  @override
  Future<Result<ProductFeedPage>> load(
    ProductFeedFilter filter, {
    ProductFeedCursor? after,
  }) async {
    queries.add((filter, after));
    if (offline) return const Err(NetworkFailure());
    return _inner.load(filter, after: after);
  }
}

Finder _key(String key) => find.byKey(Key(key));

Future<void> _tap(WidgetTester tester, String key) async {
  // The test font is wide: a tab can start outside its scrolling row.
  await tester.ensureVisible(_key(key));
  await tester.pumpAndSettle();
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

/// P4-14: the buyer's Accueil and the product page.
void main() {
  late FakeBackend db;
  late _RecordingFeed feed;

  Future<void> start(
    WidgetTester tester, {
    bool asSeller = false,
    List<Override> overrides = const [],
  }) async {
    addTearDown(db.dispose);
    await pumpApp(
      tester,
      db,
      signInAsSeller: asSeller,
      overrides: [
        productFeedRepositoryProvider.overrideWithValue(feed),
        ...overrides,
      ],
    );
  }

  setUp(() {
    db = FakeBackend(latency: Duration.zero);
    feed = _RecordingFeed(db);
  });

  testWidgets('two square photos per row, edge to edge, with one label', (
    tester,
  ) async {
    await start(tester);
    final a = tester.getRect(_key('product-s5-1'));
    final b = tester.getRect(_key('product-s5-2'));
    expect(a.left, 0);
    expect(b.right, 360);
    expect(b.left - a.right, 4);
    expect(b.top, a.top);
    expect(a.height, greaterThan(a.width));
    expect(
      find.descendant(of: _key('product-s5-1'), matching: find.text('Jdid')),
      findsOneWidget,
    );
    // s6 is in the buyer's governorate, added 10 days ago.
    await scrollTo(tester, _key('product-s6-1'));
    expect(
      find.descendant(
        of: _key('product-s6-1'),
        matching: find.text('9rib menek'),
      ),
      findsOneWidget,
    );
    expect(find.text('90 DT'), findsOneWidget);
  });

  testWidgets('Locale, the pin and Plus each ask the server again', (
    tester,
  ) async {
    await start(tester);
    expect(feed.queries, [(const ProductFeedFilter(), null)]);

    await _tap(tester, 'marketLocal');
    expect(
      feed.queries.last.$1,
      const ProductFeedFilter(governorate: Governorate.ariana),
    );
    expect(_key('product-s6-1'), findsOneWidget);
    expect(_key('product-s5-1'), findsNothing);

    await _tap(tester, 'marketPin');
    await tester.scrollUntilVisible(
      _key('marketGovernorate-sfax'),
      200,
      scrollable: find.descendant(
        of: _key('marketGovernorates'),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'marketGovernorate-sfax');
    expect(feed.queries, hasLength(3));
    expect(_key('product-s2-1'), findsOneWidget);
    expect(find.text('Locale · Sfax'), findsOneWidget);

    await _tap(tester, 'marketMore');
    await _tap(tester, 'marketCategory-dar');
    expect(
      feed.queries.last.$1,
      const ProductFeedFilter(category: 'dar', governorate: Governorate.sfax),
    );
    expect(_key('marketEmpty'), findsOneWidget);

    await _tap(tester, 'marketPin');
    await _tap(tester, 'marketGovernorate-all');
    expect(feed.queries, hasLength(5));
    expect(feed.queries.last.$1, const ProductFeedFilter());
    expect(_key('product-s5-1'), findsOneWidget);

    // The menu filters on a category too.
    await _tap(tester, 'marketMenu');
    await _tap(tester, 'menuCategory-sbabet');
    expect(feed.queries.last.$1, const ProductFeedFilter(category: 'sbabet'));
    expect(_key('product-s2-1'), findsOneWidget);
  });

  testWidgets('Locale asks for the governorate without an address', (
    tester,
  ) async {
    db.addresses.clear();
    await start(tester);
    await _tap(tester, 'marketLocal');
    expect(_key('marketGovernorates'), findsOneWidget);
    expect(feed.queries, hasLength(1));
    await _tap(tester, 'marketGovernorate-nabeul');
    expect(_key('product-s4-1'), findsOneWidget);
  });

  testWidgets('scrolling loads the next pages without repeats', (tester) async {
    final base = db.items['s2-1']!;
    for (var i = 10; i < 55; i++) {
      db.items['x$i'] = base.copyWith(id: 'x$i', category: 'dar');
      db.itemCreatedAt['x$i'] = db.clock();
    }
    await start(tester);
    expect(feed.queries, hasLength(1));
    await tester.scrollUntilVisible(
      _key('product-x10'),
      400,
      scrollable: find.descendant(
        of: find.byType(RefreshIndicator),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    final cursors = [for (final q in feed.queries) q.$2?.id];
    expect(cursors.take(3), [null, 'x35', 'x15']);
    expect(cursors.toSet(), hasLength(cursors.length));
  });

  testWidgets('a page that fails while scrolling can be tried again', (
    tester,
  ) async {
    await start(tester); // 23 products: two pages.
    feed.offline = true;
    final list = find.descendant(
      of: find.byType(RefreshIndicator),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(_key('marketRetry'), 400, scrollable: list);
    await tester.pumpAndSettle();
    // It waits for the buyer instead of asking again and again.
    expect(feed.queries, hasLength(2));
    feed.offline = false;
    await _tap(tester, 'marketRetry');
    await tester.scrollUntilVisible(
      _key('product-s1-1'),
      400,
      scrollable: list,
    );
    expect(_key('product-s1-1'), findsOneWidget);
    expect(_key('marketRetry'), findsNothing);
  });

  testWidgets('error with retry, empty, and pull to refresh', (tester) async {
    feed.offline = true;
    await start(tester);
    expect(_key('marketRetry'), findsOneWidget);
    feed.offline = false;
    await _tap(tester, 'marketRetry');
    expect(_key('product-s5-1'), findsOneWidget);

    db.items.clear();
    await tester.fling(_key('product-s5-1'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(_key('marketEmpty'), findsOneWidget);
  });

  testWidgets('header: messages count, search, notifications and saved page', (
    tester,
  ) async {
    // Each read of the clock is later than the one before.
    var ticks = 0;
    db = FakeBackend(
      clock: () => DateTime(2026, 12, 28).add(Duration(seconds: ticks++)),
      latency: Duration.zero,
    );
    feed = _RecordingFeed(db);
    await start(tester);
    expect(find.text('FripiLive'), findsOneWidget);
    await _tap(tester, 'marketMessages');
    expect(_key('messagesEmpty'), findsOneWidget);
    await _back(tester);
    // A shop only answers: the buyer writes first.
    final messages = FakeMessageRepository(db);
    await messages.send(id: 'm1', senderId: 'b1', to: 's2', body: 'Aslema');
    await messages.send(id: 'm2', senderId: 's2', to: 'b1', body: 'Marhba');
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: _key('marketMessages'), matching: find.text('1')),
      findsOneWidget,
    );
    await _tap(tester, 'marketSearch');
    expect(_key('discoverySearch'), findsOneWidget);
    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();
    await _tap(tester, 'marketOptions');
    await _tap(tester, 'optionSaved');
    expect(_key('followingDiscover'), findsOneWidget);
    await _back(tester);
    await _tap(tester, 'marketOptions');
    await _tap(tester, 'optionNotifications');
    expect(find.text('Notifications'), findsWidgets);
    expect(_key('marketOptions').hitTestable(), findsNothing);
    await _back(tester);
    for (final page in [AppRoutes.saved, AppRoutes.addresses]) {
      await _tap(tester, 'marketMenu');
      await _tap(tester, 'menuShortcut-$page');
      expect(_key('marketMenu').hitTestable(), findsNothing);
      await _back(tester);
    }
    await _tap(tester, 'marketMenu');
    await _tap(tester, 'menuShortcut-${AppRoutes.lives}');
    expect(_key('homeLiveNow'), findsOneWidget);
  });

  testWidgets('Vendre: a buyer applies, a seller goes back to selling', (
    tester,
  ) async {
    await start(tester);
    final before = GoRouter.of(tester.element(_key('marketSell')));
    await _tap(tester, 'marketSell');
    expect(before.state.uri.path, AppRoutes.sellerApplication);
  });

  testWidgets('Vendre for a seller who is shopping', (tester) async {
    await start(tester, asSeller: true);
    await _tap(tester, 'switchToBuying');
    expect(_key('buyerBar'), findsOneWidget);
    await _tap(tester, 'marketSell');
    expect(_key('sellerBar'), findsOneWidget);
    expect(_key('myShop'), findsOneWidget);
  });

  testWidgets('product page: details, save, shop, message; no buy button', (
    tester,
  ) async {
    await start(tester);
    await _tap(tester, 'marketLocal');
    await _tap(tester, 'product-s6-1');
    expect(_key('productPage'), findsOneWidget);
    expect(find.text('90.000 DT'), findsOneWidget);
    expect(find.text('Jeld 7a9i9i, 7ala bahia barcha.'), findsOneWidget);
    expect(find.text('El 9yes: L'), findsOneWidget);
    expect(find.text('Mesta3mal'), findsOneWidget);
    expect(_key('productStartPrice'), findsNothing);
    expect(find.text('Echri taw'), findsNothing);
    await _tap(tester, 'bookmark-s6-1');
    expect(db.bookmarks.single.itemId, 's6-1');

    await scrollTo(tester, _key('productShop'));
    await _tap(tester, 'productShop');
    expect(_key('shopPage'), findsOneWidget);
    await _back(tester);
    await scrollTo(tester, _key('messageSeller'));
    await _tap(tester, 'messageSeller');
    await tester.enterText(_key('messageInput'), 'Mazel mawjoud?');
    await _tap(tester, 'messageSend');
    expect(db.directMessages.single.itemId, 's6-1');
    await _back(tester);
    await _back(tester);

    // An auction says that the price is where it starts.
    await scrollTo(tester, _key('product-s6-3'));
    await _tap(tester, 'product-s6-3');
    expect(find.text('Soum el loul'), findsOneWidget);
    await _back(tester);
  });

  testWidgets('a product taken off sale is not shown on its page', (
    tester,
  ) async {
    await start(tester);
    final item = db.items['s5-1']!;
    for (final gone in [
      item.copyWith(status: ItemStatus.draft),
      item.copyWith(liveOnly: true),
      null,
    ]) {
      gone == null ? db.items.remove('s5-1') : db.items['s5-1'] = gone;
      await _tap(tester, 'product-s5-1');
      expect(_key('productGone'), findsOneWidget);
      expect(_key('productPage'), findsNothing);
      await _back(tester);
    }
  });

  for (final language in [AppLanguage.tounsi, AppLanguage.arabic]) {
    testWidgets('small phone, big text, long title and price '
        '(${language.code})', (tester) async {
      db.items['s5-4'] = db.items['s5-4']!.copyWith(
        title: 'Mrayet dar kbira barcha b cadre 5achab 9dim',
        priceMillimes: 1234567890,
      );
      await start(
        tester,
        overrides: [savedLanguageProvider.overrideWithValue(language)],
      );
      tester.view.physicalSize = const Size(1080, 1920);
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Mirrored in Arabic: the first product is on the reading side.
      final first = tester.getRect(_key('product-s5-1'));
      final menu = tester.getRect(_key('marketMenu'));
      final rtl = language == AppLanguage.arabic;
      expect(rtl ? 360 - first.right : first.left, 0);
      expect(rtl ? 360 - menu.right : menu.left, lessThan(8));

      await scrollTo(tester, _key('product-s5-4'));
      final card = tester.getRect(_key('product-s5-4'));
      final price = tester.getRect(_key('productPrice-s5-4'));
      expect(price.left, greaterThanOrEqualTo(card.left));
      expect(price.right, lessThanOrEqualTo(card.right));
      expect(find.text('1234567.890 DT'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await _tap(tester, 'product-s5-4');
      expect(_key('productPage'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _back(tester);
      for (final sheet in ['marketMenu', 'marketPin']) {
        await _tap(tester, sheet);
        expect(tester.takeException(), isNull, reason: sheet);
        await _back(tester);
      }
      db.follows['b1'] = {'s2', 's3'};
      db.notify();
      await tester.tap(_key('navLive'));
      await tester.pumpAndSettle();
      GoRouter.of(tester.element(_key('buyerBar'))).go(AppRoutes.profile);
      await tester.pumpAndSettle();
      expect(_key('followedSeller-s2'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
