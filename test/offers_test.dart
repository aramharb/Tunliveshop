import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/features/offers/data/fake_offer_repository.dart';
import 'package:souk_live/features/offers/domain/price_offer.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';

import 'profile_test.dart' show failsWith;

/// P3-07: buyer price offers, same rules as `make_offer` and `answer_offer`.
void main() {
  late FakeBackend db;
  late FakeOfferRepository offers;
  var now = DateTime(2026, 12, 17, 20);

  setUp(() {
    now = DateTime(2026, 12, 17, 20);
    db = FakeBackend(latency: Duration.zero, clock: () => now);
    offers = FakeOfferRepository(db);
  });
  tearDown(() => db.dispose());

  // Live l1 of Sabbat Sami (s2): s2-2 is 55 DT (4 in stock), s2-1 is 120 DT
  // (1 in stock).
  Future<Result<PriceOffer>> make(
    String id,
    int amount, {
    String buyer = 'b1',
    String item = 's2-2',
  }) => offers.make(
    offerId: id,
    buyerId: buyer,
    liveId: 'l1',
    itemId: item,
    amountMillimes: amount,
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

  test('range rules', () {
    expect(minOfferMillimes(55000), 27500);
    expect(minOfferMillimes(45001), 22501);
    expect(checkOffer(priceMillimes: 55000, amountMillimes: 27500), isA<Ok>());
    expect(
      checkOffer(priceMillimes: 55000, amountMillimes: 27499),
      failsWith(RuleCode.invalidOffer),
    );
    expect(
      checkOffer(priceMillimes: 55000, amountMillimes: 55000),
      failsWith(RuleCode.invalidOffer),
    );
  });

  test('what can be offered', () async {
    expect(await make('o0', 20000), failsWith(RuleCode.invalidOffer));
    expect(
      await make('o0', 40000, buyer: 's2'),
      failsWith(RuleCode.notForSale),
    );
    db.blocks.add(('s2', 'b2'));
    expect(await make('o0', 40000, buyer: 'b2'), failsWith(RuleCode.blocked));

    final made = await make('o1', 40000);
    final offer = (made as Ok<PriceOffer>).value;
    expect(offer.status, OfferStatus.pending);
    expect(offer.expiresAt, now.add(offerLifetime));
    expect(
      db.notifications.last,
      isA<AppNotification>()
          .having((n) => n.userId, 'to', 's2')
          .having((n) => n.kind, 'kind', NotificationKind.offerReceived),
    );
    expect(
      (await make('o1', 30000) as Ok<PriceOffer>).value.amountMillimes,
      40000,
    );
    expect(await make('o2', 41000), failsWith(RuleCode.offerAlreadyOpen));
  });

  test('counter, then the buyer accepts: a piece held at that price', () async {
    await make('o1', 40000);
    expect(
      await answer('o1', 'b2', OfferAnswer.reject),
      failsWith(RuleCode.notFound),
    );
    expect(
      await answer('o1', 'b1', OfferAnswer.accept),
      failsWith(RuleCode.offerClosed),
    );
    expect(
      await answer('o1', 's2', OfferAnswer.counter, 40000),
      failsWith(RuleCode.invalidOffer),
    );
    expect(
      await answer('o1', 's2', OfferAnswer.counter, 55000),
      failsWith(RuleCode.invalidOffer),
    );
    final countered = await answer('o1', 's2', OfferAnswer.counter, 48000);
    expect((countered as Ok<PriceOffer>).value.status, OfferStatus.countered);
    expect(db.notifications.last.kind, NotificationKind.offerAnswered);
    expect(db.notifications.last.data['amount_millimes'], 48000);
    expect(
      await answer('o1', 's2', OfferAnswer.accept),
      failsWith(RuleCode.offerClosed),
    );

    final accepted = await answer('o1', 'b1', OfferAnswer.accept);
    final offer = (accepted as Ok<PriceOffer>).value;
    expect(offer.status, OfferStatus.accepted);
    final held = db.purchases[offer.purchaseId]!;
    expect(held.priceMillimes, 48000);
    expect(held.status, PurchaseStatus.reserved);
    expect(held.offerId, 'o1');
    expect(db.items['s2-2']!.stock, 3);
    final order = (await FakeOrderRepository(
      db,
    ).watchBuyerOrders('b1').first).single;
    expect(order.subtotalMillimes, 48000);

    // B1 holds it now: no new offer on it.
    expect(await make('o2', 40000), failsWith(RuleCode.notForSale));
  });

  test(
    'seller accepts; sold out first; withdraw; live over; 24 hours',
    () async {
      await make('o1', 60000, item: 's2-1');
      await FakePurchaseRepository(
        db,
      ).buyNow(purchaseId: 'p-b2', liveId: 'l1', itemId: 's2-1', buyerId: 'b2');
      expect(
        await answer('o1', 's2', OfferAnswer.accept),
        failsWith(RuleCode.soldOut),
      );
      expect(
        (await answer(
          'o1',
          's2',
          OfferAnswer.reject,
        ) as Ok<PriceOffer>).value.status,
        OfferStatus.rejected,
      );

      await make('o2', 30000);
      final accepted = await answer('o2', 's2', OfferAnswer.accept);
      expect(
        db
            .purchases[(accepted as Ok<PriceOffer>).value.purchaseId]!
            .priceMillimes,
        30000,
      );

      await make('o3', 30000, buyer: 'b2');
      expect(
        (await answer(
          'o3',
          'b2',
          OfferAnswer.withdraw,
        ) as Ok<PriceOffer>).value.status,
        OfferStatus.withdrawn,
      );
      await make('o4', 30000, buyer: 'b2');
      now = now.add(offerLifetime);
      expect(
        await answer('o4', 's2', OfferAnswer.accept),
        failsWith(RuleCode.offerClosed),
      );
      // An expired offer no longer blocks a new one.
      await make('o5', 31000, buyer: 'b2');
      db.lives['l1'] = db.lives['l1']!.copyWith(status: LiveStatus.ended);
      expect(
        await answer('o5', 's2', OfferAnswer.accept),
        failsWith(RuleCode.offerClosed),
      );
      expect(
        await make('o6', 31000, buyer: 'b3'),
        failsWith(RuleCode.liveNotOn),
      );
    },
  );

  test('ten open offers at most', () async {
    for (var i = 0; i < maxOpenOffers; i++) {
      final id = 'x$i';
      db.items[id] = db.items['s2-2']!.copyWith(id: id);
      expect(await make('o$i', 40000, item: id), isA<Ok<PriceOffer>>());
    }
    expect(await make('o10', 40000), failsWith(RuleCode.limitReached));
  });
}
