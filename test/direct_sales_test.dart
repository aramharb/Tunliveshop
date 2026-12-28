import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/analytics/domain/seller_analytics.dart';
import 'package:souk_live/features/coupons/data/fake_coupon_repository.dart';
import 'package:souk_live/features/finance/domain/finance.dart';
import 'package:souk_live/features/messages/data/fake_message_repository.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/features/notifications/presentation/notifications_screen.dart';
import 'package:souk_live/features/offers/data/fake_offer_repository.dart';
import 'package:souk_live/features/offers/domain/price_offer.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/seller_items/data/fake_item_repository.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

import 'profile_test.dart' show failsWith;

/// ADR 0021: buying and price offers outside a live, same rules and codes as
/// `buy_direct`, `make_direct_offer` and `answer_offer`
/// (supabase/tests/direct_sales_test.sql).
void main() {
  late FakeBackend db;
  late FakeOrderRepository orders;
  late FakeOfferRepository offers;
  late DateTime now;

  setUp(() {
    now = DateTime(2026, 12, 28, 20);
    db = FakeBackend(latency: Duration.zero, clock: () => now);
    orders = FakeOrderRepository(db);
    offers = FakeOfferRepository(db);
    // The seed gives an address to b1 only.
    db.addresses['a-b2-1'] = db.addresses['a-b1-1']!.copyWith(
      id: 'a-b2-1',
      userId: 'b2',
    );
  });
  tearDown(() => db.dispose());

  // s2-2 is 55 DT (4 in stock), s2-1 is 120 DT (1 in stock).
  Future<Result<OrderSummary>> buy(
    String id, {
    String buyer = 'b1',
    String item = 's2-2',
    int? price,
    int total = 1000000,
    String? coupon,
  }) => orders.buyDirect(
    purchaseId: id,
    buyerId: buyer,
    itemId: item,
    addressId: 'a-$buyer-1',
    expectedPriceMillimes: price ?? db.items[item]!.priceMillimes,
    expectedTotalMillimes: total,
    couponCode: coupon,
  );

  Future<Result<PriceOffer>> offer(
    String id,
    int amount, {
    String buyer = 'b1',
    String item = 's2-2',
    int? price,
  }) => offers.makeDirect(
    offerId: id,
    buyerId: buyer,
    itemId: item,
    amountMillimes: amount,
    expectedPriceMillimes: price ?? db.items[item]!.priceMillimes,
  );

  Future<Result<PriceOffer>> answer(
    String id,
    String by,
    OfferAnswer answer, [
    int? counter,
  ]) => offers.answer(
    offerId: id,
    callerId: by,
    answer: answer,
    counterMillimes: counter,
  );

  int stock(String item) => db.items[item]!.stock;

  void expectNothingHeld() {
    expect(db.purchases, isEmpty);
    expect(db.orders, isEmpty);
  }

  group('buying', () {
    test('sends one order to the seller, with the fee', () async {
      final order = (await buy('p1') as Ok<OrderSummary>).value;
      expect(order.order.liveId, isNull);
      expect(order.order.status, OrderStatus.awaitingSeller);
      expect(order.order.deliveryFeeMillimes, isNotNull);
      expect(order.subtotalMillimes, 55000);
      expect(stock('s2-2'), 3);

      final toBuyer = db.notifications
          .where((n) => n.userId == 'b1')
          .where((n) => n.kind == NotificationKind.purchaseConfirmed)
          .single;
      expect(toBuyer.data['live_id'], isNull);
      expect(
        notificationTarget(toBuyer),
        AppRoutes.orderFor(order.order.id),
      );
      // The seller hears of the order, not of a line of buyers.
      final toSeller = db.notifications.where((n) => n.userId == 's2');
      expect(
        toSeller.map((n) => n.kind),
        isNot(contains(NotificationKind.buyRequest)),
      );
      expect(
        toSeller.map((n) => n.kind),
        contains(NotificationKind.orderUpdate),
      );
    });

    test('a double tap is one order', () async {
      final both = await Future.wait([buy('p1'), buy('p1')]);
      final ids = [
        for (final r in both) (r as Ok<OrderSummary>).value.order.id,
      ];
      expect(ids.toSet(), hasLength(1));
      expect(db.orders, hasLength(1));
      expect(stock('s2-2'), 3);
      expect(await buy('p1', buyer: 'b2'), failsWith(RuleCode.notOwner));
    });

    test('the last piece goes to one buyer, the other is sold out', () async {
      final both = await Future.wait([
        buy('p1', item: 's2-1'),
        buy('p2', buyer: 'b2', item: 's2-1'),
      ]);
      expect(both.whereType<Ok<OrderSummary>>(), hasLength(1));
      expect(both.last, failsWith(RuleCode.soldOut));
      expect(stock('s2-1'), 0);
      expect(db.purchases, hasLength(1));
    });

    test('a blocked buyer, either way', () async {
      db.blocks.add(('s2', 'b1'));
      expect(await buy('p1'), failsWith(RuleCode.blocked));
      db.blocks
        ..clear()
        ..add(('b1', 's2'));
      expect(await buy('p1'), failsWith(RuleCode.blocked));
      expectNothingHeld();
    });

    test('auctions, own, live-only and hidden products are refused', () async {
      final item = db.items['s2-2']!;
      db.addresses['a-s2-1'] = db.addresses['a-b1-1']!.copyWith(
        id: 'a-s2-1',
        userId: 's2',
      );
      expect(await buy('p1', buyer: 's2'), failsWith(RuleCode.notForSale));
      for (final changed in [
        item.copyWith(sellingMethod: SellingMethod.auction),
        item.copyWith(liveOnly: true),
        item.copyWith(status: ItemStatus.values.last),
      ]) {
        db.items['s2-2'] = changed;
        expect(await buy('p1'), failsWith(RuleCode.notForSale));
        expect(await offer('o1', 40000), failsWith(RuleCode.notForSale));
      }
      expectNothingHeld();
      expect(db.offers, isEmpty);
    });

    test('a changed price or a higher total holds nothing', () async {
      expect(
        await buy('p1', price: 50000),
        failsWith(RuleCode.priceChanged),
      );
      expect(
        await buy('p1', total: 55000 - 1),
        failsWith(RuleCode.priceChanged),
      );
      expectNothingHeld();
      expect(stock('s2-2'), 4);
      // The same page can confirm the new total with the same id.
      expect(await buy('p1'), isA<Ok<OrderSummary>>());
    });

    test('one waiting order per product, a new one once confirmed', () async {
      final first = (await buy('p1') as Ok<OrderSummary>).value;
      expect(await buy('p2'), failsWith(RuleCode.alreadyOrdered));
      await orders.confirmOrder(orderId: first.order.id, sellerId: 's2');
      expect(await buy('p2'), isA<Ok<OrderSummary>>());
      expect(db.orders, hasLength(2));
    });

    test('a bad coupon holds nothing', () async {
      expect(await buy('p1', coupon: 'NOPE'), isA<Err<OrderSummary>>());
      expect(
        await FakeCouponRepository(db)
            .previewDirect(buyerId: 'b1', itemId: 's2-2', code: 'NOPE'),
        isA<Err<int>>(),
      );
      expectNothingHeld();
    });

    test('a live order of the same buyer stays apart', () async {
      await FakePurchaseRepository(db).buyNow(
        purchaseId: 'live',
        liveId: 'l1',
        itemId: 's2-3',
        buyerId: 'b1',
      );
      await buy('p1');
      final mine = await orders.watchBuyerOrders('b1').first;
      expect(mine, hasLength(2));
      expect(mine.map((o) => o.itemCount), everyElement(1));
    });

    test('the seller cancels the order, never passes the buyer', () async {
      await buy('p1');
      expect(
        await FakePurchaseRepository(db)
            .passToNext(purchaseId: 'p1', sellerId: 's2'),
        failsWith(RuleCode.lastLine),
      );
      expect(db.purchases['p1']!.status, PurchaseStatus.reserved);
    });
  });

  group('offers', () {
    test('accepted: the order has the agreed price', () async {
      await offer('o1', 40000);
      expect(stock('s2-2'), 4, reason: 'an offer holds nothing');
      final accepted =
          (await answer('o1', 's2', OfferAnswer.accept) as Ok<PriceOffer>)
              .value;
      expect(stock('s2-2'), 3);
      // Again: the same answer, not a second piece.
      expect(await answer('o1', 's2', OfferAnswer.accept), isA<Ok<void>>());
      expect(stock('s2-2'), 3);

      final orderId = db.purchases[accepted.purchaseId]!.orderId!;
      expect(db.orders[orderId]!.status, OrderStatus.open);
      final sent = await orders.checkout(
        orderId: orderId,
        buyerId: 'b1',
        addressId: 'a-b1-1',
      );
      expect(sent, isA<Ok<OrderSummary>>());
      expect((sent as Ok<OrderSummary>).value.subtotalMillimes, 40000);
    });

    test('accepted but not confirmed: expires, the piece returns', () async {
      await offer('o1', 40000);
      final accepted =
          (await answer('o1', 's2', OfferAnswer.accept) as Ok<PriceOffer>)
              .value;
      final orderId = db.purchases[accepted.purchaseId]!.orderId!;
      final mine = await orders.watchBuyerOrders('b1').first;
      expect(mine.single.confirmBy, now.add(orderConfirmWindow));

      now = now.add(orderConfirmWindow);
      await orders.watchBuyerOrders('b1').first;
      expect(db.orders[orderId]!.status, OrderStatus.expired);
      expect(
        db.purchases[accepted.purchaseId]!.status,
        PurchaseStatus.released,
      );
      expect(stock('s2-2'), 4);
    });

    test('every step is a message, and answers follow turns', () async {
      await offer('o1', 40000);
      expect(
        await answer('o1', 'b1', OfferAnswer.accept),
        failsWith(RuleCode.offerClosed),
      );
      expect(
        await answer('o1', 's2', OfferAnswer.counter, 30000),
        failsWith(RuleCode.invalidOffer),
      );
      expect(
        await answer('o1', 's2', OfferAnswer.counter, 50000),
        isA<Ok<PriceOffer>>(),
      );
      expect(
        await answer('o1', 'b1', OfferAnswer.accept),
        isA<Ok<PriceOffer>>(),
      );
      final thread = await FakeMessageRepository(db)
          .watchThread('b1', 's2')
          .first;
      expect(thread.map((m) => m.offerEvent), [
        OfferEvent.made,
        OfferEvent.countered,
        OfferEvent.accepted,
      ]);
      expect(thread.map((m) => m.senderId), ['b1', 's2', 'b1']);
      expect(db.purchases.values.single.priceMillimes, 50000);

      // Each offer notification opens the thread with the other person.
      for (final n in db.notifications) {
        if (n.kind != NotificationKind.offerReceived &&
            n.kind != NotificationKind.offerAnswered) {
          continue;
        }
        expect(
          notificationTarget(n),
          AppRoutes.threadWith(n.userId == 's2' ? 'b1' : 's2'),
        );
      }
    });

    test('one open offer per product; an expired one gives way', () async {
      await offer('o1', 40000);
      expect(
        await offer('o2', 41000),
        failsWith(RuleCode.offerAlreadyOpen),
      );
      now = now.add(offerLifetime);
      expect(
        await answer('o1', 's2', OfferAnswer.accept),
        failsWith(RuleCode.offerClosed),
      );
      expect(await offer('o2', 41000), isA<Ok<PriceOffer>>());
      expect(db.offers['o1']!.status, OfferStatus.withdrawn);
    });

    test('a price now at or under the agreed one is not accepted', () async {
      await offer('o1', 40000);
      db.items['s2-2'] = db.items['s2-2']!.copyWith(priceMillimes: 40000);
      expect(
        await answer('o1', 's2', OfferAnswer.accept),
        failsWith(RuleCode.priceChanged),
      );
      expect(db.purchases, isEmpty);
    });

    test('own product and blocked buyer', () async {
      expect(
        await offer('o1', 40000, buyer: 's2'),
        failsWith(RuleCode.notForSale),
      );
      db.blocks.add(('s2', 'b1'));
      expect(await offer('o1', 40000), failsWith(RuleCode.blocked));
    });
  });

  group('lists and numbers', () {
    test('orders outside a live are one group', () async {
      await buy('p1');
      await buy('p2', buyer: 'b2');
      final list = await orders.watchSellerOrders('s2').first;
      final groups = ordersByLive(list);
      expect(groups[outsideLives], hasLength(2));
      expect(list.map((o) => o.liveTitle), everyElement(''));
    });

    test('finance filters them; stats count them outside any live', () async {
      final sent = (await buy('p1') as Ok<OrderSummary>).value;
      await orders.confirmOrder(orderId: sent.order.id, sellerId: 's2');
      final list = await orders.watchSellerOrders('s2').first;
      int count(String? liveId) =>
          financeReport(orders: list, liveId: liveId).orderCount;
      expect(count(null), 1);
      expect(count(outsideLives), 1);
      expect(count('l1'), 0);
      final stats = sellerAnalytics(orders: list, lives: db.lives);
      expect(stats.topProducts, hasLength(1));
      expect(stats.topLives, isEmpty);
    });

    test('a stock edit never undoes a sale', () async {
      final items = FakeItemRepository(db);
      final opened = db.items['s2-2']!;
      await buy('p1');
      // Untouched stock: the title is saved, the sale stays counted.
      await items.saveItem(opened.copyWith(title: 'Jdid'), loadedStock: 4);
      expect(db.items['s2-2']!.title, 'Jdid');
      expect(stock('s2-2'), 3);
      // Changed from an old number: asked again, nothing saved.
      final refused = await items.saveItem(
        opened.copyWith(stock: 10),
        loadedStock: 4,
      );
      expect(
        refused,
        isA<Err<SellerItem>>().having(
          (e) => (e.failure as StockChangedFailure).stock,
          'stock now',
          3,
        ),
      );
      expect(stock('s2-2'), 3);
      await items.saveItem(opened.copyWith(stock: 10), loadedStock: 3);
      expect(stock('s2-2'), 10);
    });
  });
}
