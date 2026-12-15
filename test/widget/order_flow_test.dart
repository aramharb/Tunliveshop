import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('buyer sees the running order total and its lines', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);
    await tester.tap(find.byKey(const Key('live-l1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('currentOrder')), findsNothing);

    await tester.tap(find.byKey(const Key('buyNow')));
    await tester.pumpAndSettle();
    expect(find.text('1 produit · 120.000 DT'), findsOneWidget);

    await tester.tap(find.byKey(const Key('currentOrder')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('orderSheet')), findsOneWidget);
    expect(find.text('Commande FRP-10001'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('orderSubtotal'))).data,
      '120.000 DT',
    );
  });

  testWidgets('seller sees orders by live and by buyer', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    db.lives['l9'] = db.lives['l1']!.copyWith(
      id: 'l9',
      sellerId: 's1',
      title: 'Live Lina',
      status: LiveStatus.ended,
    );
    final at = DateTime(2026, 12, 15, 20);
    var n = 0;
    void sold(String item, String buyer, int price) =>
        db.purchases['p${++n}'] = Purchase(
          id: 'p$n',
          liveId: 'l9',
          itemId: item,
          buyerId: buyer,
          sellerId: 's1',
          priceMillimes: price,
          position: 1,
          status: PurchaseStatus.reserved,
          createdAt: at.add(Duration(minutes: n)),
        );
    sold('s1-1', 'b2', 30000);
    sold('s1-2', 'b2', 12000);
    sold('s1-3', 'b1', 8000);

    await pumpApp(tester, db, signInAsSeller: true);
    await tester.tap(find.text('Studio'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('openOrders')));
    await tester.tap(find.byKey(const Key('openOrders')));
    await tester.pumpAndSettle();
    expect(find.text('Live Lina'), findsOneWidget);
    expect(find.text('2 commandes · 50.000 DT'), findsOneWidget);

    await tester.tap(find.byKey(const Key('ordersByBuyer')));
    await tester.pumpAndSettle();
    expect(find.text('Mariem'), findsWidgets);
    expect(find.text('1 commande · 42.000 DT'), findsOneWidget);
    expect(find.text('1 commande · 8.000 DT'), findsOneWidget);
  });
}
