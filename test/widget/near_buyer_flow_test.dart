import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/discovery/domain/product_feed.dart';
import 'package:souk_live/features/discovery/presentation/discovery_screen.dart';
import 'package:souk_live/features/discovery/presentation/discovery_view_model.dart';
import 'package:souk_live/features/discovery/presentation/live_feed_view_model.dart';
import 'package:souk_live/features/discovery/presentation/lives_screen.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';

import '../support/pump_app.dart';
import '../support/recording_feed.dart';

Finder _key(String key) => find.byKey(Key(key));

/// P4-20: Accueil, Live and Lawwej open on the governorate of the buyer's
/// default address.
void main() {
  late FakeBackend db;
  late RecordingFeed feed;

  setUp(() {
    db = FakeBackend(latency: Duration.zero);
    feed = RecordingFeed(db);
  });

  Future<void> start(WidgetTester tester) async {
    addTearDown(db.dispose);
    await pumpApp(
      tester,
      db,
      signInAsSeller: false,
      overrides: [productFeedRepositoryProvider.overrideWithValue(feed)],
    );
  }

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.ensureVisible(_key(key));
    await tester.pumpAndSettle();
    await tester.tap(_key(key));
    await tester.pumpAndSettle();
  }

  Future<void> moveTo(WidgetTester tester, Governorate governorate) async {
    db.addresses['a-b1-1'] = db.addresses['a-b1-1']!.copyWith(
      governorate: governorate,
    );
    db.notify();
    await tester.pumpAndSettle();
  }

  Governorate? liveArea(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(LivesScreen)))
          .read(liveFeedViewModelProvider)
          .filter
          .governorate;

  Governorate? searchArea(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(DiscoveryScreen)))
          .read(discoveryViewModelProvider)
          .filter
          .governorate;

  testWidgets('Accueil asks once, for the buyer\'s governorate, ticked in the '
      'sheet', (tester) async {
    await start(tester);
    expect(feed.queries, [
      (const ProductFeedFilter(governorate: Governorate.ariana), null),
    ]);
    expect(find.text('Locale · Ariana'), findsOneWidget);
    expect(_key('product-s6-1'), findsOneWidget);
    expect(_key('product-s5-1'), findsNothing);
    await tap(tester, 'marketPin');
    Finder tick(String name) => find.descendant(
      of: _key('marketGovernorate-$name'),
      matching: find.byIcon(Icons.check),
    );
    expect(tick('ariana'), findsOneWidget);
    expect(tick('all'), findsNothing);
  });

  testWidgets('Accueil follows a new address, until the buyer chooses', (
    tester,
  ) async {
    await start(tester);
    await moveTo(tester, Governorate.sfax);
    expect(find.text('Locale · Sfax'), findsOneWidget);
    expect(_key('product-s2-1'), findsOneWidget);

    await tap(tester, 'marketPin');
    await tap(tester, 'marketGovernorate-all');
    expect(_key('product-s5-1'), findsOneWidget);
    final asked = feed.queries.length;
    await moveTo(tester, Governorate.ariana);
    expect(feed.queries, hasLength(asked));
    expect(find.text('Locale'), findsOneWidget);
  });

  testWidgets('without an address everything shows, everywhere', (
    tester,
  ) async {
    db.addresses.clear();
    await start(tester);
    expect(feed.queries, [(const ProductFeedFilter(), null)]);
    await openLives(tester);
    expect(liveArea(tester), isNull);
    expect(feedIds(tester).toSet(), {'l1', 'l2'});
    await tester.tap(find.text('Lawwej'));
    await tester.pumpAndSettle();
    expect(searchArea(tester), isNull);
  });

  testWidgets('nothing near the buyer: every governorate; the next category '
      'starts near them again', (tester) async {
    await start(tester);
    // Fripe Ariana sells no shoes; Sabbat Sami, in Sfax, does.
    await tap(tester, 'marketMore');
    await tap(tester, 'marketCategory-sbabet');
    expect(_key('product-s2-1'), findsOneWidget);
    expect(feed.queries.last.$1, const ProductFeedFilter(category: 'sbabet'));
    await tap(tester, 'marketMore');
    await tap(tester, 'marketCategory-all');
    expect(find.text('Locale · Ariana'), findsOneWidget);
    expect(_key('product-s5-1'), findsNothing);
  });

  testWidgets('a governorate the buyer picked stays, even empty', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, 'marketPin');
    await tap(tester, 'marketGovernorate-tunis');
    expect(_key('marketEmpty'), findsOneWidget);
    expect(find.text('Locale · Tunis'), findsOneWidget);
  });

  testWidgets('Live: near the buyer, all lives when none is, and the chip '
      'removes it', (tester) async {
    await start(tester);
    await openLives(tester);
    // No live on air in Ariana.
    expect(liveArea(tester), isNull);
    expect(feedIds(tester).toSet(), {'l1', 'l2'});

    // Beauty by Amira (l2) is in Sousse.
    await moveTo(tester, Governorate.sousse);
    expect(feedIds(tester), ['l2']);
    await tap(tester, 'activeFilter-governorate');
    expect(feedIds(tester).toSet(), {'l1', 'l2'});
    // That was the buyer's choice: another category keeps it.
    await tap(tester, 'feedCategory-sbabet');
    expect(feedIds(tester), ['l1']);
    await moveTo(tester, Governorate.ariana);
    expect(liveArea(tester), isNull);
  });

  testWidgets('Lawwej: near the buyer, wider for words found only elsewhere', (
    tester,
  ) async {
    await start(tester);
    await tester.tap(find.text('Lawwej'));
    await tester.pumpAndSettle();
    expect(searchArea(tester), Governorate.ariana);
    expect(_key('activeFilter-governorate'), findsOneWidget);

    Future<void> search(String words) async {
      await tester.enterText(_key('discoverySearch'), words);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
    }

    await search('sbadri');
    expect(searchArea(tester), isNull);
    expect(_key('live-l1'), findsOneWidget);
    await search('');
    expect(searchArea(tester), Governorate.ariana);

    await tap(tester, 'activeFilter-governorate');
    expect(searchArea(tester), isNull);
    expect(_key('live-l1'), findsOneWidget);
    expect(_key('live-l2'), findsOneWidget);
  });
}
