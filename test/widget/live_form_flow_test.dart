import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('seller picks products for a live and reorders them', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: true);

    await tester.tap(find.text('Go Live'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('newLive')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('newLiveTitle')), 'Fripe');

    await tester.scrollUntilVisible(
      find.byKey(const Key('liveChooseProducts')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('liveChooseProducts')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pick-s1-1')));
    await tester.tap(find.byKey(const Key('pick-s1-2')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('pickDone')));
    await tester.pumpAndSettle();

    // s1-2 moves above s1-1.
    await tester.ensureVisible(find.byKey(const Key('moveUp-s1-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('moveUp-s1-2')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('newLiveCreate')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('newLiveCreate')));
    await tester.pumpAndSettle();

    final live = db.lives.values.singleWhere((l) => l.sellerId == 's1');
    expect(live.productIds, ['s1-2', 's1-1']);
    // "Now" goes to the last check, which lists them in that order.
    final first = tester.getTopLeft(find.byKey(const Key('item-s1-2')));
    final second = tester.getTopLeft(find.byKey(const Key('item-s1-1')));
    expect(first.dy, lessThan(second.dy));
  });
}
