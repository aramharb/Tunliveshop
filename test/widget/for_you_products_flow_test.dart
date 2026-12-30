import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/discovery/domain/browsing.dart';

import '../support/pump_app.dart';

Finder _key(String key) => find.byKey(Key(key));

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(_key(key));
  await tester.pumpAndSettle();
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

/// P4-21: "Lik inti" on the Accueil, the steps it learns from, and
/// clearing them from the profile.
void main() {
  late FakeBackend db;

  setUp(() => db = FakeBackend(latency: Duration.zero));

  List<BrowseEvent> history() => [
    for (final e in db.browsing)
      if (e.userId == 'b1') e,
  ];

  testWidgets('a new buyer sees "Lik inti" above the grid', (tester) async {
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false, nearBuyer: false);
    expect(_key('forYouStrip'), findsOneWidget);
    expect(find.text('Lik inti'), findsOneWidget);
    expect(_key('forYouProduct-s5-1'), findsOneWidget);
    // The grid keeps its own cards.
    expect(_key('product-s5-1'), findsOneWidget);
    expect(
      tester.getRect(_key('forYouStrip')).bottom,
      lessThanOrEqualTo(tester.getRect(_key('product-s5-1')).top),
    );
  });

  testWidgets('a category hides the row; the governorate alone keeps it', (
    tester,
  ) async {
    addTearDown(db.dispose);
    // The Accueil opens on the buyer's own governorate (P4-20).
    await pumpApp(tester, db, signInAsSeller: false);
    expect(_key('forYouStrip'), findsOneWidget);
    await _tap(tester, 'marketMore');
    await _tap(tester, 'marketCategory-dar');
    expect(_key('forYouStrip'), findsNothing);
  });

  testWidgets('opening a product from the row is kept, and the row then '
      'follows it', (tester) async {
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false, nearBuyer: false);
    await _tap(tester, 'forYouProduct-s5-1');
    final step = history().single;
    expect(step.kind, BrowseKind.product);
    expect(step.itemId, 's5-1');
    expect(step.category, 'dar.tapis');

    // Back on the Accueil, the opened product is not offered again today,
    // and the other products of that shop come first.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_key('forYouProduct-s5-1'), findsNothing);
    final cards =
        find
            .byWidgetPredicate(
              (w) =>
                  w.key is ValueKey<String> &&
                  (w.key! as ValueKey<String>).value.startsWith(
                    'forYouProduct-',
                  ),
            )
            .evaluate()
            .map((e) => e.widget.key! as ValueKey<String>)
            .toList()
          ..sort(
            (a, b) => tester
                .getRect(find.byKey(a))
                .left
                .compareTo(tester.getRect(find.byKey(b)).left),
          );
    expect(
      cards.take(2).map((k) => k.value),
      everyElement(startsWith('forYouProduct-s5-')),
    );
  });

  testWidgets('the history is cleared from the profile, after asking', (
    tester,
  ) async {
    addTearDown(db.dispose);
    db.browsing.add(
      BrowseEvent(
        userId: 'b1',
        kind: BrowseKind.search,
        at: db.clock(),
        query: 'sbadri',
      ),
    );
    await pumpApp(tester, db, signInAsSeller: false, nearBuyer: false);
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();

    await _tap(tester, 'clearHistory');
    expect(_key('clearHistoryDialog'), findsOneWidget);
    await _tap(tester, 'clearHistoryCancel');
    expect(history(), hasLength(1));

    await _tap(tester, 'clearHistory');
    await _tap(tester, 'clearHistoryConfirm');
    expect(history(), isEmpty);
    expect(find.text('Tfassa5'), findsOneWidget);
  });
}
