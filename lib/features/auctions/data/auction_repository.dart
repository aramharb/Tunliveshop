import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';

/// Auctions in a live (scope 2.9, 3.7). Deadlines and bids are checked on the
/// server with the server's clock (scope 4.3); the app only shows them.
abstract interface class AuctionRepository {
  /// Starts an auction of an auction product and pins it. Refused while
  /// another auction runs in the live.
  Future<Result<Auction>> startAuction({
    required String callerId,
    required String liveId,
    required String itemId,
    required int startPriceMillimes,
    required int minIncrementMillimes,
    required Duration duration,
    required AuctionMode mode,
  });

  /// Places a bid; the same [bidId] sent twice is stored once.
  Future<Result<Auction>> placeBid({
    required String bidId,
    required String auctionId,
    required String bidderId,
    required int amountMillimes,
  });

  /// Ends an auction whose deadline passed: the winner gets a reservation at
  /// the winning price; with no bid the product stays in stock. Safe to call
  /// more than once and from any phone.
  Future<Result<Auction>> closeAuction(String auctionId);

  /// Every auction of the live, oldest first (post-live summary, P2-09).
  Stream<List<Auction>> watchForLive(String liveId);

  /// The live's running auction, or the last one that ended.
  Stream<Auction?> watchLatest(String liveId);

  /// Bids of an auction, newest first.
  Stream<List<Bid>> watchBids(String auctionId);

  /// Sets or raises the bidder's automatic bid (P4-01) and lets it bid at
  /// once. Refused with `bidTooLow` under the next bid, `invalidAutoBid`
  /// out of range, and the usual bid refusals.
  Future<Result<AutoBid>> setAutoBid({
    required String auctionId,
    required String bidderId,
    required int maxMillimes,
  });

  /// Stops the automatic bid; bids already placed stay.
  Future<Result<void>> cancelAutoBid({
    required String auctionId,
    required String bidderId,
  });

  /// The bidder's own automatic bid, or null.
  Stream<AutoBid?> watchMyAutoBid({
    required String auctionId,
    required String userId,
  });

  /// Opens or closes pre-bidding on an auction product of the seller's live
  /// (P4-02). Closing it drops the product's pre-bids.
  Future<Result<void>> setPreBidding({
    required String callerId,
    required String liveId,
    required String itemId,
    required bool enabled,
  });

  /// Products of the live with pre-bidding open.
  Stream<Set<String>> watchPreBidding(String liveId);

  /// Sets or raises a pre-bid before the product's auction starts. When the
  /// seller starts it, the pre-bid becomes an automatic bid, so the best
  /// pre-bid is the opening bid.
  Future<Result<PreBid>> placePreBid({
    required String liveId,
    required String itemId,
    required String bidderId,
    required int maxMillimes,
  });

  /// Takes the pre-bid back.
  Future<Result<void>> cancelPreBid({
    required String liveId,
    required String itemId,
    required String bidderId,
  });

  /// The bidder's own pre-bids in the live, by product id.
  Stream<Map<String, PreBid>> watchMyPreBids({
    required String liveId,
    required String userId,
  });

  /// For the seller: how many people pre-bid on each product, never how
  /// much.
  Stream<Map<String, int>> watchPreBidCounts(String liveId);
}
