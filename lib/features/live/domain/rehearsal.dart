import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/seller_items/domain/pin_rule.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

part 'rehearsal.freezed.dart';

/// A private rehearsal (scope 2.5): the seller practises pinning, selling
/// and running an auction with test buyers. Everything lives on the phone:
/// nothing here reaches a repository or the server, so a rehearsal never
/// creates a reservation, an order or a bid.

/// A test auction lasts long enough to practise; the seller closes it.
const Duration rehearsalAuctionLength = Duration(minutes: 10);

/// A test auction's step.
const int rehearsalIncrementMillimes = 1000;

/// One simulated sale. [buyer] is the test buyer's number ("Client test 3").
@freezed
abstract class RehearsalSale with _$RehearsalSale {
  const factory RehearsalSale({
    required String itemId,
    required int buyer,
    required int priceMillimes,
    @Default(false) bool fromAuction,
  }) = _RehearsalSale;
}

/// The rehearsal on the phone. [stock] is a copy of the real stock that
/// only the rehearsal changes.
@freezed
abstract class RehearsalState with _$RehearsalState {
  const factory RehearsalState({
    required List<SellerItem> items,
    required Map<String, int> stock,
    String? pinnedItemId,
    Auction? auction,
    @Default(<RehearsalSale>[]) List<RehearsalSale> sales,
    @Default(0) int testBuyers,
  }) = _RehearsalState;
}

/// The test bidder id for test buyer [n]: never a real user id.
String rehearsalBidder(int n) => 'rehearsal-buyer-$n';

/// The test buyer number in a test bidder id.
int rehearsalBuyerNumber(String bidderId) =>
    int.tryParse(bidderId.split('-').last) ?? 0;

/// A rehearsal over the products that can be pinned.
RehearsalState startRehearsal(Iterable<SellerItem> items) {
  final ready = items
      .where((i) => i.status == ItemStatus.active && canPin(i))
      .toList();
  return RehearsalState(
    items: ready,
    stock: {for (final i in ready) i.id: i.stock},
  );
}

SellerItem? _item(RehearsalState s, String id) =>
    s.items.where((i) => i.id == id).firstOrNull;

/// Pins a product, like on air.
Result<RehearsalState> rehearsalPin(RehearsalState s, String itemId) {
  if (_item(s, itemId) == null) {
    return const Err(RuleFailure(RuleCode.notFound));
  }
  return Ok(s.copyWith(pinnedItemId: itemId));
}

/// A test buyer presses Buy Now on the pinned fixed-price product.
Result<RehearsalState> rehearsalBuy(RehearsalState s) {
  final item = s.pinnedItemId == null ? null : _item(s, s.pinnedItemId!);
  if (item == null) return const Err(RuleFailure(RuleCode.notFound));
  if (item.sellingMethod != SellingMethod.fixedPrice) {
    return const Err(RuleFailure(RuleCode.notForSale));
  }
  final left = s.stock[item.id] ?? 0;
  if (left <= 0) return const Err(RuleFailure(RuleCode.soldOut));
  final buyer = s.testBuyers + 1;
  return Ok(
    s.copyWith(
      testBuyers: buyer,
      stock: {...s.stock, item.id: left - 1},
      sales: [
        ...s.sales,
        RehearsalSale(
          itemId: item.id,
          buyer: buyer,
          priceMillimes: item.priceMillimes,
        ),
      ],
    ),
  );
}

/// Starts a test auction of an auction product at its price.
Result<RehearsalState> rehearsalStartAuction(
  RehearsalState s,
  String itemId, {
  required DateTime now,
}) {
  final item = _item(s, itemId);
  if (item == null) return const Err(RuleFailure(RuleCode.notFound));
  if (s.auction?.status == AuctionStatus.running) {
    return const Err(RuleFailure(RuleCode.auctionRunning));
  }
  if (item.sellingMethod != SellingMethod.auction) {
    return const Err(RuleFailure(RuleCode.notForSale));
  }
  if ((s.stock[itemId] ?? 0) <= 0) {
    return const Err(RuleFailure(RuleCode.soldOut));
  }
  return Ok(
    s.copyWith(
      pinnedItemId: itemId,
      auction: Auction(
        id: 'rehearsal-${s.sales.length}-$itemId',
        liveId: 'rehearsal',
        itemId: itemId,
        sellerId: item.sellerId,
        startPriceMillimes: item.priceMillimes,
        minIncrementMillimes: rehearsalIncrementMillimes,
        mode: AuctionMode.standard,
        startedAt: now,
        endsAt: now.add(rehearsalAuctionLength),
      ),
    ),
  );
}

/// A new test buyer bids the lowest accepted amount, with the real bid
/// rules ([decideBid]).
Result<RehearsalState> rehearsalBid(RehearsalState s, {required DateTime now}) {
  final a = s.auction;
  if (a == null) return const Err(RuleFailure(RuleCode.notFound));
  final buyer = s.testBuyers + 1;
  final decided = decideBid(
    a,
    bidderId: rehearsalBidder(buyer),
    amountMillimes: minNextBid(a),
    now: now,
    isNewBidder: true,
  );
  return switch (decided) {
    Ok(:final value) => Ok(s.copyWith(auction: value, testBuyers: buyer)),
    Err(:final failure) => Err(failure),
  };
}

/// The seller ends the test auction: the leader buys at their bid.
Result<RehearsalState> rehearsalCloseAuction(RehearsalState s) {
  final a = s.auction;
  if (a == null || a.status != AuctionStatus.running) {
    return const Err(RuleFailure(RuleCode.auctionOver));
  }
  final winner = a.highestBidderId;
  final price = a.highestBidMillimes;
  if (winner == null || price == null) {
    return Ok(s.copyWith(auction: a.copyWith(status: AuctionStatus.unsold)));
  }
  return Ok(
    s.copyWith(
      auction: a.copyWith(status: AuctionStatus.sold),
      stock: {...s.stock, a.itemId: (s.stock[a.itemId] ?? 1) - 1},
      sales: [
        ...s.sales,
        RehearsalSale(
          itemId: a.itemId,
          buyer: rehearsalBuyerNumber(winner),
          priceMillimes: price,
          fromAuction: true,
        ),
      ],
    ),
  );
}

/// What the test sales would have brought in.
int rehearsalTotal(RehearsalState s) =>
    s.sales.fold<int>(0, (sum, sale) => sum + sale.priceMillimes);
