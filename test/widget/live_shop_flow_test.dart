import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('seller pins from the shop, goes next, unpins, imports', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: true);

    await tester.tap(find.text('Go Live'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('newLive')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('newLiveTitle')), 'Shop');
    await scrollTo(tester, find.byKey(const Key('liveChooseProducts')));
    await tester.tap(find.byKey(const Key('liveChooseProducts')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pick-s1-1')));
    await tester.tap(find.byKey(const Key('pick-s1-2')));
    await tester.tap(find.byKey(const Key('pickDone')));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('newLiveCreate')));
    await tester.tap(find.byKey(const Key('newLiveCreate')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('goLive')));
    await tester.pumpAndSettle();
    final liveId = db.lives.values.singleWhere((l) => l.sellerId == 's1').id;

    // The shop opens over the video; the seller pins the second product.
    await tester.tap(find.byKey(const Key('openLiveShop')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('shopItem-s1-3')), findsNothing);
    await tester.tap(find.byKey(const Key('pin-s1-2')));
    await tester.pumpAndSettle();
    expect(db.pinned[liveId], 's1-2');

    // Import a product from the stock.
    await tester.tap(find.byKey(const Key('liveShopImport')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pick-s1-3')));
    await tester.tap(find.byKey(const Key('pickDone')));
    await tester.pumpAndSettle();
    expect(db.lives[liveId]!.productIds, ['s1-1', 's1-2', 's1-3']);
    await tester.scrollUntilVisible(
      find.byKey(const Key('shopItem-s1-3')),
      100,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('shopList-buyNow')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.byKey(const Key('shopItem-s1-3')), findsOneWidget);

    // Search by code.
    await tester.enterText(find.byKey(const Key('liveShopSearch')), '#1');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('shopItem-s1-1')), findsOneWidget);
    expect(find.byKey(const Key('shopItem-s1-2')), findsNothing);

    await tester.tapAt(const Offset(180, 60));
    await tester.pumpAndSettle();

    // Next goes to s1-3, then wraps to s1-1; the chip unpins.
    await tester.tap(find.byKey(const Key('nextProduct')));
    await tester.pumpAndSettle();
    expect(db.pinned[liveId], 's1-3');
    await tester.tap(find.byKey(const Key('nextProduct')));
    await tester.pumpAndSettle();
    expect(db.pinned[liveId], 's1-1');
    await tester.tap(find.byKey(const Key('unpinItem')));
    await tester.pumpAndSettle();
    expect(db.pinned[liveId], isNull);

    await tester.tap(find.byKey(const Key('endLive')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmEndLive')));
    await tester.pumpAndSettle();
  });

  testWidgets('buyer buys a product that is not on show', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);

    await openLives(tester);
    await tester.tap(find.byKey(const Key('live-l1')));
    await tester.pumpAndSettle();
    expect(db.pinned['l1'], 's2-1');
    await tester.tap(find.byKey(const Key('openLiveShop')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pin-s2-3')), findsNothing);
    await tester.enterText(find.byKey(const Key('liveShopSearch')), 'botte');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('buy-s2-3')));
    await tester.pumpAndSettle();
    await closeBuyChat(tester);

    final bought = db.purchases.values.single;
    expect(bought.itemId, 's2-3');
    expect(bought.status, PurchaseStatus.reserved);
    expect(db.items['s2-3']!.stock, 1);
    expect(find.textContaining('1 mawjoudin'), findsOneWidget);
  });
}
