import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/live/domain/live_session.dart';

import '../support/pump_app.dart';

Future<void> _openSecurity(WidgetTester tester) async {
  await tester.tap(find.text('Profil'));
  await tester.pumpAndSettle();
  await scrollTo(tester, find.byKey(const Key('accountSecurity')));
  await tester.tap(find.byKey(const Key('accountSecurity')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('sign out on the other phones', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);
    await _openSecurity(tester);
    expect(find.byKey(const Key('accountGoogleNote')), findsOneWidget);
    expect(find.byKey(const Key('accountFrozenBanner')), findsNothing);

    await tester.tap(find.byKey(const Key('signOutOthers')));
    await tester.pumpAndSettle();
    expect(find.text('Nkharjouk men kol telephone e5er?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('signOutOthersYes')));
    await tester.pumpAndSettle();
    expect(find.text('Kharrejnek mel telephonet lo5rin.'), findsOneWidget);
    expect(db.otherDevicesSignedOutAt.containsKey('b1'), isTrue);
    expect(db.currentUserId, 'b1');
  });

  testWidgets('a seller reports a hack: frozen, lives ended, other phones '
      'signed out', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    // The dev seller is on air.
    db.addLive(db.lives['l1']!.copyWith(sellerId: 's1'));
    await pumpApp(tester, db, signInAsSeller: true);
    await _openSecurity(tester);

    await tester.tap(find.byKey(const Key('reportHacked')));
    await tester.pumpAndSettle();
    expect(find.text('Hesabek tesra9?'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('reportHackedNote')),
      'Ma 3raftech el live hedha',
    );
    await tester.tap(find.byKey(const Key('reportHackedSend')));
    await tester.pumpAndSettle();

    expect(
      find.text('Jammedna hesabek. Nchoufouh w nraj3ouhlek.'),
      findsOneWidget,
    );
    expect(db.accountFreezes['s1']!.isFrozen, isTrue);
    expect(db.accountFreezes['s1']!.note, 'Ma 3raftech el live hedha');
    expect(db.otherDevicesSignedOutAt.containsKey('s1'), isTrue);
    expect(db.lives['l1']!.status, LiveStatus.ended);
    expect(find.byKey(const Key('accountFrozenBanner')), findsOneWidget);
    expect(find.byKey(const Key('reportHacked')), findsNothing);

    // The profile shows it too.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('accountSecurity')));
    expect(find.text('Mjammed 7atta nchoufouh'), findsOneWidget);
  });

  testWidgets('a frozen buyer is told why Buy Now does not work', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);
    await _openSecurity(tester);
    await tester.tap(find.byKey(const Key('reportHacked')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reportHackedSend')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('live-l1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('buyNow')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Hesabek mjammed 7atta nchoufouh'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('buyChat')), findsNothing);
    expect(db.purchases, isEmpty);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
