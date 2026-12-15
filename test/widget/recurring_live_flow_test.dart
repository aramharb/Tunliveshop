import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/social/domain/social.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('seller plans a weekly live and sees interested buyers', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: true);

    await tester.tap(find.text('Go Live'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('newLive')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('newLiveTitle')), 'Thlethe');
    await scrollTo(tester, find.byKey(const Key('liveRepeatWeekly')));
    await tester.tap(find.byKey(const Key('liveRepeatWeekly')));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('newLiveCreate')));
    await tester.tap(find.byKey(const Key('newLiveCreate')));
    await tester.pumpAndSettle();

    final live = db.lives.values.singleWhere((l) => l.sellerId == 's1');
    expect(live.repeatWeekly, isTrue);
    expect(find.text('0 mehtammin (7atouh fel favoris)'), findsOneWidget);
    expect(find.text('Kol jem3a'), findsOneWidget);

    db.bookmarks.add(
      Bookmark(userId: 'b1', liveId: live.id, createdAt: DateTime(2026)),
    );
    db.notify();
    await tester.pumpAndSettle();
    expect(find.text('1 mehtammin (7atouh fel favoris)'), findsOneWidget);
  });
}
