import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/auctions/data/fake_auction_repository.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/seller_items/data/fake_item_repository.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

import 'profile_test.dart' show failsWith;

void main() {
  late DateTime now;
  late FakeBackend db;
  late FakeAuctionRepository repo;

  setUp(() {
    now = DateTime(2026, 12, 15, 20);
    db = FakeBackend(latency: Duration.zero, clock: () => now);
    repo = FakeAuctionRepository(db);
    // s2-4 (stock 1) becomes an auction product in live l1.
    db.items['s2-4'] = db.items['s2-4']!.copyWith(
      sellingMethod: SellingMethod.auction,
      priceMillimes: 20000,
    );
  });
  tearDown(() => db.dispose());

  Future<Auction> start({
    AuctionMode mode = AuctionMode.standard,
    Duration duration = const Duration(seconds: 30),
  }) async {
    final r = await repo.startAuction(
      callerId: 's2',
      liveId: 'l1',
      itemId: 's2-4',
      startPriceMillimes: 20000,
      minIncrementMillimes: 1000,
      duration: duration,
      mode: mode,
    );
    return (r as Ok<Auction>).value;
  }

  Future<Result<Auction>> bid(
    Auction a,
    String who,
    int amount, {
    String? id,
  }) => repo.placeBid(
    bidId: id ?? '$who-$amount',
    auctionId: a.id,
    bidderId: who,
    amountMillimes: amount,
  );

  test('starting pins the product; one auction at a time', () async {
    final a = await start();
    expect(db.pinned['l1'], 's2-4');
    expect(a.endsAt, now.add(const Duration(seconds: 30)));
    db.items['s2-3'] = db.items['s2-3']!.copyWith(
      sellingMethod: SellingMethod.auction,
    );
    expect(
      await repo.startAuction(
        callerId: 's2',
        liveId: 'l1',
        itemId: 's2-3',
        startPriceMillimes: 1000,
        minIncrementMillimes: 500,
        duration: const Duration(seconds: 30),
        mode: AuctionMode.standard,
      ),
      failsWith(RuleCode.auctionRunning),
    );
  });

  test(
    'bad settings, fixed-price products and other sellers refused',
    () async {
      expect(
        await repo.startAuction(
          callerId: 's2',
          liveId: 'l1',
          itemId: 's2-4',
          startPriceMillimes: 0,
          minIncrementMillimes: 1000,
          duration: const Duration(seconds: 30),
          mode: AuctionMode.standard,
        ),
        failsWith(RuleCode.invalidAuction),
      );
      expect(
        await repo.startAuction(
          callerId: 's2',
          liveId: 'l1',
          itemId: 's2-2',
          startPriceMillimes: 1000,
          minIncrementMillimes: 1000,
          duration: const Duration(seconds: 30),
          mode: AuctionMode.standard,
        ),
        failsWith(RuleCode.notForSale),
      );
      expect(
        await repo.startAuction(
          callerId: 's1',
          liveId: 'l1',
          itemId: 's2-4',
          startPriceMillimes: 1000,
          minIncrementMillimes: 1000,
          duration: const Duration(seconds: 30),
          mode: AuctionMode.standard,
        ),
        failsWith(RuleCode.notOwner),
      );
    },
  );

  test('lower, own and seller bids refused; a retry is stored once', () async {
    final a = await start();
    expect(await bid(a, 'b1', 19000), failsWith(RuleCode.bidTooLow));
    expect(await bid(a, 's2', 25000), failsWith(RuleCode.notForSale));
    await bid(a, 'b1', 20000, id: 'x1');
    await bid(a, 'b1', 20000, id: 'x1');
    expect(db.bids, hasLength(1));
    expect(await bid(a, 'b1', 30000), failsWith(RuleCode.alreadyHighest));
    expect(await bid(a, 'b2', 20500), failsWith(RuleCode.bidTooLow));
    final r = await bid(a, 'b2', 21000);
    final after = (r as Ok<Auction>).value;
    expect(after.highestBidderId, 'b2');
    expect(after.bidderCount, 2);
  });

  test('a late bid extends a standard auction', () async {
    final a = await start();
    now = now.add(const Duration(seconds: 25));
    final r = await bid(a, 'b1', 20000);
    expect(
      (r as Ok<Auction>).value.endsAt,
      now.add(extensionWindow),
      reason: '5 s were left, so the end moves to 10 s after the bid',
    );
  });

  test('a late bid does not extend Sudden Death', () async {
    final a = await start(mode: AuctionMode.suddenDeath);
    now = now.add(const Duration(seconds: 25));
    final r = await bid(a, 'b1', 20000);
    expect((r as Ok<Auction>).value.endsAt, a.endsAt);
    now = a.endsAt;
    expect(await bid(a, 'b2', 21000), failsWith(RuleCode.auctionOver));
  });

  test('the winner gets a reservation at the winning price', () async {
    final a = await start();
    await bid(a, 'b1', 20000);
    await bid(a, 'b2', 23000);
    expect(await repo.closeAuction(a.id), failsWith(RuleCode.auctionNotOver));
    now = now.add(const Duration(seconds: 31));
    final closed = (await repo.closeAuction(a.id) as Ok<Auction>).value;
    expect(closed.status, AuctionStatus.sold);
    final win = db.purchases[closed.winnerPurchaseId]!;
    expect(win.buyerId, 'b2');
    expect(win.priceMillimes, 23000);
    expect(win.status, PurchaseStatus.reserved);
    expect(win.auctionId, a.id);
    expect(db.items['s2-4']!.stock, 0);
    // Closing again changes nothing.
    await repo.closeAuction(a.id);
    expect(db.purchases.values.where((p) => p.auctionId == a.id), hasLength(1));
  });

  test('an unsold auction keeps the stock and can restart', () async {
    final a = await start();
    now = now.add(const Duration(minutes: 1));
    final closed = (await repo.closeAuction(a.id) as Ok<Auction>).value;
    expect(closed.status, AuctionStatus.unsold);
    expect(db.items['s2-4']!.stock, 1);
    final again = await start();
    expect(again.id, isNot(a.id));
  });

  test('price cannot change while the product is auctioned', () async {
    await start();
    final items = FakeItemRepository(db);
    expect(
      await items.saveItem(db.items['s2-4']!.copyWith(priceMillimes: 1000)),
      failsWith(RuleCode.auctionRunning),
    );
  });
}
