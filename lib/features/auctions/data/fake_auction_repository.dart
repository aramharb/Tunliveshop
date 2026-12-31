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
import 'package:souk_live/features/score/data/fake_score_repository.dart';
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
    if (fakeFrozenRefusal(_db, [callerId]) case final code?) {
      return Err(RuleFailure(code));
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
    _db.pinned[liveId] = itemId;
    // Pre-bids that reach the start price become automatic bids, oldest
    // first, and answer at once (P4-02).
    final pre = _db.preBids.entries
        .where((e) => e.key.$1 == liveId && e.key.$2 == itemId)
        .toList();
    for (final p in preBidsForStart(
      pre.map((e) => e.value),
      startPriceMillimes: startPriceMillimes,
      sellerId: live.sellerId,
    )) {
      _db.autoBids[(auction.id, p.bidderId)] = AutoBid(
        auctionId: auction.id,
        bidderId: p.bidderId,
        maxMillimes: p.maxMillimes,
        seq: ++_db.autoBidSeq,
      );
    }
    for (final e in pre) {
      _db.preBids.remove(e.key);
    }
    _resolve(auction.id);
    _db.notify();
    return Ok(_db.auctions[auction.id]!);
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
    if (fakeClosedRefusal(_db, auction.sellerId) case final code?) {
      return Err(RuleFailure(code));
    }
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
      isNewBidder: _isNew(auctionId, bidderId),
    );
    if (decided case Ok()) {
      _apply(auction, bidId, bidderId, amountMillimes);
      _resolve(auctionId);
      _db.notify();
      return Ok(_db.auctions[auctionId]!);
    }
    return decided;
  }

  bool _isNew(String auctionId, String bidderId) => !_db.bids.values.any(
    (b) => b.auctionId == auctionId && b.bidderId == bidderId,
  );

  /// Stores a checked bid and moves the auction (the `apply_bid` step).
  void _apply(
    Auction auction,
    String bidId,
    String bidderId,
    int amount, {
    bool auto = false,
  }) {
    final value = applyBid(
      auction,
      bidderId: bidderId,
      amountMillimes: amount,
      now: _db.clock(),
      isNewBidder: _isNew(auction.id, bidderId),
    );
    _db.auctions[auction.id] = value;
    final before = auction.highestBidderId;
    if (before != null && before != bidderId) {
      _db.notifyUser(before, NotificationKind.outbid, {
        'live_id': value.liveId,
        'auction_id': value.id,
        'item_id': value.itemId,
        'amount_millimes': amount,
      });
    }
    _db.bids[bidId] = Bid(
      id: bidId,
      auctionId: auction.id,
      bidderId: bidderId,
      amountMillimes: amount,
      createdAt: _db.clock(),
      auto: auto,
    );
  }

  /// The automatic bids answer (`resolve_auto_bids`). An automatic bid
  /// whose bidder may no longer bid is dropped first.
  void _resolve(String auctionId) {
    final auction = _db.auctions[auctionId]!;
    final mine = _db.autoBids.entries.where((e) => e.key.$1 == auctionId);
    for (final e in mine.toList()) {
      final refused =
          fakeBuyerRefusal(_db, auction.liveId, e.value.bidderId) ??
          fakeReservationRefusal(_db, e.value.bidderId);
      if (refused != null) _db.autoBids.remove(e.key);
    }
    final steps = autoBidSteps(
      auction,
      _db.autoBids.values.where((x) => x.auctionId == auctionId),
    );
    for (final step in steps) {
      _apply(
        _db.auctions[auctionId]!,
        _uuid.v4(),
        step.bidderId,
        step.amountMillimes,
        auto: true,
      );
    }
  }

  @override
  Future<Result<AutoBid>> setAutoBid({
    required String auctionId,
    required String bidderId,
    required int maxMillimes,
  }) async {
    await _db.delay();
    final auction = _db.auctions[auctionId];
    if (auction == null) return const Err(RuleFailure(RuleCode.notFound));
    if (fakeClosedRefusal(_db, auction.sellerId) case final code?) {
      return Err(RuleFailure(code));
    }
    final key = (auctionId, bidderId);
    final leading = auction.highestBidderId == bidderId;
    // The leader only raises their ceiling above their own price.
    final floor = leading
        ? auction.highestBidMillimes! + 1
        : minNextBid(auction);
    final code =
        checkAutoBid(
          auction,
          bidderId: bidderId,
          maxMillimes: maxMillimes,
          now: _db.clock(),
        ) ??
        (maxMillimes < floor ? RuleCode.bidTooLow : null) ??
        fakeBuyerRefusal(_db, auction.liveId, bidderId) ??
        fakeReservationRefusal(_db, bidderId);
    if (code != null) return Err(RuleFailure(code));
    final auto = AutoBid(
      auctionId: auctionId,
      bidderId: bidderId,
      maxMillimes: maxMillimes,
      // Raising a max counts as new for equal maxes.
      seq: ++_db.autoBidSeq,
    );
    _db.autoBids[key] = auto;
    _resolve(auctionId);
    _db.notify();
    return Ok(auto);
  }

  @override
  Future<Result<void>> cancelAutoBid({
    required String auctionId,
    required String bidderId,
  }) async {
    await _db.delay();
    _db.autoBids.remove((auctionId, bidderId));
    _db.notify();
    return const Ok(null);
  }

  @override
  Stream<AutoBid?> watchMyAutoBid({
    required String auctionId,
    required String userId,
  }) => _db.watch(() => _db.autoBids[(auctionId, userId)]);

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

  @override
  Future<Result<void>> setPreBidding({
    required String callerId,
    required String liveId,
    required String itemId,
    required bool enabled,
  }) async {
    await _db.delay();
    final live = _db.lives[liveId];
    if (live == null || !live.productIds.contains(itemId)) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    if (live.sellerId != callerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    final key = (liveId, itemId);
    if (enabled) {
      if (_db.items[itemId]?.sellingMethod != SellingMethod.auction) {
        return const Err(RuleFailure(RuleCode.notForSale));
      }
      _db.preBidding.add(key);
    } else {
      _db.preBidding.remove(key);
      _db.preBids.removeWhere((k, _) => k.$1 == liveId && k.$2 == itemId);
    }
    _db.notify();
    return const Ok(null);
  }

  @override
  Stream<Set<String>> watchPreBidding(String liveId) => _db.watch(
    () => {
      for (final (l, i) in _db.preBidding)
        if (l == liveId) i,
    },
  );

  @override
  Future<Result<PreBid>> placePreBid({
    required String liveId,
    required String itemId,
    required String bidderId,
    required int maxMillimes,
  }) async {
    await _db.delay();
    final live = _db.lives[liveId];
    final item = _db.items[itemId];
    if (live == null || item == null || !live.productIds.contains(itemId)) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    if (fakeClosedRefusal(_db, live.sellerId) case final code?) {
      return Err(RuleFailure(code));
    }
    final code =
        checkPreBid(
          liveEnded: live.status == LiveStatus.ended,
          preBiddingOn: _db.preBidding.contains((liveId, itemId)),
          forSale:
              item.sellingMethod == SellingMethod.auction &&
              item.status == ItemStatus.active &&
              item.stock > 0 &&
              bidderId != live.sellerId,
          auctionStarted: _db.auctions.values.any(
            (a) => a.liveId == liveId && a.itemId == itemId,
          ),
          priceMillimes: item.priceMillimes,
          maxMillimes: maxMillimes,
        ) ??
        fakeBuyerRefusal(_db, liveId, bidderId) ??
        fakeReservationRefusal(_db, bidderId);
    if (code != null) return Err(RuleFailure(code));
    final pre = PreBid(
      liveId: liveId,
      itemId: itemId,
      bidderId: bidderId,
      maxMillimes: maxMillimes,
      // Raising a max counts as new for equal maxes.
      seq: ++_db.autoBidSeq,
    );
    _db
      ..preBids[(liveId, itemId, bidderId)] = pre
      ..notify();
    return Ok(pre);
  }

  @override
  Future<Result<void>> cancelPreBid({
    required String liveId,
    required String itemId,
    required String bidderId,
  }) async {
    await _db.delay();
    _db
      ..preBids.remove((liveId, itemId, bidderId))
      ..notify();
    return const Ok(null);
  }

  @override
  Stream<Map<String, PreBid>> watchMyPreBids({
    required String liveId,
    required String userId,
  }) => _db.watch(
    () => {
      for (final p in _db.preBids.values)
        if (p.liveId == liveId && p.bidderId == userId) p.itemId: p,
    },
  );

  @override
  Stream<Map<String, int>> watchPreBidCounts(String liveId) => _db.watch(() {
    final counts = <String, int>{};
    for (final p in _db.preBids.values) {
      if (p.liveId == liveId) counts[p.itemId] = (counts[p.itemId] ?? 0) + 1;
    }
    return counts;
  });
}
