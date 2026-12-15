import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';

part 'auction_providers.g.dart';

/// The live's running auction, or the last one that ended.
@riverpod
Stream<Auction?> latestAuction(Ref ref, String liveId) =>
    ref.watch(auctionRepositoryProvider).watchLatest(liveId);

/// Every auction of the live, oldest first (post-live summary, P2-09).
@riverpod
Stream<List<Auction>> liveAuctions(Ref ref, String liveId) =>
    ref.watch(auctionRepositoryProvider).watchForLive(liveId);

/// The signed-in bidder's automatic bid on [auctionId] (P4-01).
@riverpod
Stream<AutoBid?> myAutoBid(Ref ref, String auctionId) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) return Stream.value(null);
  return ref
      .watch(auctionRepositoryProvider)
      .watchMyAutoBid(auctionId: auctionId, userId: user.id);
}

/// Products of the live with pre-bidding open (P4-02).
@riverpod
Stream<Set<String>> preBiddingItems(Ref ref, String liveId) =>
    ref.watch(auctionRepositoryProvider).watchPreBidding(liveId);

/// The signed-in buyer's pre-bids in the live, by product id (P4-02).
@riverpod
Stream<Map<String, PreBid>> myPreBids(Ref ref, String liveId) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) return Stream.value(const {});
  return ref
      .watch(auctionRepositoryProvider)
      .watchMyPreBids(liveId: liveId, userId: user.id);
}

/// For the seller: how many people pre-bid on each product (P4-02).
@riverpod
Stream<Map<String, int>> preBidCounts(Ref ref, String liveId) =>
    ref.watch(auctionRepositoryProvider).watchPreBidCounts(liveId);
