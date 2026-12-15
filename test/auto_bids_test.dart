import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/auctions/data/fake_auction_repository.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/trust/domain/trust.dart';

import 'profile_test.dart' show failsWith;

/// P4-01: the same steps as auto_bids_test.sql.
void main() {
  late FakeBackend db;
  late FakeAuctionRepository repo;
  late String id;
  final now = DateTime(2026, 12, 18, 20);

  setUp(() async {
    db = FakeBackend(latency: Duration.zero, clock: () => now);
    repo = FakeAuctionRepository(db);
    db.items['s2-4'] = db.items['s2-4']!.copyWith(
      sellingMethod: SellingMethod.auction,
      priceMillimes: 10000,
    );
    final started = await repo.startAuction(
      callerId: 's2',
      liveId: 'l1',
      itemId: 's2-4',
      startPriceMillimes: 10000,
      minIncrementMillimes: 1000,
      duration: const Duration(seconds: 60),
      mode: AuctionMode.standard,
    );
    id = (started as Ok<Auction>).value.id;
  });
  tearDown(() => db.dispose());

  Auction auction() => db.auctions[id]!;
  Future<Result<AutoBid>> auto(String who, int max) =>
      repo.setAutoBid(auctionId: id, bidderId: who, maxMillimes: max);
  var n = 0;
  Future<Result<Auction>> bid(String who, int amount) => repo.placeBid(
    bidId: 'bid-${n++}',
    auctionId: id,
    bidderId: who,
    amountMillimes: amount,
  );

  void leads(String who, int amount) {
    expect(auction().highestBidderId, who);
    expect(auction().highestBidMillimes, amount);
  }

  test('automatic bids outbid by the increment up to the max', () async {
    expect(await auto('s2', 30000), failsWith(RuleCode.notForSale));
    expect(await auto('b1', 0), failsWith(RuleCode.invalidAutoBid));
    expect(await auto('b1', 9000), failsWith(RuleCode.bidTooLow));

    await auto('b1', 30000);
    leads('b1', 10000);
    await bid('b2', 15000);
    leads('b1', 16000);
    expect(db.bids.values.where((b) => b.auto), hasLength(2));

    await auto('b3', 25000);
    leads('b1', 26000);
    await auto('b2', 40000);
    leads('b2', 31000);
    // Same max: the one set first keeps it, at that max.
    await auto('b1', 40000);
    leads('b2', 40000);

    await bid('b3', 41000);
    leads('b3', 41000);
    await repo.cancelAutoBid(auctionId: id, bidderId: 'b2');
    expect(
      await repo.watchMyAutoBid(auctionId: id, userId: 'b2').first,
      isNull,
    );
    expect(auction().bidderCount, 3);

    // A blocked bidder's automatic bid is dropped, not used.
    await auto('b1', 60000);
    leads('b1', 42000);
    db.restrictions['b1'] = const AccountRestriction(
      kind: RestrictionKind.blocked,
    );
    await bid('b3', 43000);
    leads('b3', 43000);
    expect(db.autoBids.containsKey((id, 'b1')), isFalse);
  });

  test('steps alone', () {
    final a = Auction(
      id: 'a',
      liveId: 'l',
      itemId: 'i',
      sellerId: 's',
      startPriceMillimes: 10000,
      minIncrementMillimes: 1000,
      mode: AuctionMode.standard,
      startedAt: now,
      endsAt: now.add(const Duration(minutes: 1)),
      highestBidMillimes: 12000,
      highestBidderId: 'x',
    );
    // No automatic bid can reach the next bid: nothing happens.
    expect(
      autoBidSteps(a, const [
        AutoBid(auctionId: 'a', bidderId: 'y', maxMillimes: 12500, seq: 1),
      ]),
      isEmpty,
    );
    // Two automatic bids against a manual leader.
    expect(
      autoBidSteps(a, const [
        AutoBid(auctionId: 'a', bidderId: 'y', maxMillimes: 20000, seq: 1),
        AutoBid(auctionId: 'a', bidderId: 'z', maxMillimes: 15000, seq: 2),
      ]),
      [
        (bidderId: 'y', amountMillimes: 13000),
        (bidderId: 'z', amountMillimes: 15000),
        (bidderId: 'y', amountMillimes: 16000),
      ],
    );
  });
}
