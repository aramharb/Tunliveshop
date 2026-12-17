import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('seller saves a shop with a fee for one governorate', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: true);

    await tester.tap(find.text('Hub'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('myShop')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('shopName')), 'Lina Fripe');
    await tester.enterText(find.byKey(const Key('shopDefaultFee')), '8');
    await tester.ensureVisible(find.byKey(const Key('shopCategory-hwayej')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('shopCategory-hwayej')));
    await tester.pump();
    // The usual delivery time, shown in the shop and in its lives.
    await scrollTo(tester, find.byKey(const Key('shopDeliveryDays')));
    await tester.tap(find.byKey(const Key('shopDeliveryDays')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3j').last);
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('shopFeesPerGovernorate')));
    await tester.tap(find.byKey(const Key('shopFeesPerGovernorate')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('shopFee-tunis')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byKey(const Key('shopFee-tunis')), '5.5');
    await scrollTo(tester, find.byKey(const Key('saveShop')));
    await tester.tap(find.byKey(const Key('saveShop')));
    await tester.pumpAndSettle();

    final shop = db.shops['s1']!;
    expect(shop.name, 'Lina Fripe');
    expect(shop.deliveryDays, 3);
    expect(shop.defaultDeliveryFeeMillimes, 8000);
    expect(shop.deliveryFees, {Governorate.tunis: 5500});
    expect(shop.categories, ['hwayej']);
  });

  testWidgets('buyer opens the shop page from a live', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);

    // Seed live l1 belongs to Sabbat Sami (s2), who has a shop.
    await tester.tap(find.byKey(const Key('live-l1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('openShop')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('shopPage')), findsOneWidget);
    expect(find.text('Sabbat Sami'), findsWidgets);
    expect(find.text('Livraison men 5.000 DT'), findsOneWidget);
    expect(find.text('Tousel 3adatan fi 2 iyem'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('shopItem-s2-2')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('shopItem-s2-2')), findsOneWidget);
  });
}
