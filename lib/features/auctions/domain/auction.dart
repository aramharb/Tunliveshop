import 'dart:math' as math;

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

    /// Placed by the bidder's automatic bid (P4-01).
    @Default(false) bool auto,
  }) = _Bid;
}

/// A bidder's automatic bid (scope 3.7, P4-01): the app bids for them, one
/// increment at a time, up to [maxMillimes]. Only the bidder sees the max.
/// [seq] orders equal maxes: the one set first wins (raising counts as new).
@freezed
abstract class AutoBid with _$AutoBid {
  const factory AutoBid({
    required String auctionId,
    required String bidderId,
    required int maxMillimes,
    required int seq,
  }) = _AutoBid;
}

/// The highest max accepted (100 000 DT), against typing slips.
const int maxAutoBidMillimes = 100000000;

/// One bid the automatic bids place, in order.
typedef AutoBidStep = ({String bidderId, int amountMillimes});

/// `resolve_auto_bids()` in SQL: after any bid, the automatic bids answer
/// until no other bidder's max can beat the leader. The leader pays one
/// increment over the best other max, never more than their own max.
List<AutoBidStep> autoBidSteps(Auction a, Iterable<AutoBid> autos) {
  final steps = <AutoBidStep>[];
  var leader = a.highestBidderId;
  var price = a.highestBidMillimes;
  final inc = a.minIncrementMillimes;
  for (var guard = 0; guard < 100; guard++) {
    final next = price == null ? a.startPriceMillimes : price + inc;
    final candidates =
        autos
            .where((x) => x.bidderId != leader && x.maxMillimes >= next)
            .toList()
          ..sort(
            (x, y) => x.maxMillimes != y.maxMillimes
                ? y.maxMillimes.compareTo(x.maxMillimes)
                : x.seq.compareTo(y.seq),
          );
    if (candidates.isEmpty) break;
    final c = candidates.first;
    final held = autos.where((x) => x.bidderId == leader).firstOrNull;
    final challengerWins =
        held == null ||
        c.maxMillimes > held.maxMillimes ||
        (c.maxMillimes == held.maxMillimes && c.seq < held.seq);
    if (challengerWins) {
      final amount = held == null
          ? next
          : math.max(next, math.min(c.maxMillimes, held.maxMillimes + inc));
      steps.add((bidderId: c.bidderId, amountMillimes: amount));
      leader = c.bidderId;
      price = amount;
    } else if (c.maxMillimes < held.maxMillimes) {
      // The challenger goes to their max; the leader answers just above.
      final answer = math.min(held.maxMillimes, c.maxMillimes + inc);
      steps
        ..add((bidderId: c.bidderId, amountMillimes: c.maxMillimes))
        ..add((bidderId: held.bidderId, amountMillimes: answer));
      price = answer;
    } else {
      // Same max, the leader set it first: the price goes to that max.
      steps.add((bidderId: held.bidderId, amountMillimes: held.maxMillimes));
      price = held.maxMillimes;
    }
  }
  return steps;
}

/// `set_auto_bid()` checks: a running auction, not the seller, a max in
/// range and at least the next bid (or above the leader's own price).
RuleCode? checkAutoBid(
  Auction a, {
  required String bidderId,
  required int maxMillimes,
  required DateTime now,
}) {
  if (a.status != AuctionStatus.running || !now.isBefore(a.endsAt)) {
    return RuleCode.auctionOver;
  }
  if (bidderId == a.sellerId) return RuleCode.notForSale;
  if (maxMillimes <= 0 || maxMillimes > maxAutoBidMillimes) {
    return RuleCode.invalidAutoBid;
  }
  if (maxMillimes < minNextBid(a)) return RuleCode.bidTooLow;
  return null;
}

/// The auction after a bid that passed the checks: new price and leader,
/// one more bidder when new, and the 10 s extension in standard mode.
Auction applyBid(
  Auction a, {
  required String bidderId,
  required int amountMillimes,
  required DateTime now,
  required bool isNewBidder,
}) {
  final lastSeconds = a.endsAt.difference(now) < extensionWindow;
  return a.copyWith(
    highestBidMillimes: amountMillimes,
    highestBidderId: bidderId,
    bidderCount: a.bidderCount + (isNewBidder ? 1 : 0),
    endsAt: a.mode == AuctionMode.standard && lastSeconds
        ? now.add(extensionWindow)
        : a.endsAt,
  );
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
  return Ok(
    applyBid(
      a,
      bidderId: bidderId,
      amountMillimes: amountMillimes,
      now: now,
      isNewBidder: isNewBidder,
    ),
  );
}

/// A buyer's pre-bid on an auction product before its auction starts
/// (P4-02): the most they will pay. Only the bidder sees it.
@freezed
abstract class PreBid with _$PreBid {
  const factory PreBid({
    required String liveId,
    required String itemId,
    required String bidderId,
    required int maxMillimes,
    required int seq,
  }) = _PreBid;
}

/// `place_pre_bid()` checks, in the same order as SQL. [forSale] is false
/// when the product is not an auction product in stock or the bidder is the
/// seller; [auctionStarted] once the product had an auction in this live.
RuleCode? checkPreBid({
  required bool liveEnded,
  required bool preBiddingOn,
  required bool forSale,
  required bool auctionStarted,
  required int priceMillimes,
  required int maxMillimes,
}) {
  if (liveEnded) return RuleCode.liveNotOn;
  if (!preBiddingOn) return RuleCode.preBiddingOff;
  if (!forSale) return RuleCode.notForSale;
  if (auctionStarted) return RuleCode.auctionRunning;
  if (maxMillimes <= 0 || maxMillimes > maxAutoBidMillimes) {
    return RuleCode.invalidAutoBid;
  }
  if (maxMillimes < priceMillimes) return RuleCode.bidTooLow;
  return null;
}

/// The pre-bids that reach the start price, oldest first, as they turn
/// into automatic bids when the auction starts (`start_auction()`).
List<PreBid> preBidsForStart(
  Iterable<PreBid> preBids, {
  required int startPriceMillimes,
  required String sellerId,
}) => [
  for (final p in preBids)
    if (p.maxMillimes >= startPriceMillimes && p.bidderId != sellerId) p,
]..sort((a, b) => a.seq.compareTo(b.seq));
