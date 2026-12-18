import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/live/domain/buyer_panel.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

const _fixed = SellerItem(
  id: 'i1',
  sellerId: 's1',
  code: 1,
  title: 'Sbadri',
  category: 'shoes',
  priceMillimes: 120000,
  stock: 2,
);

final _auctionItem = _fixed.copyWith(sellingMethod: SellingMethod.auction);

Auction _auction(AuctionStatus status) => Auction(
  id: 'a1',
  liveId: 'l1',
  itemId: 'i1',
  sellerId: 's1',
  startPriceMillimes: 10000,
  minIncrementMillimes: 1000,
  mode: AuctionMode.values.first,
  startedAt: DateTime(2026, 12, 18, 20),
  endsAt: DateTime(2026, 12, 18, 20, 1),
  status: status,
);

BuyerPanel _panel({
  String? me = 'b1',
  SellerItem? item = _fixed,
  Auction? auction,
  bool giveawayOn = false,
  bool verifiedOnly = false,
  bool iAmVerified = false,
  PurchaseStatus? myPlace,
  bool preBiddingOpen = false,
  bool hasPreBid = false,
}) => buyerPanelFor(
  me: me,
  item: item,
  auction: auction,
  giveawayOn: giveawayOn,
  verifiedOnly: verifiedOnly,
  iAmVerified: iAmVerified,
  myPlace: myPlace,
  preBiddingOpen: preBiddingOpen,
  hasPreBid: hasPreBid,
);

void main() {
  group('nothing on show', () {
    test('a line, or the giveaway pill when one is on', () {
      expect(_panel(item: null), BuyerPanel.nothingOnShow);
      expect(_panel(item: null, giveawayOn: true), BuyerPanel.giveaway);
    });
  });

  test('the seller and signed-out viewers get no buyer buttons', () {
    expect(_panel(me: 's1'), BuyerPanel.hidden);
    expect(_panel(me: null), BuyerPanel.hidden);
  });

  group('fixed price', () {
    test('with stock: offer and Buy Now', () {
      expect(_panel(), BuyerPanel.buyNow);
    });
    test('every unit held: join the line only, no offer', () {
      expect(_panel(item: _fixed.copyWith(stock: 0)), BuyerPanel.joinLine);
    });
    test('my own place wins over the stock', () {
      expect(_panel(myPlace: PurchaseStatus.reserved), BuyerPanel.holding);
      expect(_panel(myPlace: PurchaseStatus.backup), BuyerPanel.waitingInLine);
      expect(_panel(myPlace: PurchaseStatus.released), BuyerPanel.buyNow);
    });
    test('taken off sale: sold out', () {
      expect(
        _panel(item: _fixed.copyWith(status: ItemStatus.inactive)),
        BuyerPanel.soldOut,
      );
    });
    test('verified-only live and I am not verified', () {
      expect(_panel(verifiedOnly: true), BuyerPanel.verifiedOnly);
      expect(_panel(verifiedOnly: true, iAmVerified: true), BuyerPanel.buyNow);
    });
  });

  group('auction', () {
    test('not started: pre-bid when open, else a waiting pill', () {
      expect(_panel(item: _auctionItem), BuyerPanel.auctionSoon);
      expect(
        _panel(item: _auctionItem, preBiddingOpen: true),
        BuyerPanel.preBid,
      );
      expect(_panel(item: _auctionItem, hasPreBid: true), BuyerPanel.preBid);
    });
    test('running: bid buttons; over: a pill', () {
      expect(
        _panel(item: _auctionItem, auction: _auction(AuctionStatus.running)),
        BuyerPanel.bidding,
      );
      expect(
        _panel(item: _auctionItem, auction: _auction(AuctionStatus.sold)),
        BuyerPanel.auctionOver,
      );
      expect(
        _panel(item: _auctionItem, auction: _auction(AuctionStatus.unsold)),
        BuyerPanel.auctionOver,
      );
    });
    test('never a Buy button on an auction', () {
      for (final open in [true, false]) {
        expect(
          _panel(item: _auctionItem, preBiddingOpen: open),
          isNot(anyOf(BuyerPanel.buyNow, BuyerPanel.joinLine)),
        );
      }
    });
  });
}
