import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/media/image_picker_service.dart';
import 'package:souk_live/features/seller_application/data/fake_seller_application_repository.dart';
import 'package:souk_live/features/seller_application/domain/seller_application.dart';

import '../support/pump_app.dart';

class _Picker implements ImagePickerService {
  var _n = 0;

  @override
  Future<String?> pick({required bool fromCamera}) async => 'id-${_n++}.jpg';
}

/// P2-08: a buyer applies to sell, is refused with a reason, applies again,
/// is approved and opens the Seller Hub.
void main() {
  testWidgets('apply, refused, apply again, approved', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    final owner = FakeSellerApplicationRepository(db);
    await pumpApp(
      tester,
      db,
      signInAsSeller: false,
      overrides: [imagePickerServiceProvider.overrideWithValue(_Picker())],
    );
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('becomeSeller')));
    await tester.tap(find.byKey(const Key('becomeSeller')));
    await tester.pumpAndSettle();

    Future<void> fillAndSend() async {
      // Let an earlier snackbar leave the send button.
      await tester.pump(const Duration(seconds: 5));
      await tester.enterText(
        find.byKey(const Key('applyShopName')),
        'Fripe Bilel',
      );
      await tester.enterText(find.byKey(const Key('applyPhone')), '98123456');
      await tester.tap(find.byKey(const Key('applyGovernorate')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nabeul').last);
      await tester.pumpAndSettle();
      await scrollTo(tester, find.byKey(const Key('applySend')));
      expect(
        tester
            .widget<ButtonStyleButton>(find.byKey(const Key('applySend')))
            .enabled,
        isFalse,
      );
      for (final p in ['front', 'back']) {
        await scrollTo(tester, find.byKey(Key('applyPhoto-$p')));
        await tester.tap(find.byKey(Key('applyPhoto-$p')));
        await tester.pumpAndSettle();
      }
      await scrollTo(tester, find.byKey(const Key('applySend')));
      await tester.tap(find.byKey(const Key('applySend')));
      await tester.pumpAndSettle();
    }

    await fillAndSend();
    expect(find.byKey(const Key('applicationStatus-pending')), findsOneWidget);
    final first = db.sellerApplications.values.single;
    expect(
      (first.shopName, first.phone, first.idFrontPath),
      ('Fripe Bilel', '+21698123456', 'id-0.jpg'),
    );

    owner.review(first.id, approve: false, note: 'Taswira mech wadh7a');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('applicationStatus-refused')), findsOneWidget);
    expect(find.textContaining('Taswira mech wadh7a'), findsOneWidget);

    await tester.tap(find.byKey(const Key('applyAgain')));
    await tester.pumpAndSettle();
    await fillAndSend();
    final second = db.sellerApplications.values.firstWhere(
      (a) => a.status == ApplicationStatus.pending,
    );
    owner.review(second.id, approve: true);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('applicationStatus-approved')), findsOneWidget);

    await tester.tap(find.byKey(const Key('startSelling')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('finance')), findsOneWidget);
    expect(db.shops[second.userId]!.name, 'Fripe Bilel');
  });
}
