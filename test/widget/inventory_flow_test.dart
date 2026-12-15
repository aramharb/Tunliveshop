import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('seller adds a product and finds it by its code', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: true);

    await tester.tap(find.text('Studio'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('inventory')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('newItem')));
    await tester.pumpAndSettle();

    // Saving without a price is refused; with one it is saved and coded.
    await tester.enterText(find.byKey(const Key('itemTitle')), 'Kabbout');
    await tester.scrollUntilVisible(
      find.byKey(const Key('saveItem')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('saveItem')));
    await tester.pumpAndSettle();
    expect(db.items.values.where((i) => i.title == 'Kabbout'), isEmpty);
    await tester.scrollUntilVisible(
      find.byKey(const Key('itemPrice')),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byKey(const Key('itemPrice')), '35');
    await tester.scrollUntilVisible(
      find.byKey(const Key('saveItem')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('saveItem')));
    await tester.pumpAndSettle();

    final added = db.items.values.singleWhere((i) => i.title == 'Kabbout');
    expect(added.priceMillimes, 35000);
    expect(added.status, ItemStatus.active);
    final code = formatProductCode(added.code);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('inventorySearch')), code);
    await tester.pumpAndSettle();
    expect(find.byKey(Key('inventory-${added.id}')), findsOneWidget);
    expect(find.byKey(const Key('inventory-s1-1')), findsNothing);
  });
}
