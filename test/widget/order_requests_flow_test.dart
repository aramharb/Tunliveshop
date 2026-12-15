import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order_request.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';

import '../support/pump_app.dart';

/// P2-06: the buyer asks to cancel; the seller refuses with a reason and the
/// two talk about it.
void main() {
  Future<String> sentOrder(FakeBackend db, {required String liveSeller}) async {
    db.lives['l9'] = db.lives['l1']!.copyWith(id: 'l9', sellerId: liveSeller);
    final item = liveSeller == 's1' ? 's1-1' : 's2-2';
    await FakePurchaseRepository(db)
        .buyNow(purchaseId: 'p1', liveId: 'l9', itemId: item, buyerId: 'b1');
    final repo = FakeOrderRepository(db);
    final id = (await repo.watchBuyerOrders('b1').first)
        .singleWhere((o) => o.order.liveId == 'l9')
        .order
        .id;
    await repo.checkout(orderId: id, buyerId: 'b1', addressId: 'a-b1-1');
    return id;
  }

  testWidgets('buyer asks to cancel, then withdraws', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    final id = await sentOrder(db, liveSeller: 's2');
    await pumpApp(tester, db, signInAsSeller: false);
    await tester.tap(find.text('Commandes'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('myOrder-$id')));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('requestCancel')));
    await tester.tap(find.byKey(const Key('requestCancel')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('requestSend')))
          .onPressed,
      isNull,
    );
    await tester.tap(find.byKey(const Key('reason-changedMind')));
    await tester.enterText(
      find.byKey(const Key('requestDetails')),
      'Ma 3adech n7ebha',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('requestSend')));
    await tester.pumpAndSettle();

    final request = db.orderRequests.values.single;
    expect(request.kind, RequestKind.cancelOrder);
    expect(request.reason, RequestReason.changedMind);
    await scrollTo(tester, find.byKey(Key('request-${request.id}')));
    expect(find.byKey(const Key('requestCancel')), findsNothing);
    await scrollTo(tester, find.byKey(const Key('requestWithdraw')));
    await tester.tap(find.byKey(const Key('requestWithdraw')));
    await tester.pumpAndSettle();
    expect(db.orderRequests[request.id]!.status, RequestStatus.withdrawn);
  });

  testWidgets('seller refuses with a reason and answers a message', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    final id = await sentOrder(db, liveSeller: 's1');
    await FakeOrderRepository(db).openRequest(
      requestId: 'r1',
      orderId: id,
      buyerId: 'b1',
      kind: RequestKind.cancelOrder,
      reason: RequestReason.tooSlow,
      details: 'Twallet barcha',
    );
    await pumpApp(tester, db, signInAsSeller: true);
    await tester.tap(find.text('Commandes'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('stage-requests')));
    await tester.pumpAndSettle();
    expect(find.byKey(Key('orderRequest-$id')), findsOneWidget);
    await tester.tap(find.byKey(Key('order-$id')));
    await tester.pumpAndSettle();

    await scrollTo(tester, find.byKey(const Key('requestRefuse')));
    await tester.tap(find.byKey(const Key('requestRefuse')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('requestDialogField')),
      'El commande khrajet',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('requestDialogSubmit')));
    await tester.pumpAndSettle();
    expect(db.orderRequests['r1']!.status, RequestStatus.refused);
    expect(db.orderRequests['r1']!.sellerNote, 'El commande khrajet');

    await scrollTo(tester, find.byKey(const Key('requestMessages-r1')));
    await tester.tap(find.byKey(const Key('requestMessages-r1')));
    await tester.pumpAndSettle();
    // Let the answer's snack bar go, it covers the send button.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('requestMessageField')),
      'Tawa twsel',
    );
    await tester.tap(find.byKey(const Key('requestMessageSend')));
    await tester.pumpAndSettle();
    expect(db.requestMessages.single.body, 'Tawa twsel');
    expect(find.text('Tawa twsel'), findsOneWidget);
  });
}
