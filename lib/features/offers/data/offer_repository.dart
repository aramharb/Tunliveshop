import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/offers/domain/price_offer.dart';

/// Buyer price offers, in a live (P3-07) or outside one (ADR 0021). Real implementation: Edge Function
/// `offers` (make, makeDirect, answer) and the `price_offers` table (read, Realtime).
abstract interface class OfferRepository {
  /// The buyer offers [amountMillimes] on a product of the live. Refused
  /// with `invalidOffer` out of range, `offerAlreadyOpen` when one is open on
  /// it, `limitReached` past 10 open offers, `soldOut`, `notForSale` once the
  /// buyer holds it. Retrying with the same [offerId] makes nothing new.
  Future<Result<PriceOffer>> make({
    required String offerId,
    required String buyerId,
    required String liveId,
    required String itemId,
    required int amountMillimes,
  });

  /// The buyer offers [amountMillimes] on a product outside a live. Same
  /// range and limits as [make]; refused like `OrderRepository.buyDirect`
  /// when the product cannot be bought, and with `priceChanged` when it no
  /// longer costs [expectedPriceMillimes]. The offer shows in the thread
  /// with the seller, and so does every answer.
  Future<Result<PriceOffer>> makeDirect({
    required String offerId,
    required String buyerId,
    required String itemId,
    required int amountMillimes,
    required int expectedPriceMillimes,
  });

  /// The seller accepts, rejects or counters a pending offer; the buyer
  /// accepts or rejects a counter, or withdraws. Accepting holds one piece
  /// at the agreed price in the buyer's order. `offerClosed` once it is no
  /// longer open. Repeating an answer to an offer made outside a live
  /// returns the offer unchanged.
  Future<Result<PriceOffer>> answer({
    required String offerId,
    required String callerId,
    required OfferAnswer answer,
    int? counterMillimes,
  });

  /// Offers in the live the caller may see (the seller sees them all),
  /// newest first.
  Stream<List<PriceOffer>> watchForLive({
    required String liveId,
    required String userId,
  });

  /// Offers made outside a live between [userId] and [otherId], for the
  /// cards in their thread.
  Stream<List<PriceOffer>> watchDirect({
    required String userId,
    required String otherId,
  });
}
