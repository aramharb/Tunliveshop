import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

/// What a buyer can do with the product on show, decided by how the seller
/// set it up (owner, 18 Dec 2026): the live room shows only the buttons that
/// fit, never a Buy button on an auction or a bid button on a fixed price.
enum BuyerPanel {
  /// The seller, or nobody signed in: no buyer buttons.
  hidden,

  /// Nothing on show yet: a line saying so.
  nothingOnShow,

  /// A giveaway is on and nothing is for sale. Layout only until the owner's
  /// legal check (P3-08): a pill, nothing to press.
  giveaway,

  /// The live is for verified buyers and this buyer is not one yet.
  verifiedOnly,

  /// Fixed price with stock: "A3ti soumek" and "Echri taw".
  buyNow,

  /// Fixed price, every unit held: one button to wait as a backup.
  joinLine,

  /// The buyer holds a unit: one button to their order in this live.
  holding,

  /// The buyer waits as a backup: a pill, nothing to press.
  waitingInLine,

  /// No longer for sale: a pill.
  soldOut,

  /// Auction not started, pre-bidding open: one button to bid ahead.
  preBid,

  /// Auction not started, no pre-bidding: a pill.
  auctionSoon,

  /// Auction running: "Maximum" and "Mise".
  bidding,

  /// Auction over: a pill, the result is on the line above.
  auctionOver,
}

/// Picks the buyer panel for the product on show.
///
/// [auction] is the latest auction of [item] in this live, if any;
/// [myPlace] is the buyer's own place in the Buy Now line for [item].
BuyerPanel buyerPanelFor({
  required String? me,
  required SellerItem? item,
  required Auction? auction,
  required bool giveawayOn,
  required bool verifiedOnly,
  required bool iAmVerified,
  required PurchaseStatus? myPlace,
  required bool preBiddingOpen,
  required bool hasPreBid,
}) {
  if (item == null) {
    return giveawayOn ? BuyerPanel.giveaway : BuyerPanel.nothingOnShow;
  }
  if (me == null || me == item.sellerId) return BuyerPanel.hidden;
  if (auction != null) {
    return auction.status == AuctionStatus.running
        ? (verifiedOnly && !iAmVerified
              ? BuyerPanel.verifiedOnly
              : BuyerPanel.bidding)
        : BuyerPanel.auctionOver;
  }
  switch (item.sellingMethod) {
    case SellingMethod.auction:
      if (!preBiddingOpen && !hasPreBid) return BuyerPanel.auctionSoon;
      return verifiedOnly && !iAmVerified
          ? BuyerPanel.verifiedOnly
          : BuyerPanel.preBid;
    case SellingMethod.fixedPrice:
      switch (myPlace) {
        case PurchaseStatus.reserved:
          return BuyerPanel.holding;
        case PurchaseStatus.backup:
          return BuyerPanel.waitingInLine;
        case PurchaseStatus.released || null:
          break;
      }
      if (item.status != ItemStatus.active) return BuyerPanel.soldOut;
      if (verifiedOnly && !iAmVerified) return BuyerPanel.verifiedOnly;
      return item.stock > 0 ? BuyerPanel.buyNow : BuyerPanel.joinLine;
  }
}
