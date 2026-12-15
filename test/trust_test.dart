import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/trust/data/fake_trust_repository.dart';
import 'package:souk_live/features/trust/domain/trust.dart';

import 'profile_test.dart' show failsWith;

/// P3-12: the same levels and limits as the trust SQL.
void main() {
  final now = DateTime(2026, 12, 17, 20);

  Order order(String id, OrderStatus status, {int daysAgo = 1}) => Order(
    id: id,
    number: 1,
    liveId: 'live-$id',
    sellerId: 's',
    buyerId: 'b',
    createdAt: now.subtract(Duration(days: daysAgo)),
    status: status,
  );

  group('levels', () {
    BuyerHistory h(List<Order> orders, [List<OrderEvent> events = const []]) =>
        buyerHistory(orders: orders, events: events, now: now);

    test('refusals count even after the order moved on', () {
      final history = h(
        [order('1', OrderStatus.returned), order('2', OrderStatus.refused)],
        [OrderEvent(orderId: '1', status: OrderStatus.refused, at: now)],
      );
      expect(history.refused, 2);
      expect(trustLevel(history, now: now), TrustLevel.restricted);
    });

    test('new, good, watch and restricted', () {
      expect(trustLevel(h([]), now: now), TrustLevel.newBuyer);
      expect(
        trustLevel(h([order('1', OrderStatus.delivered)]), now: now),
        TrustLevel.good,
      );
      final twoExpired = [
        order('1', OrderStatus.expired),
        order('2', OrderStatus.expired),
      ];
      expect(trustLevel(h(twoExpired), now: now), TrustLevel.watch);
      expect(
        trustLevel(
          h([...twoExpired, order('3', OrderStatus.expired)]),
          now: now,
        ),
        TrustLevel.restricted,
      );
      // Older than the window: forgotten.
      expect(
        trustLevel(
          h([...twoExpired, order('3', OrderStatus.expired, daysAgo: 200)]),
          now: now,
        ),
        TrustLevel.watch,
      );
    });

    test('the owner override wins, until its end date', () {
      final bad = h([
        order('1', OrderStatus.refused),
        order('2', OrderStatus.refused),
      ]);
      const lifted = AccountRestriction(kind: RestrictionKind.none);
      expect(trustLevel(bad, restriction: lifted, now: now), TrustLevel.watch);
      final blocked = AccountRestriction(
        kind: RestrictionKind.blocked,
        until: now.add(const Duration(days: 1)),
      );
      expect(
        trustLevel(h([]), restriction: blocked, now: now),
        TrustLevel.blocked,
      );
      expect(
        trustLevel(
          h([]),
          restriction: blocked.copyWith(until: now),
          now: now,
        ),
        TrustLevel.newBuyer,
      );
    });

    test('limits', () {
      const settings = TrustSettings();
      expect(checkReservation(TrustLevel.good, 9, settings), isNull);
      expect(
        checkReservation(TrustLevel.good, 10, settings),
        RuleCode.reservationLimit,
      );
      expect(
        checkReservation(TrustLevel.restricted, 2, settings),
        RuleCode.reservationLimit,
      );
      expect(
        checkReservation(TrustLevel.blocked, 0, settings),
        RuleCode.accountRestricted,
      );
    });
  });

  group('fake backend', () {
    late FakeBackend db;
    late FakePurchaseRepository purchases;
    late FakeTrustRepository trust;

    setUp(() {
      db = FakeBackend(latency: Duration.zero, clock: () => now);
      purchases = FakePurchaseRepository(db);
      trust = FakeTrustRepository(db);
    });
    tearDown(() => db.dispose());

    Future<Result<Object?>> buy(String id, String item, [String b = 'b1']) =>
        purchases.buyNow(
          purchaseId: id,
          liveId: 'l1',
          itemId: item,
          buyerId: b,
        );

    test('reservation limit enforced', () async {
      db.trustSettings = const TrustSettings(maxOpenReservations: 1);
      expect(await buy('p1', 's2-2'), isA<Ok<Object?>>());
      expect(await buy('p2', 's2-1'), failsWith(RuleCode.reservationLimit));
      // Another buyer has their own count.
      expect(await buy('p3', 's2-1', 'b2'), isA<Ok<Object?>>());
      final mine = await trust.watchMyTrust('b1').first;
      expect(mine.openReservations, 1);
      expect(mine.reservationLimit, 1);
    });

    test('blocked accounts cannot buy, and appeal once', () async {
      db.restrictions['b1'] = const AccountRestriction(
        kind: RestrictionKind.blocked,
      );
      expect(await buy('p1', 's2-2'), failsWith(RuleCode.accountRestricted));
      expect(
        await trust.appeal(userId: 'b1', message: 'ghalta'),
        failsWith(RuleCode.invalidAppeal),
      );
      expect(
        await trust.appeal(userId: 'b1', message: ' Ma 3malt chay, ghalta '),
        isA<Ok<RestrictionAppeal>>(),
      );
      expect(db.appeals.single.message, 'Ma 3malt chay, ghalta');
      expect(
        await trust.appeal(userId: 'b1', message: 'Marra okhra, ghalta'),
        failsWith(RuleCode.appealOpen),
      );
      final mine = await trust.watchMyTrust('b1').first;
      expect(mine.level, TrustLevel.blocked);
      expect(mine.appealStatus, AppealStatus.open);
      // Nothing to appeal for a normal buyer.
      expect(
        await trust.appeal(userId: 'b2', message: 'Ma 3malt chay, ghalta'),
        failsWith(RuleCode.invalidAppeal),
      );
    });
  });
}
