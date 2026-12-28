import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';

import '../support/pump_app.dart';

/// P3-02: the Live tab lists new sellers and opens Discover on a category;
/// the filter sheet narrows Discover by the seller's governorate.
void main() {
  testWidgets('home sections, category chip and filter sheet', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    db.follows['b2'] = {'s2'};
    await pumpApp(tester, db, signInAsSeller: false);
    await openLives(tester);

    // Dar Zina (s5) opened this week; Sabbat Sami (s2) has a follower.
    final newSeller = find.byKey(const Key('homeSeller-newcomers-s5'));
    await scrollTo(tester, newSeller);
    expect(newSeller, findsOneWidget);
    expect(find.byKey(const Key('homeSeller-popular-s2')), findsOneWidget);
    expect(find.byKey(const Key('homeSellers-trending')), findsNothing);
    await tester.tap(newSeller);
    await tester.pumpAndSettle();
    expect(find.text('Dar Zina'), findsWidgets);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    // A category tile (top of the Live tab) opens Discover with it picked.
    await tester.fling(
      find.byType(Scrollable).first,
      const Offset(0, 3000),
      3000,
    );
    await tester.pumpAndSettle();
    final shoes = find.byKey(const Key('homeCategory-sbabet'));
    await scrollTo(tester, shoes);
    await tester.tap(shoes);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('discoverySearch')), findsOneWidget);
    expect(find.byKey(const Key('live-l1')), findsOneWidget);
    expect(find.byKey(const Key('live-l2')), findsNothing);

    // Back to every category, then filter on Sousse through the sheet.
    await tester.tap(find.byType(ChoiceChip).first);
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
