import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/flash_sales/domain/flash_sale.dart';

import '../support/pump_app.dart';

/// P3-06: the seller starts a flash sale from the live shop and stops it; a
/// buyer pays the sale price, then sees the regular price come back.
void main() {
  testWidgets('seller starts and stops a flash sale', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: true);
    await tester.tap(find.text('Go Live'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('newLive')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('newLiveTitle')), 'Soldes');
    await scrollTo(tester, find.byKey(const Key('newLiveCreate')));
    await tester.tap(find.byKey(const Key('newLiveCreate')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('goLive')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('openLiveShop')));
    await tester.pumpAndSettle();
    // Robe a7mar (s1-1): 45 DT, 3 in stock.
    await tester.tap(find.byKey(const Key('startFlash-s1-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('flashPercent-30')));
    await tester.enterText(find.byKey(const Key('flashQuantity')), '4');
    await tester.pump();
    expect(find.byKey(const Key('flashPreview')), findsNothing);
    await tester.tap(find.byKey(const Key('flashSaleGo')));
    await tester.pump();
    expect(
      find.text('El ta5fidh, el kammiya w el wa9t lazem ykounou s7a7'),
      findsOneWidget,
    );
    await tester.enterText(find.byKey(const Key('flashQuantity')), '2');
    await tester.tap(find.byKey(const Key('flashMinutes-2')));
    await tester.pump();
    expect(find.text('Soum jdid: 31.500 DT'), findsOneWidget);
    await tester.tap(find.byKey(const Key('flashSaleGo')));
    await tester.pumpAndSettle();

    final sale = db.flashSales.values.single;
    expect(sale.kind, DiscountKind.percent);
    expect(sale.value, 30);
    expect(sale.quantity, 2);
    expect(sale.endsAt.difference(sale.startedAt), const Duration(minutes: 2));
    expect(db.pinned[sale.liveId], 's1-1');

    await tester.tapAt(const Offset(180, 60));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('flashSalePanel')), findsOneWidget);
    expect(find.text('31.500 DT'), findsOneWidget);
    await tester.tap(find.byKey(const Key('flashSaleEnd')));
    await tester.pumpAndSettle();
    expect(db.flashSales[sale.id]!.endedAt, isNotNull);
    expect(find.byKey(const Key('flashSalePanel')), findsNothing);

    await tester.tap(find.byKey(const Key('endLive')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmEndLive')));
    await tester.pumpAndSettle();
  });

  testWidgets('buyer pays the sale price, then the timer ends', (tester) async {
    var now = DateTime(2026, 12, 17, 20);
    final db = FakeBackend(latency: Duration.zero, clock: () => now);
    addTearDown(db.dispose);
    // Sabbat Sami (s2) put s2-2 (55 DT) at 20% off in live l1.
    db.flashSales['f1'] = FlashSale(
      id: 'f1',
      liveId: 'l1',
      itemId: 's2-2',
      sellerId: 's2',
      kind: DiscountKind.percent,
      value: 20,
      regularPriceMillimes: 55000,
      salePriceMillimes: 44000,
      quantity: 2,
      startedAt: now,
      endsAt: now.add(const Duration(minutes: 1)),
    );
    db.pinned['l1'] = 's2-2';

    await pumpApp(tester, db, signInAsSeller: false);
    await openLives(tester);
    await tester.tap(find.byKey(const Key('live-l1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('flashSalePanel')), findsOneWidget);
    expect(find.text('44.000 DT'), findsOneWidget);
    expect(find.text('-20%'), findsOneWidget);
    expect(find.text('2 ba9in bel soum hedha'), findsOneWidget);

    await scrollTo(tester, find.byKey(const Key('buyNow')));
    await tester.tap(find.byKey(const Key('buyNow')));
    await tester.pumpAndSettle();
    await closeBuyChat(tester);
    final bought = db.purchases.values.single;
    expect(bought.priceMillimes, 44000);
    expect(bought.flashSaleId, 'f1');
    expect(find.text('1 ba9in bel soum hedha'), findsOneWidget);

    now = now.add(const Duration(seconds: 61));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('flashSalePanel')), findsNothing);
  });
}
