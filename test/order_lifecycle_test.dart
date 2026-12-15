import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';

import 'profile_test.dart' show failsWith;

/// P2-01: each step only from the right status; cash and settlement apart.
void main() {
  group('orderNextSteps', () {
    test('the happy path is one step at a time', () {
      expect(orderNextSteps(OrderStatus.confirmed), [OrderStatus.preparing]);
      expect(orderNextSteps(OrderStatus.preparing), [OrderStatus.ready]);
      expect(orderNextSteps(OrderStatus.ready), [OrderStatus.shipped]);
      expect(
        orderNextSteps(OrderStatus.outForDelivery),
        containsAll([OrderStatus.delivered, OrderStatus.refused]),
      );
    });

    test('nothing moves on from a closed order or one the buyer holds', () {
      for (final s in [
        OrderStatus.open,
        OrderStatus.awaitingSeller,
        OrderStatus.expired,
        OrderStatus.cancelled,
        OrderStatus.delivered,
        OrderStatus.completed,
        OrderStatus.returned,
      ]) {
        expect(orderNextSteps(s), isEmpty, reason: s.name);
      }
    });

    test('only failed and refused deliveries need a reason', () {
      expect(OrderStatus.values.where(stepNeedsNote), [
        OrderStatus.deliveryFailed,
        OrderStatus.refused,
      ]);
    });
  });

  group('withCashRules', () {
    final base = Order(
      id: 'o',
      number: 1,
      liveId: 'l',
      sellerId: 's',
      buyerId: 'b',
      createdAt: DateTime(2026),
    );

    test('expected once confirmed, not collected when refused', () {
      final confirmed = withCashRules(
        base.copyWith(status: OrderStatus.confirmed),
      );
      expect(confirmed.cashStatus, CashStatus.expected);
      expect(
        withCashRules(confirmed.copyWith(status: OrderStatus.refused))
            .cashStatus,
        CashStatus.notCollected,
      );
      expect(
        withCashRules(confirmed.copyWith(status: OrderStatus.deliveryFailed))
            .cashStatus,
        CashStatus.expected,
      );
    });

    test('collected cash never changes with the status', () {
      final got = base.copyWith(
        status: OrderStatus.returned,
        cashStatus: CashStatus.collected,
      );
      expect(withCashRules(got).cashStatus, CashStatus.collected);
    });
  });

  group('fake repository', () {
    late DateTime now;
    late FakeBackend db;
    late FakeOrderRepository orders;
    late FakePurchaseRepository purchases;
    late String id;

    Future<Result<void>> step(
      OrderStatus to, {
      String? note,
      int? cash,
      CashCollector? by,
      bool restock = false,
      String seller = 's2',
    }) => orders.advanceOrder(
      orderId: id,
      sellerId: seller,
      to: to,
      note: note,
      cashMillimes: cash,
      collectedBy: by,
      restock: restock,
    );

    setUp(() async {
      now = DateTime(2026, 12, 16, 10);
      db = FakeBackend(latency: Duration.zero, clock: () => now);
      orders = FakeOrderRepository(db);
      purchases = FakePurchaseRepository(db);
      await purchases.buyNow(
        purchaseId: 'p1',
        liveId: 'l1',
        itemId: 's2-2',
        buyerId: 'b1',
      );
      id = (await orders.watchBuyerOrders('b1').first).single.order.id;
      await orders.checkout(orderId: id, buyerId: 'b1', addressId: 'a-b1-1');
      await orders.confirmOrder(orderId: id, sellerId: 's2');
    });
    tearDown(() => db.dispose());

    test('all the way to completed, with the courier holding the cash', () async {
      expect(db.orders[id]!.cashStatus, CashStatus.expected);
      expect(
        await step(OrderStatus.shipped),
        failsWith(RuleCode.wrongOrderStatus),
      );
      expect(
        await step(OrderStatus.preparing, seller: 's3'),
        failsWith(RuleCode.notOwner),
      );
      expect(await step(OrderStatus.preparing), isA<Ok>());
      // A product being prepared is no longer passed on, nor an open purchase.
      expect(
        await purchases.passToNext(purchaseId: 'p1', sellerId: 's2'),
        failsWith(RuleCode.wrongOrderStatus),
      );
      expect(await purchases.watchOpenForSeller('s2').first, isEmpty);
      await step(OrderStatus.ready);
      await step(OrderStatus.shipped);
      expect(
        await orders.cancelOrder(
          orderId: id,
          sellerId: 's2',
          reason: 'trop tard',
        ),
        failsWith(RuleCode.wrongOrderStatus),
      );
      expect(
        await step(OrderStatus.deliveryFailed),
        failsWith(RuleCode.invalidReason),
      );
      await step(OrderStatus.deliveryFailed, note: 'Ma jawebch');
      await step(OrderStatus.outForDelivery);
      expect(
        await step(OrderStatus.delivered),
        failsWith(RuleCode.invalidCash),
      );
      expect(
        await step(
          OrderStatus.delivered,
          cash: 63000,
          by: CashCollector.courier,
        ),
        isA<Ok>(),
      );
      final delivered = db.orders[id]!;
      expect(delivered.cashStatus, CashStatus.collected);
      expect(delivered.cashCollectedMillimes, 63000);
      expect(delivered.settlementStatus, SettlementStatus.awaiting);
      expect(delivered.isActive, isTrue);

      expect(
        await orders.confirmReceipt(orderId: id, buyerId: 'b2'),
        failsWith(RuleCode.notFound),
      );
      expect(
        await orders.confirmReceipt(orderId: id, buyerId: 'b1'),
        isA<Ok>(),
      );
      expect(await orders.settleOrder(orderId: id, sellerId: 's2'), isA<Ok>());
      expect(
        await orders.settleOrder(orderId: id, sellerId: 's2'),
        failsWith(RuleCode.wrongOrderStatus),
      );
      final done = (await orders.watchOrder(orderId: id, userId: 'b1').first)!;
      expect(done.order.status, OrderStatus.completed);
      expect(done.order.isActive, isFalse);
      expect(done.order.settlementStatus, SettlementStatus.settled);
      expect(done.events.map((e) => e.status), [
        OrderStatus.open,
        OrderStatus.awaitingSeller,
        OrderStatus.confirmed,
        OrderStatus.preparing,
        OrderStatus.ready,
        OrderStatus.shipped,
        OrderStatus.deliveryFailed,
        OrderStatus.outForDelivery,
        OrderStatus.delivered,
        OrderStatus.completed,
      ]);
      expect(done.events[6].note, 'Ma jawebch');
      expect(done.events.last.actorId, 'b1');
    });

    test(
      'cash the seller took is settled at once; 7 days later it completes',
      () async {
        await step(OrderStatus.preparing);
        await step(OrderStatus.ready);
        await step(OrderStatus.shipped);
        await step(
          OrderStatus.delivered,
          cash: 63000,
          by: CashCollector.seller,
        );
        expect(db.orders[id]!.settlementStatus, SettlementStatus.settled);
        now = now.add(receiptWindow);
        final o = (await orders.watchOrder(orderId: id, userId: 's2').first)!;
        expect(o.order.status, OrderStatus.completed);
      },
    );

    test('refused, returned and restocked', () async {
      final stock = db.items['s2-2']!.stock;
      await step(OrderStatus.preparing);
      await step(OrderStatus.ready);
      await step(OrderStatus.shipped);
      await step(OrderStatus.refused, note: 'Rfadh el colis');
      expect(db.orders[id]!.cashStatus, CashStatus.notCollected);
      expect(
        await step(OrderStatus.delivered),
        failsWith(RuleCode.wrongOrderStatus),
      );
      await step(OrderStatus.returning);
      await step(OrderStatus.returned, restock: true);
      expect(db.orders[id]!.status, OrderStatus.returned);
      expect(db.orders[id]!.isActive, isFalse);
      expect(db.items['s2-2']!.stock, stock + 1);
    });

    test('the seller can cancel while preparing', () async {
      await step(OrderStatus.preparing);
      expect(
        await orders.cancelOrder(
          orderId: id,
          sellerId: 's2',
          reason: 'Tkassret',
        ),
        isA<Ok>(),
      );
      expect(db.orders[id]!.cashStatus, CashStatus.notCollected);
    });
  });
}
