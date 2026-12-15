import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/core/result.dart';

part 'price_offer.freezed.dart';

/// How long an offer stays open (`expires_at` on the server).
const Duration offerLifetime = Duration(hours: 24);

/// Open offers a buyer may have at once, in lives on air.
const int maxOpenOffers = 10;

enum OfferStatus { pending, countered, accepted, rejected, withdrawn }

/// What a seller or a buyer does with an offer.
enum OfferAnswer { accept, reject, counter, withdraw }

/// A buyer's price offer on a fixed-price product during a live
/// (scope 2.10, 3.5). The server checks every rule (`make_offer`,
/// `answer_offer`).
@freezed
abstract class PriceOffer with _$PriceOffer {
  const factory PriceOffer({
    required String id,
    required String liveId,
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

  /// Waiting for an answer and not past 24 hours. The live must also be on
  /// air; the screens that show offers are only there while it is.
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
