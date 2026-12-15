import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/auctions/data/fake_auction_repository.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/profile/domain/delivery_address.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

import 'profile_test.dart' show failsWith;

void main() {
  late DateTime now;
  late FakeBackend db;
  late FakePurchaseRepository purchases;
  late FakeAuctionRepository auctions;
  late FakeOrderRepository orders;

  setUp(() {
    now = DateTime(2026, 12, 15, 20);
    db = FakeBackend(latency: Duration.zero, clock: () => now);
    purchases = FakePurchaseRepository(db);
    auctions = FakeAuctionRepository(db);
    orders = FakeOrderRepository(db);
    db.items['s2-4'] = db.items['s2-4']!.copyWith(
      sellingMethod: SellingMethod.auction,
      priceMillimes: 20000,
    );
  });
  tearDown(() => db.dispose());

  Future<Purchase> buy(String item, String buyer) async {
    now = now.add(const Duration(seconds: 1));
    final r = await purchases.buyNow(
      purchaseId: '$buyer-$item',
      liveId: 'l1',
      itemId: item,
      buyerId: buyer,
    );
    return (r as Ok<Purchase>).value;
  }

  Future<void> winAuction(String buyer, int amount) async {
    final a = (await auctions.startAuction(
      callerId: 's2',
      liveId: 'l1',
      itemId: 's2-4',
      startPriceMillimes: 20000,
      minIncrementMillimes: 1000,
      duration: const Duration(seconds: 30),
      mode: AuctionMode.standard,
    ) as Ok<Auction>).value;
    await auctions.placeBid(
      bidId: 'bid-$buyer',
      auctionId: a.id,
      bidderId: buyer,
      amountMillimes: amount,
    );
    now = now.add(const Duration(seconds: 31));
    await auctions.closeAuction(a.id);
  }

  Future<OrderSummary?> myOrder(String buyer) =>
      orders.watchMyOrderInLive(buyerId: buyer, liveId: 'l1').first;

  test(
    '2 purchases + 1 auction win make one order with the right subtotal',
    () async {
      await buy('s2-2', 'b1');
      await buy('s2-3', 'b1');
      await winAuction('b1', 21000);

      final order = (await myOrder('b1'))!;
      expect(order.itemCount, 3);
      expect(order.subtotalMillimes, 55000 + 95000 + 21000);
      expect(order.lines.map((l) => l.code), [2, 3, 4]);
      expect(order.lines.last.method, SellingMethod.auction);
      expect(order.order.sellerId, 's2');
      expect(order.order.number, 10001);
      expect(formatOrderNumber(order.order.number), 'FRP-10001');
      expect(db.orders, hasLength(1));
    },
  );

  test('no order before the first reservation; one per buyer', () async {
    expect(await myOrder('b1'), isNull);
    await buy('s2-2', 'b1');
    await buy('s2-2', 'b2');
    final first = (await myOrder('b1'))!;
    final second = (await myOrder('b2'))!;
    expect(first.order.id, isNot(second.order.id));
    expect(second.order.number, 10002);
    expect(second.subtotalMillimes, 55000);
  });

  test('a backup is not in the order; passing to it moves the line', () async {
    await buy('s2-1', 'b1'); // stock 1: b1 reserved
    final backup = await buy('s2-1', 'b2'); // b2 waits in line
    expect(backup.status, PurchaseStatus.backup);
    expect(await myOrder('b2'), isNull);

    await purchases.passToNext(purchaseId: 'b1-s2-1', sellerId: 's2');
    expect(await myOrder('b1'), isNull);
    final moved = (await myOrder('b2'))!;
    expect(moved.subtotalMillimes, 120000);
  });

  test('seller sees orders grouped by live and by buyer', () async {
    await buy('s2-2', 'b2');
    await buy('s2-3', 'b1');
    await buy('s2-2', 'b1');
    final all = await orders.watchSellerOrders('s2').first;
    expect(all, hasLength(2));
    expect(ordersByLive(all).keys, ['l1']);
    final byBuyer = ordersByBuyer(all);
    expect(byBuyer.keys, ['b2', 'b1']); // Mariem, then Yassine
    expect(byBuyer['b1']!.single.subtotalMillimes, 95000 + 55000);
    expect(await orders.watchSellerOrders('s3').first, isEmpty);
  });

  group('COD checkout (P1-11)', () {
    Future<Result<OrderSummary>> checkout(
      String orderId, {
      String buyer = 'b1',
      String address = 'a-b1-1',
    }) => orders.checkout(orderId: orderId, buyerId: buyer, addressId: address);

    test('total = subtotal + the shop fee for the governorate; sent to the '
        'seller', () async {
      await buy('s2-2', 'b1');
      await winAuction('b1', 21000);
      final id = (await myOrder('b1'))!.order.id;
      final sent = (await checkout(id) as Ok<OrderSummary>).value;
      // Sabbat Sami: 8 DT anywhere but Sfax; Yassine lives in Ariana.
      expect(sent.order.deliveryFeeMillimes, 8000);
      expect(sent.totalMillimes, 55000 + 21000 + 8000);
      expect(sent.order.status, OrderStatus.awaitingSeller);
      expect(sent.order.delivery!.recipientName, 'Yassine');
      expect(sent.order.delivery!.governorate, Governorate.ariana);
      expect(sent.order.checkedOutAt, now);

      // Sending twice is refused.
      expect(await checkout(id), failsWith(RuleCode.orderNotOpen));
    });

    test('the governorate fee applies; the address is copied', () async {
      db.addresses['a-sfax'] = const DeliveryAddress(
        id: 'a-sfax',
        userId: 'b1',
        recipientName: 'Yassine',
        phone: '+21622123456',
        governorate: Governorate.sfax,
        delegation: 'Sfax Ville',
        street: 'Route Gremda km 4',
      );
      await buy('s2-2', 'b1');
      final id = (await myOrder('b1'))!.order.id;
      final sent =
          (await checkout(id, address: 'a-sfax') as Ok<OrderSummary>).value;
      expect(sent.totalMillimes, 55000 + 5000);
      db.addresses.remove('a-sfax');
      expect(
        (await myOrder('b1'))!.order.delivery!.street,
        'Route Gremda km 4',
      );
    });

    test("someone else's order or address is refused", () async {
      await buy('s2-2', 'b1');
      await buy('s2-3', 'b2');
      final id = (await myOrder('b1'))!.order.id;
      expect(await checkout(id, buyer: 'b2'), failsWith(RuleCode.notFound));
      final other = (await myOrder('b2'))!.order.id;
      expect(await checkout(other, buyer: 'b2'), failsWith(RuleCode.notFound));
      expect(db.orders[id]!.status, OrderStatus.open);
    });

    test('a product added after checkout reopens the order for a new '
        'confirmation', () async {
      await buy('s2-2', 'b1');
      final id = (await myOrder('b1'))!.order.id;
      await checkout(id);
      await buy('s2-3', 'b1');
      final reopened = (await myOrder('b1'))!;
      expect(reopened.order.status, OrderStatus.open);
      expect(reopened.subtotalMillimes, 55000 + 95000);
      final again = (await checkout(id) as Ok<OrderSummary>).value;
      expect(again.order.confirmedSubtotalMillimes, 150000);
    });
  });
}
