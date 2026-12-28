import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/core/result.dart';

part 'price_offer.freezed.dart';

/// How long an offer stays open (`expires_at` on the server).
const Duration offerLifetime = Duration(hours: 24);

/// Open offers a buyer may have at once, in lives on air and outside them.
const int maxOpenOffers = 10;

enum OfferStatus { pending, countered, accepted, rejected, withdrawn }

/// One step of an offer made outside a live, shown as a card in the thread
/// between the buyer and the seller (ADR 0021).
enum OfferEvent { made, countered, accepted, rejected, withdrawn }

/// What a seller or a buyer does with an offer.
enum OfferAnswer { accept, reject, counter, withdraw }

/// A buyer's price offer on a fixed-price product, during a live or outside
/// one (scope 2.10, 3.5, ADR 0021). The server checks every rule
/// (`make_offer`, `make_direct_offer`, `answer_offer`).
@freezed
abstract class PriceOffer with _$PriceOffer {
  const factory PriceOffer({
    required String id,

    /// Null when made outside a live: its steps are then in the messages.
    required String? liveId,
    required String itemId,
    required String buyerId,
    required String sellerId,
    required int regularPriceMillimes,
    required int amountMillimes,
    required OfferStatus status,
    required DateTime createdAt,
    required DateTime expiresAt,

    /// The seller's price when [status] is countered.
    int? counterMillimes,

    /// The piece held for the buyer once accepted.
    String? purchaseId,
    DateTime? answeredAt,
  }) = _PriceOffer;

  const PriceOffer._();

  /// Waiting for an answer and not past 24 hours. An offer made in a live
  /// also needs it on air; the screens that show those are only there while
  /// it is.
  bool isOpenAt(DateTime now) =>
      (status == OfferStatus.pending || status == OfferStatus.countered) &&
      now.isBefore(expiresAt);

  /// The price the piece would be held at: the counter once there is one.
  int get agreedMillimes => counterMillimes ?? amountMillimes;
}

/// The lowest offer allowed: half the price, rounded up.
int minOfferMillimes(int priceMillimes) => (priceMillimes + 1) ~/ 2;

/// An offer is at least half the price and below it.
Result<void> checkOffer({
  required int priceMillimes,
  required int amountMillimes,
}) =>
    amountMillimes >= minOfferMillimes(priceMillimes) &&
        amountMillimes < priceMillimes
    ? const Ok(null)
    : const Err(RuleFailure(RuleCode.invalidOffer));

/// A counter is above the offer and below the regular price.
Result<void> checkCounter(PriceOffer offer, int counterMillimes) =>
    counterMillimes > offer.amountMillimes &&
        counterMillimes < offer.regularPriceMillimes
    ? const Ok(null)
    : const Err(RuleFailure(RuleCode.invalidOffer));
