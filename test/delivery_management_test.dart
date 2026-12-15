import 'dart:convert';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/presentation/shipping_label.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/shop/domain/shop.dart';
import 'package:souk_live/features/shop/domain/shop_rules.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

import 'profile_test.dart' show failsWith;

/// P2-03: free delivery, shipment details, labels and cash settlement.
void main() {
  group('checkoutFee', () {
    const shop = Shop(
      sellerId: 's',
      name: 'Fripe',
      deliveryFees: {Governorate.ariana: 8000},
      freeDeliveryFromMillimes: 100000,
    );

    test('free from the threshold, the governorate fee below it', () {
      expect(checkoutFee(shop, Governorate.ariana, 100000), 0);
      expect(checkoutFee(shop, Governorate.ariana, 99999), 8000);
      expect(checkoutFee(shop, Governorate.tunis, 20000), 7000);
    });

    test('never free without a threshold', () {
      final paid = shop.copyWith(freeDeliveryFromMillimes: null);
      expect(checkoutFee(paid, Governorate.ariana, 9000000), 8000);
    });

    test('the threshold is checked', () {
      expect(validateShop(shop), isA<Ok<Shop>>());
      for (final bad in [0, maxFreeDeliveryFromMillimes + 1]) {
        expect(
          validateShop(shop.copyWith(freeDeliveryFromMillimes: bad)),
          failsWith(RuleCode.invalidFee),
        );
      }
    });
  });

  group('cashSummary', () {
    Order order(String id, {CashStatus? cash, SettlementStatus? settle}) =>
        Order(
          id: id,
          number: 1,
          liveId: 'l',
          sellerId: 's',
          buyerId: 'b',
          createdAt: DateTime(2026),
          deliveryFeeMillimes: 7000,
          cashStatus: cash ?? CashStatus.none,
          cashCollectedMillimes: cash == CashStatus.collected ? 50000 : null,
          settlementStatus: settle ?? SettlementStatus.none,
        );
    OrderSummary s(Order o) =>
        OrderSummary(order: o, lines: const [], buyerName: 'b', liveTitle: 'l');

    test('adds what is expected, held by the courier and settled', () {
      final got = cashSummary([
        s(order('a', cash: CashStatus.expected)),
        s(
          order(
            'b',
            cash: CashStatus.collected,
            settle: SettlementStatus.awaiting,
          ),
        ),
        s(
          order(
            'c',
            cash: CashStatus.collected,
            settle: SettlementStatus.settled,
          ),
        ),
        s(order('d', cash: CashStatus.notCollected)),
      ]);
      expect(got.expectedMillimes, 7000);
      expect(got.awaitingMillimes, 50000);
      expect(got.awaitingCount, 1);
      expect(got.settledMillimes, 50000);
    });
  });

  group('fake repository', () {
    late FakeBackend db;
    late FakeOrderRepository orders;
    late String id;

    setUp(() async {
      db = FakeBackend(
        latency: Duration.zero,
        clock: () => DateTime(2026, 12, 16, 10),
      );
      orders = FakeOrderRepository(db);
      await FakePurchaseRepository(
        db,
      ).buyNow(purchaseId: 'p1', liveId: 'l1', itemId: 's2-2', buyerId: 'b1');
      id = (await orders.watchBuyerOrders('b1').first).single.order.id;
      await orders.checkout(orderId: id, buyerId: 'b1', addressId: 'a-b1-1');
    });
    tearDown(() => db.dispose());

    Future<Result<void>> ship({
      String seller = 's2',
      String carrier = 'Aramex',
      int packages = 2,
    }) => orders.setShipment(
      orderId: id,
      sellerId: seller,
      carrier: carrier,
      trackingNumber: ' TN123 ',
      packages: packages,
    );

    test(
      'shipment from confirmation, by the seller, 1 to 10 packages',
      () async {
        expect(await ship(), failsWith(RuleCode.wrongOrderStatus));
        await orders.confirmOrder(orderId: id, sellerId: 's2');
        expect(await ship(seller: 's3'), failsWith(RuleCode.notOwner));
        expect(await ship(packages: 0), failsWith(RuleCode.invalidShipment));
        expect(await ship(packages: 11), failsWith(RuleCode.invalidShipment));
        expect(
          await ship(carrier: 'x' * 61),
          failsWith(RuleCode.invalidShipment),
        );
        expect(await ship(), isA<Ok>());
        final o = db.orders[id]!;
        expect(
          (o.carrier, o.trackingNumber, o.packageCount),
          ('Aramex', 'TN123', 2),
        );
        expect(shipmentRef(o, 2), '${formatOrderNumber(o.number)}-2');
      },
    );

    test('a settlement takes awaiting orders once, with the total', () async {
      await orders.confirmOrder(orderId: id, sellerId: 's2');
      Future<Result<Settlement>> record() => orders.recordSettlement(
        sellerId: 's2',
        orderIds: [id, id],
        reference: 'VIR-42',
      );
      expect(await record(), failsWith(RuleCode.wrongOrderStatus));
      for (final to in [
        OrderStatus.preparing,
        OrderStatus.ready,
        OrderStatus.shipped,
        OrderStatus.outForDelivery,
      ]) {
        await orders.advanceOrder(orderId: id, sellerId: 's2', to: to);
      }
      await orders.advanceOrder(
        orderId: id,
        sellerId: 's2',
        to: OrderStatus.delivered,
        cashMillimes: 63000,
        collectedBy: CashCollector.courier,
      );
      expect(
        await orders.recordSettlement(sellerId: 's3', orderIds: [id]),
        failsWith(RuleCode.notOwner),
      );
      final got = await record();
      final settlement = (got as Ok<Settlement>).value;
      expect(settlement.amountMillimes, 63000);
      expect(settlement.orderCount, 1);
      expect(settlement.reference, 'VIR-42');
      expect(db.orders[id]!.settlementStatus, SettlementStatus.settled);
      expect(db.orders[id]!.settlementId, settlement.id);
      expect(await record(), failsWith(RuleCode.wrongOrderStatus));
      expect(await orders.watchSettlements('s2').first, [settlement]);
      expect(await orders.watchSettlements('s3').first, isEmpty);
    });

    test('labels: one PDF page per package', () async {
      await orders.confirmOrder(orderId: id, sellerId: 's2');
      await ship(packages: 3);
      final summary = (await orders
          .watchOrder(orderId: id, userId: 's2')
          .first)!;
      final bytes = await shippingLabelsPdf(
        lookupAppLocalizations(const Locale('aeb')),
        summary,
      );
      expect(latin1.decode(bytes.sublist(0, 4)), '%PDF');
      final text = latin1.decode(bytes);
      expect(RegExp(r'/Type\s*/Page\b').allMatches(text).length, 3);
    });
  });
}
