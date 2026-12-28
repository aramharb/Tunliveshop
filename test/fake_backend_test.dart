import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/core/fake/fake_seed.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/data/fake_live_repository.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/purchases/data/fake_buyer_simulator.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/purchases/domain/buy_now.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

void main() {
  late FakeBackend db;
  late FakeLiveRepository lives;
  late FakePurchaseRepository purchases;

  setUp(() {
    db = FakeBackend(
      clock: () => DateTime.utc(2026, 12, 14, 12),
      latency: Duration.zero,
    );
    lives = FakeLiveRepository(db);
    purchases = FakePurchaseRepository(db);
  });

  tearDown(() => db.dispose());

  test('seed has 5 sellers, 20 articles and 3 lives', () {
    expect(db.users.values.where((u) => u.isSeller), hasLength(5));
    expect(db.items, hasLength(20));
    expect(db.lives, hasLength(3));
  });

  Matcher failsWith(RuleCode code) => isA<Err<dynamic>>().having(
    (e) => (e.failure as RuleFailure).code,
    'code',
    code,
  );

  group('Buy Now', () {
    // s2-1 (live l1) has 1 unit in stock.
    Future<Result<Purchase>> buy(String id, String buyerId) => purchases.buyNow(
      purchaseId: id,
      liveId: 'l1',
      itemId: 's2-1',
      buyerId: buyerId,
    );

    test(
      'first buyer holds the last unit, the next ones wait in line',
      () async {
        final first = await buy('p1', 'b1');
        final second = await buy('p2', 'b2');
        final third = await buy('p3', 'b3');
        final fourth = await buy('p4', 'b4');

        expect((first as Ok<Purchase>).value.status, PurchaseStatus.reserved);
        expect((second as Ok<Purchase>).value.status, PurchaseStatus.backup);
        expect(second.value.position, 2);
        expect((third as Ok<Purchase>).value.position, 3);
        // Only 3 buyers per unit: the 4th is told it is sold out.
        expect(fourth, failsWith(RuleCode.soldOut));
        expect(db.items['s2-1']!.stock, 0);

        final line = await purchases.watchForLive('l1').first;
        expect(buyersInLine(line).map((p) => p.buyerId), ['b1', 'b2', 'b3']);
      },
    );

    test('pressing twice never buys twice', () async {
      await buy('p1', 'b1');
      expect((await buy('p1', 'b1') as Ok<Purchase>).value.id, 'p1');
      // A new tap id from the same buyer returns the existing place.
      expect((await buy('p9', 'b1') as Ok<Purchase>).value.id, 'p1');
      expect(db.purchases, hasLength(1));
    });

    test('passing to the next buyer moves the unit down the line', () async {
      await buy('p1', 'b1');
      await buy('p2', 'b2');
      await buy('p3', 'b3');

      expect(
        await purchases.passToNext(purchaseId: 'p1', sellerId: 's1'),
        failsWith(RuleCode.notOwner),
      );
      expect(
        await purchases.passToNext(purchaseId: 'p1', sellerId: 's2'),
        isA<Ok<void>>(),
      );
      expect(db.purchases['p1']!.status, PurchaseStatus.released);
      expect(db.purchases['p2']!.status, PurchaseStatus.reserved);
      expect(db.purchases['p3']!.status, PurchaseStatus.backup);

      await purchases.passToNext(purchaseId: 'p2', sellerId: 's2');
      await purchases.passToNext(purchaseId: 'p3', sellerId: 's2');
      // Nobody left in line: the unit is back in stock.
      expect(db.items['s2-1']!.stock, 1);
      expect(await purchases.watchOpenForSeller('s2').first, isEmpty);
    });

    test('the price is kept as it was when the buyer pressed', () async {
      await buy('p1', 'b1');
      db.items['s2-1'] = db.items['s2-1']!.copyWith(priceMillimes: 99000);
      expect(db.purchases['p1']!.priceMillimes, 120000);
    });

    test('auction products and the seller cannot use Buy Now', () async {
      db.items['s2-2'] = db.items['s2-2']!.copyWith(
        sellingMethod: SellingMethod.auction,
      );
      expect(
        await purchases.buyNow(
          purchaseId: 'a1',
          liveId: 'l1',
          itemId: 's2-2',
          buyerId: 'b1',
        ),
        failsWith(RuleCode.notForSale),
      );
      expect(await buy('s1', 's2'), failsWith(RuleCode.notForSale));
    });

    test('fake buyers resend ids but nothing is bought twice', () async {
      final simulator = FakeBuyerSimulator(
        db: db,
        purchases: purchases,
        liveId: 'l1',
        random: Random(7),
      );
      for (var i = 0; i < 40; i++) {
        await simulator.tick();
      }
      final line = await purchases.watchForLive('l1').first;
      expect(line.map((p) => p.id).toSet(), hasLength(line.length));
      expect(line.map((p) => p.buyerId).toSet(), hasLength(line.length));
      expect(
        line.where((p) => p.status == PurchaseStatus.reserved),
        hasLength(1),
      );
      expect(db.items['s2-1']!.stock, 0);
    });
  });

  group('going live and pinning', () {
    test('no item check; pin needs a code, a price and a quantity', () async {
      final created = await lives.createLive(
        sellerId: FakeIds.devSeller,
        title: 'Test',
        category: Categories.clothes,
      );
      final live = (created as Ok<LiveSession>).value;
      expect(await lives.startLive(live.id), isA<Ok<void>>());
      expect(db.lives[live.id]!.status, LiveStatus.live);

      db.items['s1-2'] = db.items['s1-2']!.copyWith(priceMillimes: 0);
      expect(
        await lives.pinItem(liveId: live.id, itemId: 's1-2'),
        failsWith(RuleCode.notPinnable),
      );
      db.items['s1-3'] = db.items['s1-3']!.copyWith(stock: 0);
      expect(
        await lives.pinItem(liveId: live.id, itemId: 's1-3'),
        failsWith(RuleCode.notPinnable),
      );
      // Another seller's product cannot be pinned here.
      expect(
        await lives.pinItem(liveId: live.id, itemId: 's2-1'),
        failsWith(RuleCode.notFound),
      );
      expect(
        await lives.pinItem(liveId: live.id, itemId: 's1-1'),
        isA<Ok<void>>(),
      );
    });

    test('product codes are unique per seller', () {
      final bySeller = <String, Set<int>>{};
      for (final item in db.items.values) {
        expect((bySeller[item.sellerId] ??= {}).add(item.code), isTrue);
      }
      expect(formatProductCode(25), '#025');
    });
  });

  group('search', () {
    test('matches Arabizi spelling variants', () async {
      final result = await lives.search(const LiveFilter(query: 'sbadri'));
      expect((result as Ok).value.items.single.id, 'l1');

      final byItem = await lives.search(
        const LiveFilter(query: 'rouge a levre'),
      );
      expect((byItem as Ok).value.items.single.id, 'l2');
    });

    test('filters by category and puts lives on air first', () async {
      final all = await lives.search(const LiveFilter());
      final ids = (all as Ok).value.items.map((l) => l.id).toList();
      expect(ids, ['l1', 'l2', 'l3']);

      final tech = await lives.search(
        const LiveFilter(category: Categories.tech),
      );
      expect((tech as Ok).value.items.single.id, 'l3');
    });
  });
}
