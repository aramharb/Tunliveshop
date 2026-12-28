import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';

import '../support/pump_app.dart';

/// P3-03: the Live tab puts the buyer's picks first and says why; the
/// seller sees their ranking score in Statistics.
void main() {
  testWidgets('followed seller first on the Live tab', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    // l1 (Sabbat Sami) has more viewers; b1 follows Beauty by Amira (l2).
    db.follows['b1'] = {'s3'};
    await pumpApp(tester, db, signInAsSeller: false);
    await openLives(tester);

    // The grid reads row by row, left to right: l2 comes first.
    final l1 = tester.getTopLeft(find.byKey(const Key('live-l1')));
    final l2 = tester.getTopLeft(find.byKey(const Key('live-l2')));
    expect(l2.dy < l1.dy || (l2.dy == l1.dy && l2.dx < l1.dx), isTrue);
    expect(find.byKey(const Key('forYouReason-l2')), findsOneWidget);
    expect(find.text('Baye3 taba3 fih'), findsOneWidget);
  });
}
