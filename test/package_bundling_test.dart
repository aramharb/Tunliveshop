import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/profile/domain/delivery_address.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/shop/domain/shop.dart';

/// P4-05: the same steps as package_bundling_test.sql.
void main() {
  late FakeBackend db;
  late FakeOrderRepository repo;

  setUp(() async {
    db = FakeBackend(latency: Duration.zero);
    repo = FakeOrderRepository(db);
    db.shops['s1'] = const Shop(
      sellerId: 's1',
      name: 'Boutique',
      defaultDeliveryFeeMillimes: 8000,
      deliveryFees: {Governorate.sfax: 5000},
    );
    db.addresses['same'] = const DeliveryAddress(
      id: 'same',
      userId: 'b1',
      recipientName: 'Yassine B',
      phone: '+21622123456',
      governorate: Governorate.ariana,
      delegation: 'ariana ville ',
      street: ' nahj el yasmine 12',
    );
    db.addresses['sfax'] = const DeliveryAddress(
      id: 'sfax',
      userId: 'b1',
      recipientName: 'Yassine',
      phone: '+21622123456',
      governorate: Governorate.sfax,
      delegation: 'Sfax Ville',
      street: 'Route Gremda',
    );
    for (var n = 1; n <= 4; n++) {
      db.lives['p$n'] = db.lives['l1']!.copyWith(
        id: 'p$n',
        sellerId: 's1',
        productIds: const ['s1-1', 's1-2', 's1-3'],
      );
    }
  });
  tearDown(() => db.dispose());

  Future<String> buy(String live, String item) async {
    final bought = await FakePurchaseRepository(
      db,
    ).buyNow(purchaseId: 'x-$live', liveId: live, itemId: item, buyerId: 'b1');
    expect(bought, isA<Ok<Object?>>());
    final orders = await repo.watchBuyerOrders('b1').first;
    return orders.singleWhere((o) => o.order.liveId == live).order.id;
  }

  Future<OrderSummary> checkout(String order, String address) async {
    final result = await repo.checkout(
      orderId: order,
      buyerId: 'b1',
      addressId: address,
    );
    return (result as Ok<OrderSummary>).value;
  }

  test('orders from several lives join one package', () async {
    final o1 = await buy('p1', 's1-1');
    final o2 = await buy('p2', 's1-2');
    final o3 = await buy('p3', 's1-3');
    final o4 = await buy('p4', 's1-1');

    expect((await checkout(o1, 'a-b1-1')).order.deliveryFeeMillimes, 8000);
    final joined = await checkout(o2, 'same');
    expect(joined.order.packageLeadId, o1);
    expect(joined.order.deliveryFeeMillimes, 0);
    expect(joined.packageLeadNumber, db.orders[o1]!.number);
    final other = await checkout(o3, 'sfax');
    expect(other.order.packageLeadId, isNull);
    expect(other.order.deliveryFeeMillimes, 5000);

    await repo.confirmOrder(orderId: o1, sellerId: 's1');
    await repo.setShipment(
      orderId: o1,
      sellerId: 's1',
      carrier: 'Aramex',
      trackingNumber: 'TN1',
      packages: 1,
    );
    expect(db.orders[o2]!.trackingNumber, 'TN1');
    await checkout(o4, 'a-b1-1');
    expect(db.orders[o4]!.packageLeadId, o1);
    expect(db.orders[o4]!.trackingNumber, 'TN1');

    // The lead is cancelled: the oldest joined order leads and pays.
    await repo.cancelOrder(orderId: o1, sellerId: 's1', reason: 'test');
    expect(db.orders[o1]!.packageLeadId, isNull);
    expect(db.orders[o2]!.packageLeadId, isNull);
    expect(db.orders[o2]!.deliveryFeeMillimes, 8000);
    expect(db.orders[o4]!.packageLeadId, o2);
  });
}
