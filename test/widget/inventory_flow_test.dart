import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

import '../support/pump_app.dart';

void main() {
  _ticketTests();
  testWidgets('seller adds a product and finds it by its code', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: true);

    await tester.tap(find.text('Hub'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('inventory')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('newItem')));
    await tester.pumpAndSettle();

    // Saving without a price is refused; with one it is saved and coded.
    await tester.enterText(find.byKey(const Key('itemTitle')), 'Kabbout');
    await scrollTo(tester, find.byKey(const Key('saveItem')));
    await tester.tap(find.byKey(const Key('saveItem')));
    await tester.pumpAndSettle();
    expect(db.items.values.where((i) => i.title == 'Kabbout'), isEmpty);
    await tester.scrollUntilVisible(
      find.byKey(const Key('itemPrice')),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byKey(const Key('itemPrice')), '35');
    await scrollTo(tester, find.byKey(const Key('saveItem')));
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

Future<void> _openStock(WidgetTester tester, FakeBackend db) async {
  await pumpApp(tester, db, signInAsSeller: true);
  await tester.tap(find.text('Hub'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('inventory')));
  await tester.pumpAndSettle();
}

Finder _inTicket(String id, Finder finder) =>
    find.descendant(of: find.byKey(Key('inventory-$id')), matching: finder);

void _ticketTests() {
  testWidgets('each product is a ticket: code in one piece, its details, '
      'its three counts', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    db.items['s1-2'] = db.items['s1-2']!.copyWith(stock: 1, soldCount: 4);
    await _openStock(tester, db);

    final item = db.items['s1-2']!;
    await scrollTo(tester, find.byKey(const Key('inventory-s1-2')));
    // The code is one text, never cut over two lines.
    final code = _inTicket('s1-2', find.text(formatProductCode(item.code)));
    expect(code, findsOneWidget);
    final line = tester.renderObject<RenderParagraph>(code);
    expect(line.didExceedMaxLines, isFalse);
    expect(_inTicket('s1-2', find.text(item.title)), findsOneWidget);
    expect(_inTicket('s1-2', find.text('Mawjoud')), findsOneWidget);
    expect(_inTicket('s1-2', find.text('M7joz')), findsOneWidget);
    expect(_inTicket('s1-2', find.text('Mabi3')), findsOneWidget);
    expect(_inTicket('s1-2', find.text('4')), findsOneWidget);
    expect(find.byKey(const Key('lowStock-s1-2')), findsOneWidget);
    if (item.size case final size?) {
      expect(
        _inTicket('s1-2', find.textContaining('El 9yes: $size')),
        findsOneWidget,
      );
    }
  });

  testWidgets('edit opens the form; delete asks first, and a sold product '
      'is never deleted', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    db.items['s1-3'] = db.items['s1-3']!.copyWith(soldCount: 1);
    await _openStock(tester, db);

    await scrollTo(tester, find.byKey(const Key('itemEdit-s1-1')));
    await tester.tap(find.byKey(const Key('itemEdit-s1-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('itemTitle')), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    // Cancel keeps it.
    await scrollTo(tester, find.byKey(const Key('itemDelete-s1-1')));
    await tester.tap(find.byKey(const Key('itemDelete-s1-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('deleteItemDialog')), findsOneWidget);
    await tester.tap(find.byKey(const Key('deleteItemCancel')));
    await tester.pumpAndSettle();
    expect(db.items['s1-1'], isNotNull);

    // Yes deletes it.
    await tester.tap(find.byKey(const Key('itemDelete-s1-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('deleteItemConfirm')));
    await tester.pumpAndSettle();
    expect(db.items['s1-1'], isNull);
    expect(find.byKey(const Key('inventory-s1-1')), findsNothing);

    // Sold once: the reason, no question, still there.
    await scrollTo(tester, find.byKey(const Key('itemDelete-s1-3')));
    await tester.tap(find.byKey(const Key('itemDelete-s1-3')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('deleteItemDialog')), findsNothing);
    expect(
      find.text('Ma tnajjemch tfasakh produit chrah 7ad, sakkru 5ir'),
      findsOneWidget,
    );
    expect(db.items['s1-3'], isNotNull);
  });
}
