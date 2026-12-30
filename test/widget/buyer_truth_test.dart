import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/app_language.dart';
import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/page.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/domain/text_match.dart';
import 'package:souk_live/features/discovery/data/fake_live_repository.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/messages/domain/direct_message.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/seller_items/data/fake_item_repository.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/social/data/fake_social_repository.dart';
import 'package:souk_live/features/social/domain/social.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

import '../support/pump_app.dart';
import '../support/recording_feed.dart';

class _Net {
  bool down = false;
}

class _Lives extends FakeLiveRepository {
  _Lives(super.db, this.net);
  final _Net net;
  int searches = 0;

  @override
  Future<Result<PageResult<LiveSession>>> search(
    LiveFilter filter, {
    WordLabels labels = const {},
  }) async {
    searches++;
    return net.down
        ? const Err(NetworkFailure())
        : super.search(filter, labels: labels);
  }
}

class _Social extends FakeSocialRepository {
  _Social(super.db, this.net);
  final _Net net;

  @override
  Stream<Set<String>> watchFollowedSellers(String userId) => net.down
      ? Stream.error(const NetworkFailure())
      : super.watchFollowedSellers(userId);

  @override
  Stream<List<Bookmark>> watchBookmarks(String userId) => net.down
      ? Stream.error(const NetworkFailure())
      : super.watchBookmarks(userId);
}

class _Items extends FakeItemRepository {
  _Items(super.db, this.net);
  final _Net net;

  @override
  Future<SellerItem?> getItem(String id) async =>
      net.down ? throw const NetworkFailure() : await super.getItem(id);
}

Finder _key(String key, {bool skipOffstage = true}) =>
    find.byKey(Key(key), skipOffstage: skipOffstage);

Finder _in(String key, Finder what) =>
    find.descendant(of: _key(key), matching: what);

/// P4-14: what the buyer reads is what is stored.
void main() {
  late FakeBackend db;
  late RecordingFeed feed;
  late _Net net;
  late _Lives lives;
  late DateTime now;

  setUp(() {
    now = DateTime.utc(2026, 12, 28, 12);
    db = FakeBackend(latency: Duration.zero, clock: () => now);
    feed = RecordingFeed(db);
    net = _Net();
    lives = _Lives(db, net);
  });

  Future<AppLocalizations> start(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.tounsi,
    List<Override> overrides = const [],
  }) async {
    addTearDown(db.dispose);
    await pumpApp(
      tester,
      db,
      signInAsSeller: false,
      overrides: [
        savedLanguageProvider.overrideWithValue(language),
        productFeedRepositoryProvider.overrideWithValue(feed),
        liveRepositoryProvider.overrideWithValue(lives),
        socialRepositoryProvider.overrideWithValue(_Social(db, net)),
        itemRepositoryProvider.overrideWithValue(_Items(db, net)),
        ...overrides,
      ],
    );
    // Every governorate, not only the buyer's.
    await tester.tap(_key('marketDiscover'));
    await tester.pumpAndSettle();
    // A small phone.
    tester.view.physicalSize = const Size(1080, 1920);
    await tester.pumpAndSettle();
    return AppLocalizations.of(tester.element(_key('buyerBar')));
  }

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.ensureVisible(_key(key));
    await tester.pumpAndSettle();
    await tester.tap(_key(key));
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  Future<void> go(WidgetTester tester, String path) async {
    GoRouter.of(tester.element(find.byType(Scaffold).last)).go(path);
    await tester.pumpAndSettle();
  }

  Future<void> reach(WidgetTester tester, String key) async {
    final list = find
        .byWidgetPredicate(
          (w) =>
              w is Scrollable &&
              axisDirectionToAxis(w.axisDirection) == Axis.vertical,
        )
        .last;
    for (var i = 0; _key(key).evaluate().isEmpty && i < 60; i++) {
      await tester.drag(list, const Offset(0, -200));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(_key(key));
    await tester.pumpAndSettle();
  }

  void bookmark({String? itemId, String? liveId}) => db.bookmarks.add(
    Bookmark(userId: 'b1', itemId: itemId, liveId: liveId, createdAt: now),
  );

  group('the "near you" label', () {
    const label = '9rib mennek';

    testWidgets('only for the governorate of the default address', (
      tester,
    ) async {
      await start(tester);
      await reach(tester, 'product-s6-1');
      expect(_in('product-s6-1', find.text(label)), findsOneWidget);
      // s4 is in Nabeul.
      await reach(tester, 'product-s4-1');
      expect(_in('product-s4-1', find.text(label)), findsNothing);
    });

    testWidgets('follows the default address when it changes or goes', (
      tester,
    ) async {
      await start(tester);
      await reach(tester, 'product-s6-1');
      expect(find.text(label), findsWidgets);
      final home = db.addresses['a-b1-1']!;

      db.addresses['a-b1-1'] = home.copyWith(governorate: Governorate.sfax);
      db.notify();
      await tester.pumpAndSettle();
      expect(find.text(label), findsNothing);

      db.addresses['a-b1-1'] = home;
      db.notify();
      await tester.pumpAndSettle();
      expect(find.text(label), findsWidgets);

      db.addresses.clear();
      db.notify();
      await tester.pumpAndSettle();
      expect(find.text(label), findsNothing);
    });

    testWidgets('never for an address that is not the default one', (
      tester,
    ) async {
      db.addresses['a-b1-1'] = db.addresses['a-b1-1']!.copyWith(
        isDefault: false,
      );
      await start(tester);
      await reach(tester, 'product-s6-1');
      expect(find.text(label), findsNothing);
    });

    testWidgets('never for a shop without a governorate', (tester) async {
      db.shops['s6'] = db.shops['s6']!.copyWith(governorate: null);
      await start(tester);
      await reach(tester, 'product-s6-1');
      expect(find.text(label), findsNothing);
    });

    testWidgets('never when Locale shows another governorate', (tester) async {
      await start(tester);
      await tap(tester, 'marketPin');
      await reach(tester, 'marketGovernorate-sfax');
      await tap(tester, 'marketGovernorate-sfax');
      expect(_key('product-s2-1'), findsOneWidget);
      expect(find.text(label), findsNothing);
    });
  });

  testWidgets('a used product added today is a new listing, not new', (
    tester,
  ) async {
    db.itemCreatedAt['s6-1'] = now;
    await start(tester);
    expect(_in('product-s6-1', find.text('Annonce jdida')), findsOneWidget);
    expect(find.text('Jdid'), findsNothing);
  });

  testWidgets('an auction price is a starting price, also when saved', (
    tester,
  ) async {
    bookmark(itemId: 's6-3');
    bookmark(itemId: 's6-1');
    await start(tester);
    await reach(tester, 'product-s6-1');
    expect(_in('product-s6-1', find.text('90 DT')), findsOneWidget);
    await reach(tester, 'product-s6-3');
    expect(_in('product-s6-3', find.text('Men 15 DT')), findsOneWidget);
    await go(tester, AppRoutes.saved);
    expect(
      _in('markedItem-s6-3', find.textContaining('Men 15 DT · ')),
      findsOneWidget,
    );
    expect(_in('markedItem-s6-1', find.textContaining('Men')), findsNothing);
  });

  group('coming back to Accueil', () {
    // 24 more products, so there are two pages.
    void fill() {
      for (var i = 0; i < 24; i++) {
        final id = 's5-x$i';
        db.items[id] = db.items['s5-1']!.copyWith(
          id: id,
          code: 100 + i,
          title: 'Produit $i',
          priceMillimes: 1000 * (200 + i),
        );
        db.itemCreatedAt[id] = now.subtract(Duration(minutes: i + 1));
      }
    }

    double offset(WidgetTester tester) => tester
        .state<ScrollableState>(
          find
              .ancestor(
                of: find
                    .byWidgetPredicate(
                      (w) => w.key.toString().contains('product-'),
                    )
                    .first,
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position
        .pixels;

    testWidgets('an old list is checked again, at the same place', (
      tester,
    ) async {
      fill();
      await start(tester);
      await reach(tester, 'product-s5-3');
      final pages = feed.queries.length;
      expect(pages, greaterThanOrEqualTo(2));
      final at = offset(tester);
      expect(_key('product-s5-4'), findsOneWidget);

      await tap(tester, 'navLive');
      db.items['s5-4'] = db.items['s5-4']!.copyWith(stock: 0);
      db.items['s5-3'] = db.items['s5-3']!.copyWith(priceMillimes: 71000);
      now = now.add(const Duration(seconds: 61));
      await tester.tap(find.text('Accueil'));
      await tester.pumpAndSettle();

      expect(feed.queries.length, greaterThanOrEqualTo(pages + 2));
      expect(offset(tester), at);
      expect(_key('product-s5-4'), findsNothing);
      expect(_in('product-s5-3', find.text('71 DT')), findsOneWidget);
    });

    testWidgets('a list under a minute old is not asked again', (tester) async {
      fill();
      await start(tester);
      final before = feed.queries.length;
      now = now.add(const Duration(seconds: 40));
      await tap(tester, 'navLive');
      await tester.tap(find.text('Accueil'));
      await tester.pumpAndSettle();
      expect(feed.queries, hasLength(before));
    });

    testWidgets('from the background and from a page; a failure keeps all', (
      tester,
    ) async {
      await start(tester);
      var asked = feed.queries.length;
      Future<void> state(AppLifecycleState s) async {
        tester.binding.handleAppLifecycleStateChanged(s);
        await tester.pumpAndSettle();
      }

      await state(AppLifecycleState.inactive);
      await state(AppLifecycleState.hidden);
      await state(AppLifecycleState.paused);
      db.items['s5-1'] = db.items['s5-1']!.copyWith(priceMillimes: 99000);
      now = now.add(const Duration(minutes: 2));
      // No timer: nothing is asked while away.
      expect(feed.queries, hasLength(asked));
      await state(AppLifecycleState.hidden);
      await state(AppLifecycleState.inactive);
      await state(AppLifecycleState.resumed);
      expect(feed.queries.length, greaterThan(asked));
      expect(_in('product-s5-1', find.text('99 DT')), findsOneWidget);

      asked = feed.queries.length;
      await tap(tester, 'product-s5-1');
      feed.offline = true;
      now = now.add(const Duration(minutes: 2));
      await back(tester);
      expect(feed.queries, hasLength(asked + 1));
      expect(_in('product-s5-1', find.text('99 DT')), findsOneWidget);
      expect(_key('marketRetry'), findsNothing);
    });
  });

  testWidgets('an ended live leaves the Live tab when the buyer is back', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, 'navLive');
    expect(feedIds(tester), contains('l1'));
    final asked = lives.searches;

    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();
    await tap(tester, 'navLive');
    expect(lives.searches, asked);

    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();
    db.lives['l1'] = db.lives['l1']!.copyWith(status: LiveStatus.ended);
    now = now.add(const Duration(seconds: 61));
    await tap(tester, 'navLive');
    expect(lives.searches, greaterThan(asked));
    expect(feedIds(tester), isNot(contains('l1')));

    // Offline: the list stays.
    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();
    net.down = true;
    now = now.add(const Duration(minutes: 2));
    await tap(tester, 'navLive');
    expect(feedIds(tester), contains('l2'));
    expect(_key('loadRetry'), findsNothing);
  });

  testWidgets('the product page is loaded again on the way back', (
    tester,
  ) async {
    await start(tester);
    await reach(tester, 'product-s6-1');
    await tap(tester, 'product-s6-1');
    expect(_key('productSoldOut'), findsNothing);
    await reach(tester, 'productShop');
    await tap(tester, 'productShop');
    db.items['s6-1'] = db.items['s6-1']!.copyWith(stock: 0);
    await back(tester);
    expect(_key('productSoldOut', skipOffstage: false), findsOneWidget);
  });

  group('a failed load is not an empty list', () {
    testWidgets('Live', (tester) async {
      net.down = true;
      await start(tester);
      await tap(tester, 'navLive');
      expect(_key('loadRetry'), findsOneWidget);
      net.down = false;
      await tap(tester, 'loadRetry');
      expect(_key('loadRetry'), findsNothing);
      expect(feedIds(tester), contains('l1'));
    });

    testWidgets('Suivies', (tester) async {
      db.follows['b1'] = {'s2'};
      net.down = true;
      await start(tester);
      await go(tester, AppRoutes.profile);
      expect(_key('loadRetry'), findsOneWidget);
      expect(_key('profileFollowingEmpty'), findsNothing);
      net.down = false;
      await tap(tester, 'loadRetry');
      expect(_key('followedSeller-s2'), findsOneWidget);
    });

    testWidgets('the saved page', (tester) async {
      bookmark(itemId: 's6-1');
      net.down = true;
      await start(tester);
      await go(tester, AppRoutes.saved);
      expect(_key('loadRetry'), findsOneWidget);
      expect(_key('followingDiscover'), findsNothing);
      net.down = false;
      await tap(tester, 'loadRetry');
      expect(_key('markedItem-s6-1'), findsOneWidget);
    });
  });

  testWidgets('an upcoming live opens its shop, from both kinds of card', (
    tester,
  ) async {
    db.follows['b1'] = {'s4'};
    await start(tester);
    await tap(tester, 'navLive');
    // Upcoming lives open from the button in the feed's top bar.
    await tap(tester, 'feedMore');
    await reach(tester, 'live-l3');
    await tap(tester, 'live-l3');
    expect(_key('shopPage'), findsOneWidget);
    await back(tester);
    // Back is the sheet again; the bookmark inside the card still works.
    expect(_key('upcomingAndSellers'), findsOneWidget);
    await tap(tester, 'bookmark-l3');
    expect(db.bookmarks.single.liveId, 'l3');
    expect(_key('shopPage'), findsNothing);

    db.bookmarks.clear();
    db.notify();
    await go(tester, AppRoutes.saved);
    await tap(tester, 'live-l3');
    expect(_key('shopPage'), findsOneWidget);
  });

  for (final language in [AppLanguage.tounsi, AppLanguage.arabic]) {
    group('shown equals stored (${language.code})', () {
      testWidgets('saved things: price, sold out, gone, ended', (tester) async {
        bookmark(itemId: 's6-1');
        bookmark(itemId: 's6-2');
        bookmark(itemId: 's4-1');
        bookmark(liveId: 'l1');
        db.items['s6-1'] = db.items['s6-1']!.copyWith(stock: 0);
        db.items['s6-2'] = db.items['s6-2']!.copyWith(
          status: ItemStatus.inactive,
        );
        db.lives['l1'] = db.lives['l1']!.copyWith(status: LiveStatus.ended);
        final l10n = await start(tester, language: language);
        await go(tester, AppRoutes.saved);
        Finder says(String id, String text) =>
            _in('markedItem-$id', find.textContaining(text));
        expect(
          says('s6-1', '90 DT · ${l10n.inventorySoldOut}'),
          findsOneWidget,
        );
        expect(says('s6-2', l10n.productGone), findsOneWidget);
        expect(says('s4-1', l10n.inventorySoldOut), findsNothing);
        expect(says('s4-1', l10n.productGone), findsNothing);
        expect(
          _in('live-l1', find.textContaining(l10n.liveEnded)),
          findsOneWidget,
        );

        // The row opens the product, its button only the bookmark.
        await tap(tester, 'markedItem-s6-1');
        expect(_key('productSoldOut'), findsOneWidget);
        await back(tester);
        await tap(tester, 'bookmark-s6-1');
        expect(db.bookmarks.any((b) => b.itemId == 's6-1'), isFalse);
      });

      testWidgets('nothing left: no empty section title', (tester) async {
        bookmark(itemId: 'gone');
        bookmark(liveId: 'gone');
        final l10n = await start(tester, language: language);
        await go(tester, AppRoutes.saved);
        expect(find.text(l10n.followingBookmarkedItems), findsNothing);
        expect(find.text(l10n.followingBookmarkedLives), findsNothing);
        expect(_key('followingDiscover'), findsOneWidget);
      });

      testWidgets('the product page', (tester) async {
        final l10n = await start(tester, language: language);
        await go(tester, AppRoutes.productFor('s6-1'));
        for (final text in [
          'Veste jeld kahwi',
          '90.000 DT',
          '${l10n.itemSize}: L',
          '${l10n.itemColor}: kahwi',
          l10n.conditionSecondHand,
          'Jeld 7a9i9i, 7ala bahia barcha.',
        ]) {
          expect(find.text(text), findsOneWidget, reason: text);
        }
        await reach(tester, 'productShop');
        expect(_in('productShop', find.textContaining('Ariana')), findsWidgets);

        await go(tester, AppRoutes.productFor('s6-3'));
        expect(_key('productStartPrice'), findsOneWidget);
        expect(find.textContaining('${l10n.itemSize}:'), findsNothing);
        expect(find.textContaining('${l10n.itemColor}:'), findsNothing);
      });

      testWidgets('unread counts and followed sellers', (tester) async {
        db.follows['b1'] = {'s2', 's6'};
        for (final (id, seller, readAt) in [
          ('c1', 's2', null),
          ('c2', 's4', null),
          ('c3', 's6', now),
        ]) {
          db.conversations[id] = Conversation(
            id: id,
            buyerId: 'b1',
            sellerId: seller,
            lastMessageAt: now.subtract(const Duration(minutes: 5)),
            buyerReadAt: readAt,
            lastPreview: 'Aslema',
          );
        }
        db.notifications.clear();
        for (final (i, readAt) in [null, null, null, now].indexed) {
          db.notifications.add(
            AppNotification(
              id: 'n$i',
              userId: 'b1',
              kind: NotificationKind.values.first,
              createdAt: now,
              readAt: readAt,
            ),
          );
        }
        final l10n = await start(tester, language: language);
        expect(_in('marketMessages', find.text('2')), findsOneWidget);
        await go(tester, AppRoutes.profile);
        expect(_key('followedSeller-s2'), findsOneWidget);
        expect(_key('followedSeller-s6'), findsOneWidget);
        expect(_key('followedSeller-s4'), findsNothing);
        await reach(tester, 'notifications');
        expect(_in('notifications', find.text('3')), findsOneWidget);
        await reach(tester, 'messages');
        expect(_in('messages', find.text('2')), findsOneWidget);
        expect(l10n.localeName, language.code);
      });
    });
  }
}
