import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';

import '../support/pump_app.dart';

/// P3-02: the Live tab's sheet lists new sellers; Discover narrows on a
/// category and on the seller's governorate through the filter sheet.
void main() {
  testWidgets('seller lists, Discover category chip and filter sheet', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    db.follows['b2'] = {'s2'};
    await pumpApp(tester, db, signInAsSeller: false, nearBuyer: false);
    await openLives(tester);

    // Dar Zina (s5) opened this week; Sabbat Sami (s2) has a follower.
    await tester.tap(find.byKey(const Key('feedMore')));
    await tester.pumpAndSettle();
    final newSeller = find.byKey(const Key('homeSeller-newcomers-s5'));
    await tester.scrollUntilVisible(
      newSeller,
      200,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('upcomingAndSellers')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(newSeller);
    await tester.pumpAndSettle();
    expect(newSeller, findsOneWidget);
    expect(find.byKey(const Key('homeSeller-popular-s2')), findsOneWidget);
    expect(find.byKey(const Key('homeSellers-trending')), findsNothing);
    await tester.tap(newSeller);
    await tester.pumpAndSettle();
    expect(find.text('Dar Zina'), findsWidgets);
    // Back from the shop is the sheet, then the feed.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('upcomingAndSellers')), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('upcomingAndSellers')), findsNothing);
    expect(find.byKey(const Key('liveFeed')), findsOneWidget);

    // Discover (Lawwej) narrows on a category chip.
    await tester.tap(find.text('Lawwej'));
    await tester.pumpAndSettle();
    final groupShoes = find.byKey(const Key('groupCategory-sbabet'));
    await tester.ensureVisible(groupShoes);
    await tester.pumpAndSettle();
    await tester.tap(groupShoes);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('live-l1')), findsOneWidget);
    expect(find.byKey(const Key('live-l2')), findsNothing);

    // Back to every category, then filter on Sousse through the sheet.
    final groupAll = find.byKey(const Key('groupCategory-all'));
    await tester.dragUntilVisible(groupAll, groupShoes, const Offset(300, 0));
    await tester.pumpAndSettle();
    await tester.tap(groupAll);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('live-l2')), findsOneWidget);
    await tester.tap(find.byKey(const Key('discoveryFilters')));
    await tester.pumpAndSettle();
    final sousse = find.byKey(const Key('filterGovernorate-sousse'));
    await tester.ensureVisible(sousse);
    await tester.tap(sousse);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('filterApply')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('filterApply')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('live-l2')), findsOneWidget);
    expect(find.byKey(const Key('live-l1')), findsNothing);
    expect(find.text('1'), findsOneWidget); // badge on the filter button

    // Clearing the sheet brings every live back.
    await tester.tap(find.byKey(const Key('discoveryFilters')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('filterClear')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('filterClear')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('live-l1')), findsOneWidget);
    expect(find.byKey(const Key('live-l2')), findsOneWidget);
  });
}
