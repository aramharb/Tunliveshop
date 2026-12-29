import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/live/presentation/live_room_screen.dart';

import '../support/pump_app.dart';

/// P4-17: the Live tab swipes from one live on air to the next, and its top
/// bar narrows the feed with the filters the tab already had.
void main() {
  Future<void> swipe(WidgetTester tester, {bool up = true}) async {
    final feed = find.byKey(const Key('liveFeed'));
    final half = tester.getSize(feed).height / 2;
    await tester.fling(feed, Offset(0, up ? -half : half), 800);
    await tester.pumpAndSettle();
  }

  final rooms = find.byType(LiveRoomScreen, skipOffstage: false);

  testWidgets('a swipe moves to the next live; only the live on screen is '
      'joined, and none while another tab shows', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);
    await openLives(tester);

    // Only lives on air are in the feed; the planned one is not.
    final ids = feedIds(tester);
    expect(ids.toSet(), {'l1', 'l2'});
    expect(rooms, findsOneWidget);
    expect(find.byKey(ValueKey('feedRoom-${ids[0]}')), findsOneWidget);
    // The live plays in place, with no leave button: a swipe moves on.
    expect(find.byKey(const Key('liveLeave')), findsNothing);

    await swipe(tester);
    expect(rooms, findsOneWidget);
    expect(find.byKey(ValueKey('feedRoom-${ids[1]}')), findsOneWidget);
    expect(find.byKey(ValueKey('feedRoom-${ids[0]}')), findsNothing);

    // After the last live: nothing more, and where to look next.
    await swipe(tester);
    expect(find.byKey(const Key('feedEnd')), findsOneWidget);
    expect(rooms, findsNothing);

    await swipe(tester, up: false);
    expect(find.byKey(ValueKey('feedRoom-${ids[1]}')), findsOneWidget);

    // Another tab: the live is left; back on Live it plays again.
    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();
    expect(rooms, findsNothing);
    await openLives(tester);
    expect(rooms, findsOneWidget);
  });

  testWidgets('the room looks like the seller\'s and a swipe over its '
      'comments, side column or product still moves the feed', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);
    await openLives(tester);
    final ids = feedIds(tester);

    // The comments sit in their see-through box, beside the side column.
    expect(find.byKey(const Key('liveChatBox')), findsOneWidget);
    expect(find.byKey(const Key('openLiveShop')), findsOneWidget);
    expect(find.byKey(const Key('liveSound')), findsOneWidget);

    Future<void> swipeFrom(String key) async {
      final at = tester.getCenter(find.byKey(Key(key)));
      await tester.flingFrom(at, const Offset(0, -300), 800);
      await tester.pumpAndSettle();
    }

    await swipeFrom('liveChatBox');
    expect(find.byKey(ValueKey('feedRoom-${ids[1]}')), findsOneWidget);
    await tester.flingFrom(
      tester.getCenter(find.byKey(const Key('liveWallet'))),
      const Offset(0, 300),
      800,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('feedRoom-${ids[0]}')), findsOneWidget);
    await swipeFrom('liveDock');
    expect(find.byKey(ValueKey('feedRoom-${ids[1]}')), findsOneWidget);
  });

  testWidgets('on a short phone the room fits in the feed', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);
    tester.view.physicalSize = const Size(1080, 1680);
    await tester.pumpAndSettle();
    await openLives(tester);
    // Nothing overflows (that would fail the test); the buttons stay on
    // screen above the app's bar.
    final buy = tester.getRect(find.byKey(const Key('liveDock')));
    expect(buy.bottom, lessThan(560));
    expect(find.byKey(const Key('chatInput')), findsOneWidget);
  });

  testWidgets('categories, filter sheet and search narrow the feed', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);
    await openLives(tester);

    final shoes = find.byKey(const Key('feedCategory-sbabet'));
    await tester.ensureVisible(shoes);
    await tester.pumpAndSettle();
    await tester.tap(shoes);
    await tester.pumpAndSettle();
    expect(feedIds(tester), ['l1']);
    expect(find.byKey(const ValueKey('feedRoom-l1')), findsOneWidget);
    // Its subcategories show under the groups.
    expect(find.byKey(const Key('feedLeaf-sbabet')), findsOneWidget);

    final all = find.byKey(const Key('feedCategory-all'));
    await tester.dragUntilVisible(
      all,
      find.byKey(const Key('homeCategories')),
      const Offset(300, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(all);
    await tester.pumpAndSettle();
    expect(feedIds(tester).toSet(), {'l1', 'l2'});

    // Beauty by Amira (l2) is in Sousse.
    await tester.tap(find.byKey(const Key('feedFilters')));
    await tester.pumpAndSettle();
    final sousse = find.byKey(const Key('filterGovernorate-sousse'));
    await tester.ensureVisible(sousse);
    await tester.tap(sousse);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('filterApply')));
    await tester.pumpAndSettle();
    expect(feedIds(tester), ['l2']);
    expect(find.byKey(const ValueKey('feedRoom-l2')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('feedFilters')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    // The filter in use shows as a chip; a tap removes it.
    await tester.tap(find.byKey(const Key('activeFilter-governorate')));
    await tester.pumpAndSettle();
    expect(feedIds(tester).toSet(), {'l1', 'l2'});

    // Typing narrows the feed.
    await tester.enterText(find.byKey(const Key('feedSearch')), 'maquillage');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(feedIds(tester), ['l2']);
    await tester.tap(find.byKey(const Key('feedSearchClear')));
    await tester.pumpAndSettle();
    expect(feedIds(tester).toSet(), {'l1', 'l2'});

    // Nothing found: say so, and offer to clear the filters.
    await tester.enterText(find.byKey(const Key('feedSearch')), 'zzzzqqq');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('feedEmpty')), findsOneWidget);
    expect(rooms, findsNothing);
    await tester.tap(find.byKey(const Key('feedClearFilters')));
    await tester.pumpAndSettle();
    expect(feedIds(tester).toSet(), {'l1', 'l2'});
    expect(rooms, findsOneWidget);
  });

  testWidgets('upcoming lives and sellers open from the top bar', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);
    await openLives(tester);

    await tester.tap(find.byKey(const Key('feedMore')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('homeUpcoming')), findsOneWidget);
    // The planned live opens its seller's shop.
    await tester.tap(find.byKey(const Key('live-l3')));
    await tester.pumpAndSettle();
    expect(find.text('Tech Hamma'), findsWidgets);
  });
}
