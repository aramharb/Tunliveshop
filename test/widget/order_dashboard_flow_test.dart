import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/share/share_service.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';

import '../support/pump_app.dart';

class _RecordingShare implements ShareService {
  final files = <String, String>{};
  final texts = <String>[];

  @override
  Future<void> shareFile({
    required String fileName,
    required String mimeType,
    required String text,
  }) async => files[fileName] = text;

  @override
  Future<void> shareText(String text, {String? subject}) async =>
      texts.add(text);
}

/// P2-02: the seller finds an order, exports what the filter shows, makes a
/// packing list, notes the order and takes one product out.
void main() {
  testWidgets('search, export, packing list, note and partial cancel', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    // The signed-in seller in tests is s1.
    db.lives['l9'] = db.lives['l1']!.copyWith(id: 'l9', sellerId: 's1');
    final buy = FakePurchaseRepository(db);
    for (final (p, item, buyer) in [
      ('p1', 's1-1', 'b1'),
      ('p2', 's1-2', 'b1'),
      ('p3', 's1-3', 'b2'),
    ]) {
      await buy.buyNow(
        purchaseId: p,
        liveId: 'l9',
        itemId: item,
        buyerId: buyer,
      );
    }
    final repo = FakeOrderRepository(db);
    final yassine = (await repo.watchBuyerOrders('b1').first).single.order;
    final other = (await repo.watchBuyerOrders('b2').first).single.order;
    await repo.checkout(
      orderId: yassine.id,
      buyerId: 'b1',
      addressId: 'a-b1-1',
    );

    final share = _RecordingShare();
    await pumpApp(
      tester,
      db,
      signInAsSeller: true,
      overrides: [shareServiceProvider.overrideWithValue(share)],
    );
    await tester.tap(find.text('Commandes'));
    await tester.pumpAndSettle();
    expect(find.byKey(Key('order-${other.id}')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('ordersSearch')), '22123');
    await tester.pumpAndSettle();
    expect(find.byKey(Key('order-${yassine.id}')), findsOneWidget);
    expect(find.byKey(Key('order-${other.id}')), findsNothing);

    await tester.tap(find.byKey(const Key('exportCsv')));
    await tester.pumpAndSettle();
    final csv = share.files.values.single;
    expect(csv.trimRight().split('\r\n'), hasLength(2));
    expect(csv, contains(formatOrderNumber(yassine.number)));

    await tester.tap(find.byKey(const Key('packingList')));
    await tester.pumpAndSettle();
    expect(share.texts.single, contains('[ ] #1'));
    expect(share.texts.single, contains('Nahj el Yasmine 12'));

    await tester.enterText(find.byKey(const Key('ordersSearch')), 'zzz');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ordersNoMatch')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('ordersSearch')), '');
    await tester.tap(find.byKey(const Key('stage-toConfirm')));
    await tester.pumpAndSettle();
    expect(find.byKey(Key('order-${yassine.id}')), findsOneWidget);

    await tester.tap(find.byKey(Key('order-${yassine.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sellerNote')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('sellerNoteField')),
      'Lef bel carton',
    );
    await tester.tap(find.byKey(const Key('sellerNoteSave')));
    await tester.pumpAndSettle();
    expect(db.orderNotes[yassine.id], 'Lef bel carton');
    expect(find.text('Lef bel carton'), findsOneWidget);

    await tester.tap(find.byKey(const Key('cancelLine-p1')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('cancelLineReason')),
      'Fih 3ib',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('cancelLineSubmit')));
    await tester.pumpAndSettle();
    final left = (await repo
        .watchOrder(orderId: yassine.id, userId: 's1')
        .first)!;
    expect(left.lines.map((l) => l.purchaseId), ['p2']);
    expect(left.order.status, OrderStatus.open);
    // One product left: no more line buttons.
    expect(find.byKey(const Key('cancelLine-p2')), findsNothing);
  });
}
