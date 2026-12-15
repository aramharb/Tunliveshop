import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/auctions/data/fake_auction_repository.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

import 'profile_test.dart' show failsWith;

/// P4-02: the same steps as pre_bids_test.sql.
void main() {
  late FakeBackend db;
  late FakeAuctionRepository repo;
  final now = DateTime(2026, 12, 18, 20);

  setUp(() {
    db = FakeBackend(latency: Duration.zero, clock: () => now);
    repo = FakeAuctionRepository(db);
    db.items['s2-4'] = db.items['s2-4']!.copyWith(
      sellingMethod: SellingMethod.auction,
      priceMillimes: 10000,
    );
    db.items['s2-1'] = db.items['s2-1']!.copyWith(
      sellingMethod: SellingMethod.fixedPrice,
    );
    db.lives['l1'] = db.lives['l1']!.copyWith(productIds: ['s2-1', 's2-4']);
  });
  tearDown(() => db.dispose());

  Future<Result<PreBid>> pre(String who, int max) => repo.placePreBid(
    liveId: 'l1',
    itemId: 's2-4',
    bidderId: who,
    maxMillimes: max,
  );
  Future<Result<void>> open(String item, {bool on = true, String by = 's2'}) =>
      repo.setPreBidding(callerId: by, liveId: 'l1', itemId: item, enabled: on);

  test('pre-bids are checked and the best one opens the auction', () async {
    expect(await pre('b1', 30000), failsWith(RuleCode.preBiddingOff));
    expect(await open('s2-1'), failsWith(RuleCode.notForSale));
    expect(await open('s2-4', by: 'b1'), failsWith(RuleCode.notOwner));
    expect(await open('s2-4'), isA<Ok<void>>());

    expect(await pre('s2', 30000), failsWith(RuleCode.notForSale));
    expect(await pre('b1', 0), failsWith(RuleCode.invalidAutoBid));
    expect(await pre('b1', 9000), failsWith(RuleCode.bidTooLow));

    await pre('b1', 30000);
    await pre('b2', 11000);
    await pre('b3', 25000);
    // Raising to the same max: the one left first still wins.
    await pre('b3', 30000);
    expect(await repo.watchPreBidCounts('l1').first, {'s2-4': 3});

    final started = await repo.startAuction(
      callerId: 's2',
      liveId: 'l1',
      itemId: 's2-4',
      startPriceMillimes: 12000,
      minIncrementMillimes: 1000,
      duration: const Duration(seconds: 60),
      mode: AuctionMode.standard,
    );
    final a = (started as Ok<Auction>).value;
    expect(a.highestBidderId, 'b1');
    expect(a.highestBidMillimes, 30000);
    expect(db.preBids, isEmpty);
    // Under the 12 DT start price: dropped.
    expect(db.autoBids.containsKey((a.id, 'b2')), isFalse);
    expect(await pre('b2', 40000), failsWith(RuleCode.auctionRunning));

    db.lives['l1'] = db.lives['l1']!.copyWith(status: LiveStatus.ended);
    expect(await pre('b2', 40000), failsWith(RuleCode.liveNotOn));
  });

  test('a single pre-bid opens at the start price', () async {
    await open('s2-4');
    await pre('b2', 20000);
    final started = await repo.startAuction(
      callerId: 's2',
      liveId: 'l1',
      itemId: 's2-4',
      startPriceMillimes: 10000,
      minIncrementMillimes: 1000,
      duration: const Duration(seconds: 60),
      mode: AuctionMode.standard,
    );
    final a = (started as Ok<Auction>).value;
    expect(a.highestBidderId, 'b2');
    expect(a.highestBidMillimes, 10000);
  });

  test('closing pre-bidding drops the pre-bids', () async {
    await open('s2-4');
    await pre('b1', 20000);
    await open('s2-4', on: false);
    expect(db.preBids, isEmpty);
    expect(await pre('b1', 20000), failsWith(RuleCode.preBiddingOff));
  });

  test('checkPreBid follows the SQL order', () {
    RuleCode? check({
      bool ended = false,
      bool on = true,
      bool forSale = true,
      bool started = false,
      int max = 20000,
    }) => checkPreBid(
      liveEnded: ended,
      preBiddingOn: on,
      forSale: forSale,
      auctionStarted: started,
      priceMillimes: 10000,
      maxMillimes: max,
    );
    expect(check(ended: true, on: false), RuleCode.liveNotOn);
    expect(check(on: false, forSale: false), RuleCode.preBiddingOff);
    expect(check(forSale: false, started: true), RuleCode.notForSale);
    expect(check(started: true, max: 0), RuleCode.auctionRunning);
    expect(check(max: maxAutoBidMillimes + 1), RuleCode.invalidAutoBid);
    expect(check(max: 9999), RuleCode.bidTooLow);
    expect(check(), isNull);
  });
}
