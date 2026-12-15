import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';

/// P2-05: the delivery path and the "changed since you looked" mark.
void main() {
  group('orderTrack', () {
    List<TrackState> states(OrderStatus s) => [
      for (final (_, state) in orderTrack(s)!) state,
    ];

    test('steps before are done, the order is on its own step', () {
      expect(states(OrderStatus.shipped), [
        TrackState.done,
        TrackState.done,
        TrackState.done,
        TrackState.done,
        TrackState.current,
        TrackState.todo,
        TrackState.todo,
        TrackState.todo,
      ]);
      expect(states(OrderStatus.open), everyElement(TrackState.todo));
      expect(states(OrderStatus.completed), everyElement(TrackState.done));
    });

    test('a failed attempt is a problem on the way to the buyer', () {
      final track = orderTrack(OrderStatus.deliveryFailed)!;
      expect(
        track.singleWhere((t) => t.$2 == TrackState.problem).$1,
        OrderStatus.outForDelivery,
      );
    });

    test('orders off the path have no track', () {
      for (final s in [
        OrderStatus.cancelled,
        OrderStatus.expired,
        OrderStatus.refused,
        OrderStatus.returning,
        OrderStatus.returned,
      ]) {
        expect(orderTrack(s), isNull, reason: s.name);
      }
    });
  });

  group('hasUnseenUpdate', () {
    final at = DateTime(2026, 12, 16, 10);
    OrderEvent e(OrderStatus s, String? actor, [int minutes = 0]) => OrderEvent(
      orderId: 'o',
      status: s,
      at: at.add(Duration(minutes: minutes)),
      actorId: actor,
    );

    test('news is what someone else did after the last look', () {
      final events = [
        e(OrderStatus.open, null),
        e(OrderStatus.awaitingSeller, 'b', 1),
        e(OrderStatus.confirmed, 's', 2),
      ];
      expect(hasUnseenUpdate(events, 'b', null), isTrue);
      expect(
        hasUnseenUpdate(events, 'b', at.add(const Duration(minutes: 2))),
        isFalse,
      );
      // The seller sees the buyer's checkout as news.
      expect(hasUnseenUpdate(events.take(2), 's', null), isTrue);
      // A buyer's own actions and the order opening are not.
      expect(hasUnseenUpdate(events.take(2), 'b', null), isFalse);
    });

    test('changes made by the server count', () {
      expect(
        hasUnseenUpdate([e(OrderStatus.expired, null)], 'b', null),
        isTrue,
      );
    });
  });

  test('the fake keeps a mark per person', () async {
    final db = FakeBackend(
      latency: Duration.zero,
      clock: () => DateTime(2026, 12, 16, 10),
    );
    addTearDown(db.dispose);
    final orders = FakeOrderRepository(db);
    await FakePurchaseRepository(db)
        .buyNow(purchaseId: 'p1', liveId: 'l1', itemId: 's2-2', buyerId: 'b1');
    final id = (await orders.watchBuyerOrders('b1').first).single.order.id;
    await orders.checkout(orderId: id, buyerId: 'b1', addressId: 'a-b1-1');
    Future<bool> buyerSees() async =>
        (await orders.watchBuyerOrders('b1').first).single.hasUpdate;
    Future<bool> sellerSees() async =>
        (await orders.watchSellerOrders('s2').first)
            .singleWhere((o) => o.order.id == id)
            .hasUpdate;

    expect(await buyerSees(), isFalse);
    expect(await sellerSees(), isTrue);
    await orders.markOrderSeen(orderId: id, userId: 's2');
    expect(await sellerSees(), isFalse);
    // Someone else's order is left alone.
    await orders.markOrderSeen(orderId: id, userId: 'b2');
    expect(db.orderReads.keys, [(id, 's2')]);

    await orders.confirmOrder(orderId: id, sellerId: 's2');
    expect(await buyerSees(), isTrue);
    expect(await sellerSees(), isFalse);
    await orders.markOrderSeen(orderId: id, userId: 'b1');
    expect(await buyerSees(), isFalse);
  });
}
