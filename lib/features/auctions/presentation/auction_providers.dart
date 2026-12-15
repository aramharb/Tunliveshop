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
