import 'package:souk_live/features/audience/data/fake_audience_repository.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/trust/data/fake_trust_repository.dart';
import 'package:souk_live/features/trust/domain/trust.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/features/offers/data/offer_repository.dart';
import 'package:souk_live/features/offers/domain/price_offer.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

/// Mock-mode price offers with the rules of `make_offer` and `answer_offer`.
class FakeOfferRepository implements OfferRepository {
  FakeOfferRepository(this._db);

  final FakeBackend _db;

  bool _open(PriceOffer o) =>
      o.isOpenAt(_db.clock()) && _db.lives[o.liveId]?.status == LiveStatus.live;

  bool _holds(String buyerId, String liveId, String itemId) =>
      _db.purchases.values.any(
        (p) =>
            p.buyerId == buyerId &&
            p.liveId == liveId &&
            p.itemId == itemId &&
            p.status != PurchaseStatus.released,
      );

  bool _blocked(String a, String b) =>
      _db.blocks.contains((a, b)) || _db.blocks.contains((b, a));

  void _tell(PriceOffer o, {required bool toSeller}) {
    final title = _db.items[o.itemId]?.title;
    _db.notifyUser(
      toSeller ? o.sellerId : o.buyerId,
      toSeller && o.status == OfferStatus.pending
          ? NotificationKind.offerReceived
          : NotificationKind.offerAnswered,
      {
        'offer_id': o.id,
        'live_id': o.liveId,
        'item_id': o.itemId,
        'title': title,
        'status': o.status.name,
        'to_seller': toSeller,
        'amount_millimes': o.status == OfferStatus.countered
            ? o.counterMillimes
            : o.amountMillimes,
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
    if (_blocked(buyerId, live.sellerId)) {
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

  /// Holds one piece for the buyer at [price], like Buy now with stock.
  Result<String> _hold(PriceOffer o, int price) {
    final item = _db.items[o.itemId];
    if (item == null || item.status != ItemStatus.active) {
      return const Err(RuleFailure(RuleCode.notForSale));
    }
    if (item.stock <= 0) return const Err(RuleFailure(RuleCode.soldOut));
    if (fakeBuyerRefusal(_db, o.liveId, o.buyerId) case final code?) {
      return Err(RuleFailure(code));
    }
    if (fakeReservationRefusal(_db, o.buyerId) case final code?) {
      return Err(RuleFailure(code));
    }
    if (_holds(o.buyerId, o.liveId, o.itemId)) {
      return const Err(RuleFailure(RuleCode.offerClosed));
    }
    final line = _db.purchases.values.where(
      (p) => p.liveId == o.liveId && p.itemId == o.itemId,
    );
    final position = line.fold(0, (m, p) => p.position > m ? p.position : m);
    final purchase = Purchase(
      id: 'po-${o.id}',
      liveId: o.liveId,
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
    if (!_open(offer)) return const Err(RuleFailure(RuleCode.offerClosed));
    final seller = callerId == offer.sellerId;
    final now = _db.clock();
    final pending = offer.status == OfferStatus.pending;
    final countered = offer.status == OfferStatus.countered;

    Result<PriceOffer> accept(int price) => switch (_hold(offer, price)) {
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
}
