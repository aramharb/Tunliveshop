import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/domain/order_dashboard.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

import 'profile_test.dart' show failsWith;

/// P2-02: search, filters, CSV export, partial cancellation, seller notes.
void main() {
  final now = DateTime(2026, 12, 16, 15);

  OrderSummary summary({
    required int number,
    required String buyer,
    OrderStatus status = OrderStatus.confirmed,
    DateTime? createdAt,
    String phone = '+216 22 123 456',
    List<int> codes = const [3],
  }) => OrderSummary(
    order: Order(
      id: 'o$number',
      number: number,
      liveId: 'l1',
      sellerId: 's2',
      buyerId: buyer,
      createdAt: createdAt ?? now,
      status: status,
      deliveryFeeMillimes: 8000,
      delivery: OrderDelivery(
        recipientName: buyer,
        phone: phone,
        governorate: Governorate.ariana,
        delegation: 'Ariana Ville',
        street: 'Nahj 12, "Bloc B"',
      ),
    ),
    lines: [
      for (final c in codes)
        OrderLine(
          purchaseId: 'p$number-$c',
          itemId: 'i$c',
          code: c,
          title: 'Jacket $c',
          method: SellingMethod.fixedPrice,
          priceMillimes: 20000,
        ),
    ],
    buyerName: buyer,
    liveTitle: 'Live, jackets',
  );

  final orders = [
    summary(number: 10001, buyer: 'Yassine', codes: [3, 5]),
    summary(
      number: 10002,
      buyer: 'Mariem Chaabane',
      phone: '+216 98 765 432',
      status: OrderStatus.shipped,
      createdAt: now.subtract(const Duration(days: 3)),
      codes: [7],
    ),
    summary(
      number: 10003,
      buyer: 'Sami',
      status: OrderStatus.awaitingSeller,
      createdAt: now.subtract(const Duration(days: 40)),
      codes: [12],
    ),
  ];

  List<int> numbers(List<OrderSummary> list) => [
    for (final o in list) o.order.number,
  ];

  test('search by buyer, phone, order number and product code', () {
    List<int> find(String q) =>
        numbers(filterOrders(orders, now: now, search: q));
    expect(find(''), [10001, 10002, 10003]);
    expect(find('mariem'), [10002]);
    expect(find('chabane'), [10002], reason: 'Arabizi spellings agree');
    expect(find('98 765'), [10002]);
    expect(find('FRP-10003'), [10003]);
    expect(find('10001'), [10001]);
    expect(find('#5'), [10001]);
    expect(find('#12'), [10003]);
    expect(find('12'), [10003]);
    expect(find('nobody'), isEmpty);
  });

  test('filter by stage and date', () {
    expect(
      numbers(filterOrders(orders, now: now, stage: OrderStage.toPrepare)),
      [10001],
    );
    expect(
      numbers(filterOrders(orders, now: now, stage: OrderStage.onTheWay)),
      [10002],
    );
    expect(numbers(filterOrders(orders, now: now, period: OrderPeriod.today)), [
      10001,
    ]);
    expect(numbers(filterOrders(orders, now: now, period: OrderPeriod.week)), [
      10001,
      10002,
    ]);
    expect(
      numbers(
        filterOrders(
          orders,
          now: now,
          period: OrderPeriod.month,
          stage: OrderStage.toConfirm,
        ),
      ),
      isEmpty,
    );
    for (final s in OrderStatus.values) {
      expect(stageOf(s), isNot(OrderStage.all), reason: s.name);
    }
  });

  test('the CSV has one row per filtered order, quoted where needed', () {
    final shown = filterOrders(orders, now: now, period: OrderPeriod.week);
    final csv = ordersCsv(shown);
    final rows = csv.trimRight().split('\r\n');
    expect(rows, hasLength(1 + shown.length));
    expect(rows.first, startsWith('order,date,status,live,buyer,phone'));
    expect(
      rows[1],
      'FRP-10001,2026-12-16 15:00,confirmed,"Live, jackets",Yassine,'
      '+216 22 123 456,,ariana,Ariana Ville,"Nahj 12, ""Bloc B""",'
      '#3 Jacket 3; #5 Jacket 5,2,40.000,8.000,48.000,none,none',
    );
    expect(rows[2], startsWith('FRP-10002,'));
  });

  group('fake repository', () {
    late FakeBackend db;
    late FakeOrderRepository repo;
    late String id;

    setUp(() async {
      db = FakeBackend(latency: Duration.zero, clock: () => now);
      repo = FakeOrderRepository(db);
      final buy = FakePurchaseRepository(db);
      await buy.buyNow(
        purchaseId: 'pa',
        liveId: 'l1',
        itemId: 's2-1',
        buyerId: 'b1',
      );
      await buy.buyNow(
        purchaseId: 'pb',
        liveId: 'l1',
        itemId: 's2-1',
        buyerId: 'b2',
      ); // b2 waits in line for s2-1
      await buy.buyNow(
        purchaseId: 'pc',
        liveId: 'l1',
        itemId: 's2-2',
        buyerId: 'b1',
      );
      id = (await repo.watchBuyerOrders('b1').first).single.order.id;
      await repo.checkout(orderId: id, buyerId: 'b1', addressId: 'a-b1-1');
    });
    tearDown(() => db.dispose());

    test('a line goes to the next buyer; the buyer confirms the new amount; '
        'the last line stays', () async {
      expect(
        await repo.cancelOrderLine(
          orderId: id,
          purchaseId: 'pa',
          sellerId: 's2',
          reason: 'x',
        ),
        failsWith(RuleCode.invalidReason),
      );
      expect(
        await repo.cancelOrderLine(
          orderId: id,
          purchaseId: 'pa',
          sellerId: 's2',
          reason: 'Fih 3ib',
        ),
        isA<Ok>(),
      );
      final mine = (await repo.watchOrder(orderId: id, userId: 'b1').first)!;
      expect(mine.lines.map((l) => l.purchaseId), ['pc']);
      expect(mine.order.status, OrderStatus.open);
      expect(mine.events.last.note, '#1: Fih 3ib');
      final theirs = (await repo.watchBuyerOrders('b2').first).single;
      expect(theirs.lines.single.itemId, 's2-1');
      expect(
        await repo.cancelOrderLine(
          orderId: id,
          purchaseId: 'pc',
          sellerId: 's2',
          reason: 'Fih 3ib',
        ),
        failsWith(RuleCode.lastLine),
      );
    });

    test('the seller note is the seller\'s alone', () async {
      expect(
        await repo.saveSellerNote(orderId: id, sellerId: 'b1', note: 'x'),
        failsWith(RuleCode.notOwner),
      );
      await repo.saveSellerNote(
        orderId: id,
        sellerId: 's2',
        note: ' Lef bel carton ',
      );
      final seller = (await repo.watchOrder(orderId: id, userId: 's2').first)!;
      final buyer = (await repo.watchOrder(orderId: id, userId: 'b1').first)!;
      expect(seller.sellerNote, 'Lef bel carton');
      expect(buyer.sellerNote, isNull);
      await repo.saveSellerNote(orderId: id, sellerId: 's2', note: '  ');
      expect(
        (await repo.watchOrder(orderId: id, userId: 's2').first)!.sellerNote,
        isNull,
      );
    });
  });
}
