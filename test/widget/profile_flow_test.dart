import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('buyer edits the profile and adds a delivery address', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.textContaining('@yassine'), findsOneWidget);

    // Edit the profile: a wrong phone is refused, a good one is saved.
    await tester.tap(find.byKey(const Key('editProfile')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('phoneField')), '123');
    await tester.tap(find.byKey(const Key('saveProfile')));
    await tester.pumpAndSettle();
    expect(find.text('Noumrou tounsi ghalet: lazem 8 ar9am'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('phoneField')), '55 111 222');
    await tester.tap(find.byKey(const Key('saveProfile')));
    await tester.pumpAndSettle();
    expect(db.users['b1']!.phone, '+21655111222');
    // Let the "saved" snackbar go away before tapping near the bottom.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Add a second address and make it the default.
    await scrollTo(tester, find.byKey(const Key('addresses')));
    await tester.tap(find.byKey(const Key('addresses')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('address-a-b1-1')), findsOneWidget);
    await tester.tap(find.byKey(const Key('addAddress')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('addressLabel')), 'Khedma');
    await tester.tap(find.byKey(const Key('addressGovernorate')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nabeul').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('addressDelegation')),
      'Nabeul Ville',
    );
    await tester.enterText(find.byKey(const Key('addressStreet')), 'Nahj 5');
    await tester.tap(find.byKey(const Key('addressDefaultSwitch')));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('saveAddress')));
    await tester.tap(find.byKey(const Key('saveAddress')));
    await tester.pumpAndSettle();

    final mine = db.addresses.values.where((a) => a.userId == 'b1').toList();
    expect(mine, hasLength(2));
    final added = mine.singleWhere((a) => a.label == 'Khedma');
    expect(added.governorate, Governorate.nabeul);
    expect(added.phone, '+21655111222');
    expect(added.isDefault, isTrue);
    expect(db.addresses['a-b1-1']!.isDefault, isFalse);
    expect(find.byKey(Key('address-${added.id}')), findsOneWidget);
  });
}
