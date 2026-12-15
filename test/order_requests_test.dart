import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/domain/order_dashboard.dart';
import 'package:souk_live/features/orders/domain/order_request.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';

import 'profile_test.dart' show failsWith;

/// P2-06: cancellation requests, problem reports, returns, disputes and
/// offline refunds, with the same rules as the server.
void main() {
  test('reasons fit the kind of request', () {
    expect(reasonsFor(RequestKind.report), contains(RequestReason.damaged));
    expect(
      reasonsFor(RequestKind.cancelLine),
      isNot(contains(RequestReason.damaged)),
    );
  });

  test('the report deadline follows the shop window', () {
    final order = Order(
      id: 'o',
      number: 1,
      liveId: 'l',
      sellerId: 's',
      buyerId: 'b',
      createdAt: DateTime(2026),
      status: OrderStatus.delivered,
      deliveredAt: DateTime(2026, 12, 1),
    );
    final until = reportDeadline(order, 7);
    expect(until, DateTime(2026, 12, 8));
    expect(canReport(order, until, DateTime(2026, 12, 8)), isTrue);
    expect(canReport(order, until, DateTime(2026, 12, 9)), isFalse);
    expect(reportDeadline(order, 0), isNull);
  });

  group('fake repository', () {
    late DateTime now;
    late FakeBackend db;
    late FakeOrderRepository orders;
    late String id;

    setUp(() async {
      now = DateTime(2026, 12, 16, 10);
      db = FakeBackend(latency: Duration.zero, clock: () => now);
      orders = FakeOrderRepository(db);
      final purchases = FakePurchaseRepository(db);
      await purchases.buyNow(
        purchaseId: 'p1',
        liveId: 'l1',
        itemId: 's2-2',
        buyerId: 'b1',
      );
      await purchases.buyNow(
        purchaseId: 'p2',
        liveId: 'l1',
        itemId: 's2-3',
        buyerId: 'b1',
      );
      id = (await orders.watchBuyerOrders('b1').first).single.order.id;
      await orders.checkout(orderId: id, buyerId: 'b1', addressId: 'a-b1-1');
    });
    tearDown(() => db.dispose());

    Future<Result<OrderRequest>> open(
      String requestId,
      RequestKind kind,
      RequestReason reason, {
      String buyer = 'b1',
      String? purchaseId,
      bool wantsReturn = false,
      List<String> photos = const [],
    }) => orders.openRequest(
      requestId: requestId,
      orderId: id,
      buyerId: buyer,
      kind: kind,
      reason: reason,
      details: 'Fasser chnowa sar',
      purchaseId: purchaseId,
      photoUrls: photos,
      wantsReturn: wantsReturn,
    );

    test('a product taken out at the buyer\'s request', () async {
      expect(
        await open(
          'r0',
          RequestKind.cancelLine,
          RequestReason.mistake,
          buyer: 'b2',
          purchaseId: 'p1',
        ),
        failsWith(RuleCode.notFound),
      );
      expect(
        await open(
          'r0',
          RequestKind.cancelLine,
          RequestReason.damaged,
          purchaseId: 'p1',
        ),
        failsWith(RuleCode.invalidReason),
      );
      expect(
        await open('r0', RequestKind.report, RequestReason.damaged),
        failsWith(RuleCode.wrongOrderStatus),
      );
      final r = (await open(
        'r1',
        RequestKind.cancelLine,
        RequestReason.mistake,
        purchaseId: 'p1',
      ) as Ok<OrderRequest>).value;
      expect(r.status, RequestStatus.pending);
      // A retry gives the same request; a second one waits.
      expect(
        await open(
          'r1',
          RequestKind.cancelLine,
          RequestReason.mistake,
          purchaseId: 'p1',
        ),
        isA<Ok<OrderRequest>>(),
      );
      expect(
        await open('r2', RequestKind.cancelOrder, RequestReason.changedMind),
        failsWith(RuleCode.requestOpen),
      );
      final seller = (await orders.watchSellerOrders('s2').first).singleWhere(
        (o) => o.order.id == id,
      );
      expect(seller.openRequest?.id, 'r1');
      expect(seller.hasUpdate, isTrue);
      expect(filterOrders([seller], now: now, stage: OrderStage.requests), [
        seller,
      ]);
      expect(
        await orders.answerRequest(
          requestId: 'r1',
          sellerId: 's2',
          accept: false,
          note: 'x',
        ),
        failsWith(RuleCode.invalidReason),
      );
      expect(
        await orders.answerRequest(
          requestId: 'r1',
          sellerId: 's2',
          accept: true,
        ),
        isA<Ok>(),
      );
      expect(db.orderRequests['r1']!.status, RequestStatus.resolved);
      expect(db.purchases['p1']!.status, PurchaseStatus.released);
    });

    test('a refused cancellation goes to the owner', () async {
      await open('r1', RequestKind.cancelOrder, RequestReason.changedMind);
      expect(
        await orders.escalateRequest(requestId: 'r1', buyerId: 'b1'),
        failsWith(RuleCode.wrongOrderStatus),
      );
      await orders.answerRequest(
        requestId: 'r1',
        sellerId: 's2',
        accept: false,
        note: 'Deja t7adhret',
      );
      expect(
        await orders.escalateRequest(requestId: 'r1', buyerId: 'b1'),
        isA<Ok>(),
      );
      expect(db.orderRequests['r1']!.status, RequestStatus.disputed);
      expect(db.orders[id]!.status, OrderStatus.awaitingSeller);
    });

    test('a damaged product reported, returned and refunded', () async {
      await orders.confirmOrder(orderId: id, sellerId: 's2');
      for (final to in [
        OrderStatus.preparing,
        OrderStatus.ready,
        OrderStatus.shipped,
      ]) {
        await orders.advanceOrder(orderId: id, sellerId: 's2', to: to);
      }
      await orders.advanceOrder(
        orderId: id,
        sellerId: 's2',
        to: OrderStatus.delivered,
        cashMillimes: 50000,
        collectedBy: CashCollector.courier,
      );
      expect(
        await open(
          'r0',
          RequestKind.report,
          RequestReason.damaged,
          photos: List.filled(6, 'p.jpg'),
        ),
        failsWith(RuleCode.invalidRequest),
      );
      await open(
        'r1',
        RequestKind.report,
        RequestReason.damaged,
        purchaseId: 'p1',
        wantsReturn: true,
        photos: ['p.jpg'],
      );
      await orders.sendRequestMessage(
        requestId: 'r1',
        userId: 'b1',
        body: 'Chouf el taswira',
      );
      await orders.sendRequestMessage(
        requestId: 'r1',
        userId: 'b2',
        body: 'hack',
      );
      expect(
        (await orders.watchRequestMessages(requestId: 'r1', userId: 's2').first)
            .map((m) => m.body),
        ['Chouf el taswira'],
      );
      expect(
        await orders.watchRequestMessages(requestId: 'r1', userId: 'b2').first,
        isEmpty,
      );
      await orders.answerRequest(
        requestId: 'r1',
        sellerId: 's2',
        accept: true,
        note: 'Rajja3ha',
      );
      expect(db.orderRequests['r1']!.status, RequestStatus.accepted);
      expect(db.orders[id]!.status, OrderStatus.returning);
      expect(
        await orders.resolveRequest(
          requestId: 'r1',
          sellerId: 's2',
          refundMillimes: 999999,
        ),
        failsWith(RuleCode.invalidRequest),
      );
      expect(
        await orders.resolveRequest(
          requestId: 'r1',
          sellerId: 's2',
          refundMillimes: 20000,
        ),
        isA<Ok>(),
      );
      expect(db.orderRequests['r1']!.refundMillimes, 20000);
      expect(db.orderRequests['r1']!.status, RequestStatus.resolved);
    });

    test('no report once the return window is over', () async {
      db.orders[id] = db.orders[id]!.copyWith(
        status: OrderStatus.completed,
        deliveredAt: now.subtract(const Duration(days: 8)),
      );
      expect(
        await open('r1', RequestKind.report, RequestReason.missing),
        failsWith(RuleCode.returnWindowClosed),
      );
    });
  });
}
