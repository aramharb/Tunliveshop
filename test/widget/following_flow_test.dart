import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/share/share_service.dart';

import '../support/pump_app.dart';
import '../support/recording_share.dart';

/// P3-01: a buyer shares a live, follows its seller, keeps a product, saves
/// a search, and finds all of it on the Following tab.
void main() {
  testWidgets('follow, bookmark, share, saved search', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    final share = RecordingShare();
    await pumpApp(
      tester,
      db,
      signInAsSeller: false,
      overrides: [shareServiceProvider.overrideWithValue(share)],
    );
    expect(find.byKey(const Key('followingDiscover')), findsNothing);

    // Live l1 belongs to Sabbat Sami (s2).
    await tester.tap(find.byKey(const Key('live-l1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('shareLive')));
    await tester.pump();
    expect(share.texts.single, contains('https://fripilive.app/live/l1'));

    await tester.tap(find.byKey(const Key('openShop')));
    await tester.pumpAndSettle();
    expect(find.text('0 yetba3ou'), findsOneWidget);
    await tester.tap(find.byKey(const Key('follow')));
    await tester.pumpAndSettle();
    expect(find.text('1 yetba3ou'), findsOneWidget);
    expect(find.byKey(const Key('unfollow')), findsOneWidget);
    expect(db.follows['b1'], {'s2'});

    await tester.tap(find.byKey(const Key('shareShop')));
    await tester.pump();
    expect(share.texts.last, contains('https://fripilive.app/shop/s2'));

    await scrollTo(tester, find.byKey(const Key('bookmark-s2-2')));
    await tester.tap(find.byKey(const Key('bookmark-s2-2')));
    await tester.pumpAndSettle();
    expect(db.bookmarks.single.itemId, 's2-2');

    for (var i = 0; i < 2; i++) {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }

    // Discover: search, then keep the search.
    await tester.tap(find.text('Lawwej'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('saveSearch')), findsNothing);
    await tester.enterText(find.byKey(const Key('discoverySearch')), 'sbadri');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveSearch')));
    await tester.pumpAndSettle();
    expect(find.text('sbadri'), findsWidgets);
    await tester.tap(find.byKey(const Key('saveSearchConfirm')));
    await tester.pumpAndSettle();
    expect(db.savedSearches.values.single.filter.query, 'sbadri');
    await tester.enterText(find.byKey(const Key('discoverySearch')), '');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    // Following shows the seller's live, the seller, the product, the search.
    await tester.tap(find.text('Nitba3'));
    await tester.pumpAndSettle();
    expect(find.text('Live tawa'), findsOneWidget);
    expect(find.byKey(const Key('live-l1')), findsOneWidget);
    expect(find.byKey(const Key('followedSeller-s2')), findsOneWidget);
    expect(find.byKey(const Key('markedItem-s2-2')), findsOneWidget);
    final saved = db.savedSearches.values.single;
    await scrollTo(tester, find.byKey(Key('savedSearch-${saved.id}')));
    await tester.tap(find.byKey(Key('savedSearch-${saved.id}')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<SearchBar>(find.byKey(const Key('discoverySearch')))
          .controller!
          .text,
      'sbadri',
    );
    expect(find.byKey(const Key('live-l1')), findsOneWidget);
    expect(find.byKey(const Key('live-l2')), findsNothing);
  });
}
