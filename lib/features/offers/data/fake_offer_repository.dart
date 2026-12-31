import 'package:souk_live/features/audience/data/fake_audience_repository.dart';
import 'package:uuid/uuid.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/trust/data/fake_trust_repository.dart';
import 'package:souk_live/features/trust/domain/trust.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/messages/data/fake_message_repository.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/features/offers/data/offer_repository.dart';
import 'package:souk_live/features/offers/domain/price_offer.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/purchases/data/fake_direct_sales.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/score/data/fake_score_repository.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

/// Mock-mode price offers with the rules of `make_offer`,
/// `make_direct_offer` and `answer_offer`.
class FakeOfferRepository implements OfferRepository {
  FakeOfferRepository(this._db);

  final FakeBackend _db;

  bool _open(PriceOffer o) =>
      o.isOpenAt(_db.clock()) &&
      (o.liveId == null || _db.lives[o.liveId]?.status == LiveStatus.live);

  bool _holds(String buyerId, String liveId, String itemId) =>
      _db.purchases.values.any(
        (p) =>
            p.buyerId == buyerId &&
            p.liveId == liveId &&
            p.itemId == itemId &&
            p.status != PurchaseStatus.released,
      );

  /// `notify_offer()`. Outside a live it opens the thread, so it carries
  /// [conversationId] and the other person.
  void _tell(PriceOffer o, {required bool toSeller, String? conversationId}) {
    final title = _db.items[o.itemId]?.title;
    _db.notifyUser(
      toSeller ? o.sellerId : o.buyerId,
      toSeller && o.status == OfferStatus.pending
          ? NotificationKind.offerReceived
          : NotificationKind.offerAnswered,
      {
        'offer_id': o.id,
        'item_id': o.itemId,
        'title': title,
        'status': o.status.name,
        'to_seller': toSeller,
        if (o.liveId != null) ...{
          'live_id': o.liveId,
          'amount_millimes': o.status == OfferStatus.countered
              ? o.counterMillimes
              : o.amountMillimes,
        } else ...{
          'amount_millimes': o.agreedMillimes,
          'conversation_id': conversationId,
          'order_id': _db.purchases[o.purchaseId]?.orderId,
          'from_id': toSeller ? o.buyerId : o.sellerId,
        },
      },
    );
  }

  @override
  Future<Result<PriceOffer>> make({
    required String offerId,
    required String buyerId,
    required String liveId,
    required String itemId,
    required int amountMillimes,
  }) async {
    await _db.delay();
    final existing = _db.offers[offerId];
    if (existing != null) {
      return existing.buyerId == buyerId
          ? Ok(existing)
          : const Err(RuleFailure(RuleCode.notOwner));
    }
    final live = _db.lives[liveId];
    if (live == null) return const Err(RuleFailure(RuleCode.notFound));
    if (fakeClosedRefusal(_db, live.sellerId) case final code?) {
      return Err(RuleFailure(code));
    }
    if (live.status != LiveStatus.live) {
      return const Err(RuleFailure(RuleCode.liveNotOn));
    }
    final item = _db.items[itemId];
    if (item == null || item.sellerId != live.sellerId) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    if (item.sellingMethod != SellingMethod.fixedPrice ||
        item.status != ItemStatus.active ||
        buyerId == live.sellerId) {
      return const Err(RuleFailure(RuleCode.notForSale));
    }
    if (item.stock <= 0) return const Err(RuleFailure(RuleCode.soldOut));
    if (fakeBlockedBetween(_db, buyerId, live.sellerId)) {
      return const Err(RuleFailure(RuleCode.blocked));
    }
    if (fakeTrustLevel(_db, buyerId) == TrustLevel.blocked) {
      return const Err(RuleFailure(RuleCode.accountRestricted));
    }
    if (_holds(buyerId, liveId, itemId)) {
      return const Err(RuleFailure(RuleCode.notForSale));
    }
    if (checkOffer(
          priceMillimes: item.priceMillimes,
          amountMillimes: amountMillimes,
        )
        case Err(:final failure)) {
      return Err(failure);
    }
    final mine = _db.offers.values.where(
      (o) => o.buyerId == buyerId && _open(o),
    );
    if (mine.any((o) => o.liveId == liveId && o.itemId == itemId)) {
      return const Err(RuleFailure(RuleCode.offerAlreadyOpen));
    }
    if (mine.length >= maxOpenOffers) {
      return const Err(RuleFailure(RuleCode.limitReached));
    }
    final now = _db.clock();
    final offer = PriceOffer(
      id: offerId,
      liveId: liveId,
      itemId: itemId,
      buyerId: buyerId,
      sellerId: live.sellerId,
      regularPriceMillimes: item.priceMillimes,
      amountMillimes: amountMillimes,
      status: OfferStatus.pending,
      createdAt: now,
      expiresAt: now.add(offerLifetime),
    );
    _db.offers[offerId] = offer;
    _tell(offer, toSeller: true);
    _db.notify();
    return Ok(offer);
  }

  @override
  Future<Result<PriceOffer>> makeDirect({
    required String offerId,
    required String buyerId,
    required String itemId,
    required int amountMillimes,
    required int expectedPriceMillimes,
  }) async {
    await _db.delay();
    if (_db.offers[offerId] case final existing?) {
      return existing.buyerId == buyerId
          ? Ok(existing)
          : const Err(RuleFailure(RuleCode.notOwner));
    }
    // First what is overdue: an expired hold gives its piece back.
    syncFakeOrders(_db);
    final item = _db.items[itemId];
    if (item == null) return const Err(RuleFailure(RuleCode.notFound));
    if (fakeDirectSaleRefusal(_db, item, buyerId) case final code?) {
      return Err(RuleFailure(code));
    }
    if (item.priceMillimes != expectedPriceMillimes) {
      return const Err(RuleFailure(RuleCode.priceChanged));
    }
    if (checkOffer(
          priceMillimes: item.priceMillimes,
          amountMillimes: amountMillimes,
        )
        case Err(:final failure)) {
      return Err(failure);
    }
    final mine = _db.offers.values.where(
      (o) => o.buyerId == buyerId && _open(o),
    );
    if (mine.any((o) => o.itemId == itemId)) {
      return const Err(RuleFailure(RuleCode.offerAlreadyOpen));
    }
    if (mine.length >= maxOpenOffers) {
      return const Err(RuleFailure(RuleCode.limitReached));
    }
    if (fakeTrustLevel(_db, buyerId) == TrustLevel.blocked) {
      return const Err(RuleFailure(RuleCode.accountRestricted));
    }
    if (fakeFrozenRefusal(_db, [buyerId]) case final code?) {
      return Err(RuleFailure(code));
    }
    final now = _db.clock();
    // An expired offer on the same product gives way to the new one.
    for (final o in _db.offers.values.toList()) {
      if (o.liveId == null &&
          o.itemId == itemId &&
          o.buyerId == buyerId &&
          (o.status == OfferStatus.pending ||
              o.status == OfferStatus.countered)) {
        _db.offers[o.id] = o.copyWith(
          status: OfferStatus.withdrawn,
          answeredAt: now,
        );
      }
    }
    final offer = PriceOffer(
      id: offerId,
      liveId: null,
      itemId: itemId,
      buyerId: buyerId,
      sellerId: item.sellerId,
      regularPriceMillimes: item.priceMillimes,
      amountMillimes: amountMillimes,
      status: OfferStatus.pending,
      createdAt: now,
      expiresAt: now.add(offerLifetime),
    );
    _db.offers[offerId] = offer;
    final conversationId = postFakeOfferMessage(
      _db,
      offer,
      senderId: buyerId,
      event: OfferEvent.made,
      messageId: offerId,
    );
    _tell(offer, toSeller: true, conversationId: conversationId);
    _db.notify();
    return Ok(offer);
  }

  /// The direct branch of `answer_offer`: a repeated answer returns the
  /// offer, and every step is a message in the thread.
  Result<PriceOffer> _answerDirect(
    PriceOffer offer,
    String callerId,
    OfferAnswer answer,
    int? counterMillimes,
  ) {
    final seller = callerId == offer.sellerId;
    final alreadyDone = switch (answer) {
      OfferAnswer.accept => offer.status == OfferStatus.accepted,
      OfferAnswer.reject => offer.status == OfferStatus.rejected,
      OfferAnswer.withdraw => !seller && offer.status == OfferStatus.withdrawn,
      OfferAnswer.counter =>
        seller &&
            offer.status == OfferStatus.countered &&
            offer.counterMillimes == counterMillimes,
    };
    if (alreadyDone) return Ok(offer);
    if (!_open(offer)) return const Err(RuleFailure(RuleCode.offerClosed));
    if (answer == (seller ? OfferAnswer.withdraw : OfferAnswer.counter)) {
      return const Err(RuleFailure(RuleCode.invalidOffer));
    }
    // The seller answers a pending offer, the buyer a countered one.
    if (answer != OfferAnswer.withdraw &&
        offer.status !=
            (seller ? OfferStatus.pending : OfferStatus.countered)) {
      return const Err(RuleFailure(RuleCode.offerClosed));
    }
    final now = _db.clock();
    final blocked = fakeBlockedBetween(_db, offer.buyerId, offer.sellerId);

    final PriceOffer next;
    final OfferEvent event;
    switch (answer) {
      case OfferAnswer.accept:
        syncFakeOrders(_db);
        final item = _db.items[offer.itemId];
        if (item == null) return const Err(RuleFailure(RuleCode.notForSale));
        if (fakeDirectSaleRefusal(_db, item, offer.buyerId) case final code?) {
          return Err(RuleFailure(code));
        }
        // The product now costs the agreed price or less: just buy it.
        if (item.priceMillimes <= offer.agreedMillimes) {
          return const Err(RuleFailure(RuleCode.priceChanged));
        }
        if (fakeReservationRefusal(_db, offer.buyerId) case final code?) {
          return Err(RuleFailure(code));
        }
        final held = holdFakeDirect(
          _db,
          purchaseId: 'po-${offer.id}',
          item: item,
          buyerId: offer.buyerId,
          priceMillimes: offer.agreedMillimes,
          offerId: offer.id,
        );
        next = offer.copyWith(
          status: OfferStatus.accepted,
          purchaseId: held.purchase.id,
          answeredAt: now,
        );
        event = OfferEvent.accepted;
      case OfferAnswer.counter:
        if (blocked) return const Err(RuleFailure(RuleCode.blocked));
        if (fakeClosedRefusal(_db, offer.sellerId) case final code?) {
          return Err(RuleFailure(code));
        }
        if (checkCounter(offer, counterMillimes ?? 0) case Err(
          :final failure,
        )) {
          return Err(failure);
        }
        if (fakeFrozenRefusal(_db, [callerId]) case final code?) {
          return Err(RuleFailure(code));
        }
        next = offer.copyWith(
          status: OfferStatus.countered,
          counterMillimes: counterMillimes,
          answeredAt: now,
        );
        event = OfferEvent.countered;
      case OfferAnswer.reject || OfferAnswer.withdraw:
        final withdraws = answer == OfferAnswer.withdraw;
        next = offer.copyWith(
          status: withdraws ? OfferStatus.withdrawn : OfferStatus.rejected,
          answeredAt: now,
        );
        event = withdraws ? OfferEvent.withdrawn : OfferEvent.rejected;
        // Closing still works after a block, without a word to the other.
        if (blocked) {
          _db.offers[offer.id] = next;
          _db.notify();
          return Ok(next);
        }
        if (fakeFrozenRefusal(_db, [callerId]) case final code?) {
          return Err(RuleFailure(code));
        }
    }
    _db.offers[offer.id] = next;
    final conversationId = postFakeOfferMessage(
      _db,
      next,
      senderId: callerId,
      event: event,
      messageId: const Uuid().v4(),
    );
    if (event != OfferEvent.withdrawn) {
      _tell(next, toSeller: !seller, conversationId: conversationId);
    }
    _db.notify();
    return Ok(next);
  }

  /// Holds one piece for the buyer at [price], like Buy now with stock.
  Result<String> _hold(PriceOffer o, String liveId, int price) {
    final item = _db.items[o.itemId];
    if (item == null || item.status != ItemStatus.active) {
      return const Err(RuleFailure(RuleCode.notForSale));
    }
    if (item.stock <= 0) return const Err(RuleFailure(RuleCode.soldOut));
    if (fakeBuyerRefusal(_db, liveId, o.buyerId) case final code?) {
      return Err(RuleFailure(code));
    }
    if (fakeReservationRefusal(_db, o.buyerId) case final code?) {
      return Err(RuleFailure(code));
    }
    if (_holds(o.buyerId, liveId, o.itemId)) {
      return const Err(RuleFailure(RuleCode.offerClosed));
    }
    final line = _db.purchases.values.where(
      (p) => p.liveId == liveId && p.itemId == o.itemId,
    );
    final position = line.fold(0, (m, p) => p.position > m ? p.position : m);
    final purchase = Purchase(
      id: 'po-${o.id}',
      liveId: liveId,
      itemId: o.itemId,
      buyerId: o.buyerId,
      sellerId: o.sellerId,
      priceMillimes: price,
      position: position + 1,
      status: PurchaseStatus.reserved,
      createdAt: _db.clock(),
      offerId: o.id,
    );
    _db.purchases[purchase.id] = purchase;
    _db.takeOneFromStock(item);
    notifyFakeHeld(_db, purchase);
    return Ok(purchase.id);
  }

  @override
  Future<Result<PriceOffer>> answer({
    required String offerId,
    required String callerId,
    required OfferAnswer answer,
    int? counterMillimes,
  }) async {
    await _db.delay();
    final offer = _db.offers[offerId];
    if (offer == null ||
        (callerId != offer.buyerId && callerId != offer.sellerId)) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    final liveId = offer.liveId;
    if (liveId == null) {
      return _answerDirect(offer, callerId, answer, counterMillimes);
    }
    if (!_open(offer)) return const Err(RuleFailure(RuleCode.offerClosed));
    final seller = callerId == offer.sellerId;
    final now = _db.clock();
    final pending = offer.status == OfferStatus.pending;
    final countered = offer.status == OfferStatus.countered;

    Result<PriceOffer> accept(int price) =>
        switch (_hold(offer, liveId, price)) {
          Ok(:final value) => Ok(
            offer.copyWith(
              status: OfferStatus.accepted,
              purchaseId: value,
              answeredAt: now,
            ),
          ),
          Err(:final failure) => Err(failure),
        };

    final Result<PriceOffer> next;
    if (seller) {
      if (!pending) return const Err(RuleFailure(RuleCode.offerClosed));
      next = switch (answer) {
        OfferAnswer.accept => accept(offer.amountMillimes),
        OfferAnswer.reject => Ok(
          offer.copyWith(status: OfferStatus.rejected, answeredAt: now),
        ),
        OfferAnswer.counter => switch (checkCounter(
          offer,
          counterMillimes ?? 0,
        )) {
          Ok() => Ok(
            offer.copyWith(
              status: OfferStatus.countered,
              counterMillimes: counterMillimes,
              answeredAt: now,
            ),
          ),
          Err(:final failure) => Err(failure),
        },
        OfferAnswer.withdraw => const Err(RuleFailure(RuleCode.invalidOffer)),
      };
    } else {
      next = switch (answer) {
        OfferAnswer.accept when countered => accept(offer.counterMillimes!),
        OfferAnswer.reject when countered => Ok(
          offer.copyWith(status: OfferStatus.rejected, answeredAt: now),
        ),
        OfferAnswer.withdraw => Ok(
          offer.copyWith(status: OfferStatus.withdrawn, answeredAt: now),
        ),
        OfferAnswer.counter => const Err(RuleFailure(RuleCode.invalidOffer)),
        _ => const Err(RuleFailure(RuleCode.offerClosed)),
      };
    }
    if (next case Ok(value: final updated)) {
      _db.offers[offerId] = updated;
      if (seller) {
        _tell(updated, toSeller: false);
      } else if (updated.status != OfferStatus.withdrawn) {
        _tell(updated, toSeller: true);
      }
      _db.notify();
    }
    return next;
  }

  @override
  Stream<List<PriceOffer>> watchForLive({
    required String liveId,
    required String userId,
  }) => _db.watch(
    () =>
        _db.offers.values
            .where(
              (o) =>
                  o.liveId == liveId &&
                  (o.buyerId == userId || o.sellerId == userId),
            )
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
  );

  @override
  Stream<List<PriceOffer>> watchDirect({
    required String userId,
    required String otherId,
  }) => _db.watch(
    () => [
      for (final o in _db.offers.values)
        if (o.liveId == null &&
            ((o.buyerId == userId && o.sellerId == otherId) ||
                (o.buyerId == otherId && o.sellerId == userId)))
          o,
    ],
  );
}
