import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/trust/domain/trust.dart';

import '../support/pump_app.dart';

/// P3-12: a limited buyer sees their limit on the profile and appeals.
void main() {
  testWidgets('limited buyer sees the limit and appeals', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    db.restrictions['b1'] = const AccountRestriction(
      kind: RestrictionKind.limited,
    );
    await pumpApp(tester, db, signInAsSeller: false);
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('trust')));
    expect(find.text('0/2 7ajet mestanyin confirmation'), findsOneWidget);
    await tester.tap(find.byKey(const Key('trust')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('trustSheet')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('trustState'))).data,
      contains('m7added'),
    );

    // Too short first, then sent.
    await tester.enterText(find.byKey(const Key('trustAppealText')), 'ghalta');
    await tester.tap(find.byKey(const Key('trustAppealSend')));
    await tester.pumpAndSettle();
    expect(find.text('Ekteb mel 10 lel 500 7arf'), findsOneWidget);
    expect(db.appeals, isEmpty);
    // Let the message go away before pressing again.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('trustAppealText')),
      'Ma 3malt chay, el colis ma jech',
    );
    await tester.tap(find.byKey(const Key('trustAppealSend')));
    await tester.pumpAndSettle();
    expect(db.appeals.single.message, 'Ma 3malt chay, el colis ma jech');
    expect(find.byKey(const Key('trustAppealOpen')), findsOneWidget);
  });

  testWidgets('a normal buyer sees the limit only', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('trust')));
    await tester.tap(find.byKey(const Key('trust')));
    await tester.pumpAndSettle();
    expect(find.text('Hesabek mrigel'), findsOneWidget);
    expect(find.byKey(const Key('trustAppealText')), findsNothing);
  });
}
