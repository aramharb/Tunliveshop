import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/core/result.dart';

part 'auction.freezed.dart';

/// standard: a bid in the last seconds adds time. suddenDeath: never.
enum AuctionMode { standard, suddenDeath }

/// running until the deadline; then sold (a winner) or unsold (no bid).
enum AuctionStatus { running, sold, unsold }

/// A bid in the last [extensionWindow] of a standard auction moves the end
/// to [extensionWindow] after the bid (scope 2.9).
const Duration extensionWindow = Duration(seconds: 10);

/// Durations the seller picks from.
const List<int> auctionDurationsSeconds = [15, 30, 60, 120];

/// One auction of one product in a live. One runs at a time per live.
@freezed
abstract class Auction with _$Auction {
  const factory Auction({
    required String id,
    required String liveId,
    required String itemId,
    required String sellerId,
    required int startPriceMillimes,
    required int minIncrementMillimes,
    required AuctionMode mode,
    required DateTime startedAt,
    required DateTime endsAt,
    @Default(AuctionStatus.running) AuctionStatus status,
    int? highestBidMillimes,
    String? highestBidderId,
    @Default(0) int bidderCount,

    /// Set when the auction ends with a winner (the winner's reservation).
    String? winnerPurchaseId,
  }) = _Auction;
}

/// A bid. [id] comes from the phone so a retry is stored once (FE-15).
@freezed
abstract class Bid with _$Bid {
  const factory Bid({
    required String id,
    required String auctionId,
    required String bidderId,
    required int amountMillimes,
    required DateTime createdAt,
  }) = _Bid;
}

/// The lowest bid accepted now.
int minNextBid(Auction a) => a.highestBidMillimes == null
    ? a.startPriceMillimes
    : a.highestBidMillimes! + a.minIncrementMillimes;

/// Checks the seller's settings: start price and increment above 0 and a
/// duration from 10 seconds to 10 minutes.
Result<void> validateAuctionSetup({
  required int startPriceMillimes,
  required int minIncrementMillimes,
  required Duration duration,
}) {
  if (startPriceMillimes <= 0 ||
      minIncrementMillimes <= 0 ||
      duration < const Duration(seconds: 10) ||
      duration > const Duration(minutes: 10)) {
    return const Err(RuleFailure(RuleCode.invalidAuction));
  }
  return const Ok(null);
}

/// The server's decision on a bid at [now]: the auction after it, or why it
/// is refused. [isNewBidder] counts the bidder once.
Result<Auction> decideBid(
  Auction a, {
  required String bidderId,
  required int amountMillimes,
  required DateTime now,
  required bool isNewBidder,
}) {
  if (a.status != AuctionStatus.running || !now.isBefore(a.endsAt)) {
    return const Err(RuleFailure(RuleCode.auctionOver));
  }
  if (bidderId == a.sellerId) {
    return const Err(RuleFailure(RuleCode.notForSale));
  }
  if (bidderId == a.highestBidderId) {
    return const Err(RuleFailure(RuleCode.alreadyHighest));
  }
  if (amountMillimes < minNextBid(a)) {
    return const Err(RuleFailure(RuleCode.bidTooLow));
  }
  final lastSeconds = a.endsAt.difference(now) < extensionWindow;
  return Ok(
    a.copyWith(
      highestBidMillimes: amountMillimes,
      highestBidderId: bidderId,
      bidderCount: a.bidderCount + (isNewBidder ? 1 : 0),
      endsAt: a.mode == AuctionMode.standard && lastSeconds
          ? now.add(extensionWindow)
          : a.endsAt,
    ),
  );
}
