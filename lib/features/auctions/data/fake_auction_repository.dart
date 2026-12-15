import 'package:uuid/uuid.dart';

import 'package:souk_live/features/audience/data/fake_audience_repository.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/trust/data/fake_trust_repository.dart';
import 'package:souk_live/features/auctions/data/auction_repository.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

/// Mock-mode auctions with the same rules as the SQL functions.
class FakeAuctionRepository implements AuctionRepository {
  FakeAuctionRepository(this._db, {this._uuid = const Uuid()});

  final FakeBackend _db;
  final Uuid _uuid;

  @override
  Future<Result<Auction>> startAuction({
    required String callerId,
    required String liveId,
    required String itemId,
    required int startPriceMillimes,
    required int minIncrementMillimes,
    required Duration duration,
    required AuctionMode mode,
  }) async {
    await _db.delay();
    final live = _db.lives[liveId];
    if (live == null) return const Err(RuleFailure(RuleCode.notFound));
    if (live.sellerId != callerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    if (live.status != LiveStatus.live) {
      return const Err(RuleFailure(RuleCode.liveNotOn));
    }
    final item = _db.items[itemId];
    if (item == null || item.sellerId != live.sellerId) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    if (item.sellingMethod != SellingMethod.auction ||
        item.status != ItemStatus.active ||
        item.stock <= 0) {
      return const Err(RuleFailure(RuleCode.notForSale));
    }
    if (_db.auctions.values.any(
      (a) => a.liveId == liveId && a.status == AuctionStatus.running,
    )) {
      return const Err(RuleFailure(RuleCode.auctionRunning));
    }
    if (validateAuctionSetup(
          startPriceMillimes: startPriceMillimes,
          minIncrementMillimes: minIncrementMillimes,
          duration: duration,
        )
        case Err(:final failure)) {
      return Err(failure);
    }
    final now = _db.clock();
    final auction = Auction(
      id: _uuid.v4(),
      liveId: liveId,
      itemId: itemId,
      sellerId: live.sellerId,
      startPriceMillimes: startPriceMillimes,
      minIncrementMillimes: minIncrementMillimes,
      mode: mode,
      startedAt: now,
      endsAt: now.add(duration),
    );
    _db.auctions[auction.id] = auction;
    // The auctioned product goes on show (scope 2.9).
    _db
      ..pinned[liveId] = itemId
      ..notify();
    return Ok(auction);
  }

  @override
  Future<Result<Auction>> placeBid({
    required String bidId,
    required String auctionId,
    required String bidderId,
    required int amountMillimes,
  }) async {
    await _db.delay();
    final auction = _db.auctions[auctionId];
    if (auction == null) return const Err(RuleFailure(RuleCode.notFound));
    if (_db.bids.containsKey(bidId)) return Ok(auction);
    if (fakeBuyerRefusal(_db, auction.liveId, bidderId) case final code?) {
      return Err(RuleFailure(code));
    }
    if (fakeReservationRefusal(_db, bidderId) case final code?) {
      return Err(RuleFailure(code));
    }
    final decided = decideBid(
      auction,
      bidderId: bidderId,
      amountMillimes: amountMillimes,
      now: _db.clock(),
      isNewBidder: !_db.bids.values.any(
        (b) => b.auctionId == auctionId && b.bidderId == bidderId,
      ),
    );
    if (decided case Ok(:final value)) {
      _db.auctions[auctionId] = value;
      final before = auction.highestBidderId;
      if (before != null && before != value.highestBidderId) {
        _db.notifyUser(before, NotificationKind.outbid, {
          'live_id': value.liveId,
          'auction_id': value.id,
          'item_id': value.itemId,
          'amount_millimes': value.highestBidMillimes,
        });
      }
      _db.bids[bidId] = Bid(
        id: bidId,
        auctionId: auctionId,
        bidderId: bidderId,
        amountMillimes: amountMillimes,
        createdAt: _db.clock(),
      );
      _db.notify();
    }
    return decided;
  }

  @override
  Future<Result<Auction>> closeAuction(String auctionId) async {
    await _db.delay();
    final auction = _db.auctions[auctionId];
    if (auction == null) return const Err(RuleFailure(RuleCode.notFound));
    if (auction.status != AuctionStatus.running) return Ok(auction);
    if (_db.clock().isBefore(auction.endsAt)) {
      return const Err(RuleFailure(RuleCode.auctionNotOver));
    }
    final winner = auction.highestBidderId;
    final item = _db.items[auction.itemId];
    if (winner == null || item == null || item.stock <= 0) {
      final unsold = auction.copyWith(status: AuctionStatus.unsold);
      _db
        ..auctions[auctionId] = unsold
        ..notify();
      return Ok(unsold);
    }
    final position =
        _db.purchases.values
            .where(
              (p) => p.liveId == auction.liveId && p.itemId == auction.itemId,
            )
            .length +
        1;
    final purchase = Purchase(
      id: 'win-$auctionId',
      liveId: auction.liveId,
      itemId: auction.itemId,
      buyerId: winner,
      sellerId: auction.sellerId,
      priceMillimes: auction.highestBidMillimes!,
      position: position,
      status: PurchaseStatus.reserved,
      createdAt: _db.clock(),
      auctionId: auctionId,
    );
    final sold = auction.copyWith(
      status: AuctionStatus.sold,
      winnerPurchaseId: purchase.id,
    );
    _db
      ..purchases[purchase.id] = purchase
      ..takeOneFromStock(item)
      ..auctions[auctionId] = sold
      ..notifyUser(winner, NotificationKind.auctionWon, {
        'live_id': sold.liveId,
        'auction_id': sold.id,
        'item_id': sold.itemId,
        'amount_millimes': sold.highestBidMillimes,
      })
      ..notify();
    return Ok(sold);
  }

  @override
  Stream<List<Auction>> watchForLive(String liveId) => _db.watch(
    () =>
        _db.auctions.values.where((a) => a.liveId == liveId).toList()
          ..sort((a, b) => a.startedAt.compareTo(b.startedAt)),
  );

  @override
  Stream<Auction?> watchLatest(String liveId) => _db.watch(() {
    final mine = _db.auctions.values.where((a) => a.liveId == liveId).toList()
      ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
    return mine.lastOrNull;
  });

  @override
  Stream<List<Bid>> watchBids(String auctionId) => _db.watch(
    () =>
        _db.bids.values.where((b) => b.auctionId == auctionId).toList()
          ..sort((a, b) => b.amountMillimes.compareTo(a.amountMillimes)),
  );
}
