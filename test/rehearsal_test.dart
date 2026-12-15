import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/live/domain/broadcast.dart';
import 'package:souk_live/features/live/domain/pre_live_check.dart';
import 'package:souk_live/features/live/domain/rehearsal.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

SellerItem _item(
  String id, {
  int stock = 2,
  SellingMethod method = SellingMethod.fixedPrice,
  ItemStatus status = ItemStatus.active,
}) => SellerItem(
  id: id,
  sellerId: 's1',
  code: id.hashCode % 900 + 1,
  title: 'Item $id',
  category: 'Robes',
  priceMillimes: 20000,
  stock: stock,
  sellingMethod: method,
  status: status,
);

RehearsalState _ok(Result<RehearsalState> r) => (r as Ok<RehearsalState>).value;

RuleCode _code(Result<RehearsalState> r) =>
    ((r as Err<RehearsalState>).failure as RuleFailure).code;

void main() {
  final now = DateTime.utc(2026, 12, 15, 20);

  group('rehearsal', () {
    test('only active products that can be pinned take part', () {
      final s = startRehearsal([
        _item('a'),
        _item('b', status: ItemStatus.inactive),
        _item('c', stock: 0),
      ]);
      expect(s.items.map((i) => i.id), contains('a'));
      expect(s.items.map((i) => i.id), isNot(contains('b')));
    });

    test('test buyers buy the pinned product until the copy runs out', () {
      var s = startRehearsal([_item('a', stock: 2)]);
      expect(_code(rehearsalBuy(s)), RuleCode.notFound);
      s = _ok(rehearsalPin(s, 'a'));
      s = _ok(rehearsalBuy(s));
      s = _ok(rehearsalBuy(s));
      expect(_code(rehearsalBuy(s)), RuleCode.soldOut);
      expect(s.sales.map((x) => x.buyer), [1, 2]);
      expect(s.stock['a'], 0);
      expect(s.items.single.stock, 2, reason: 'the real product is untouched');
      expect(rehearsalTotal(s), 40000);
    });

    test('a test auction uses the real bid rules and sells to the leader', () {
      var s = startRehearsal([_item('x', method: SellingMethod.auction)]);
      expect(
        _code(rehearsalStartAuction(s, 'nope', now: now)),
        RuleCode.notFound,
      );
      s = _ok(rehearsalStartAuction(s, 'x', now: now));
      expect(
        _code(rehearsalStartAuction(s, 'x', now: now)),
        RuleCode.auctionRunning,
      );
      s = _ok(rehearsalBid(s, now: now));
      s = _ok(rehearsalBid(s, now: now));
      expect(s.auction!.highestBidMillimes, 21000);
      expect(rehearsalBuyerNumber(s.auction!.highestBidderId!), 2);
      expect(
        _code(rehearsalBid(s, now: now.add(rehearsalAuctionLength))),
        RuleCode.auctionOver,
      );
      s = _ok(rehearsalCloseAuction(s));
      expect(s.auction!.status, AuctionStatus.sold);
      expect(s.sales.single.fromAuction, isTrue);
      expect(s.sales.single.buyer, 2);
      expect(s.stock['x'], 1);
      expect(_code(rehearsalCloseAuction(s)), RuleCode.auctionOver);
    });

    test('an auction with no bid closes unsold', () {
      var s = startRehearsal([_item('x', method: SellingMethod.auction)]);
      s = _ok(rehearsalStartAuction(s, 'x', now: now));
      s = _ok(rehearsalCloseAuction(s));
      expect(s.auction!.status, AuctionStatus.unsold);
      expect(s.sales, isEmpty);
    });

    test('fixed-price and auction products keep their own way of selling', () {
      var s = startRehearsal([
        _item('a'),
        _item('x', method: SellingMethod.auction),
      ]);
      expect(
        _code(rehearsalStartAuction(s, 'a', now: now)),
        RuleCode.notForSale,
      );
      s = _ok(rehearsalPin(s, 'x'));
      expect(_code(rehearsalBuy(s)), RuleCode.notForSale);
    });
  });

  group('pre-live check', () {
    test('network quality from a probe', () {
      expect(
        qualityFromProbe((online: false, roundTrip: Duration.zero)),
        LinkQuality.lost,
      );
      expect(
        qualityFromProbe((online: true, roundTrip: null)),
        LinkQuality.lost,
      );
      expect(
        qualityFromProbe((
          online: true,
          roundTrip: const Duration(milliseconds: 100),
        )),
        LinkQuality.excellent,
      );
      expect(
        qualityFromProbe((
          online: true,
          roundTrip: const Duration(milliseconds: 500),
        )),
        LinkQuality.good,
      );
      expect(
        qualityFromProbe((online: true, roundTrip: const Duration(seconds: 1))),
        LinkQuality.poor,
      );
    });

    test('a weak network warns and lowers the starting quality', () {
      expect(networkCheck(LinkQuality.poor), CheckState.warning);
      expect(networkCheck(LinkQuality.lost), CheckState.failed);
      expect(presetFor(LinkQuality.excellent), StreamPreset.p720);
      expect(presetFor(LinkQuality.good), StreamPreset.p540);
      expect(presetFor(LinkQuality.poor), StreamPreset.p360);
    });

    test('the live can start with warnings but not with a failure', () {
      const ok = CheckState.ok;
      expect(
        readyToGoLive((
          camera: ok,
          mic: ok,
          network: CheckState.warning,
          products: CheckState.warning,
        )),
        isTrue,
      );
      expect(
        readyToGoLive((
          camera: CheckState.failed,
          mic: ok,
          network: ok,
          products: ok,
        )),
        isFalse,
      );
      expect(
        readyToGoLive((
          camera: ok,
          mic: ok,
          network: CheckState.checking,
          products: ok,
        )),
        isFalse,
      );
    });
  });
}
