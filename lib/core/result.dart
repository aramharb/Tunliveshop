/// Outcome of an operation that can fail, passed across layers instead of
/// throwing into widgets.
sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final AppFailure failure;
}

/// Typed failures. Add cases here; switches over them stay exhaustive.
sealed class AppFailure {
  const AppFailure();
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure();
}

final class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure();
}

final class StreamFailure extends AppFailure {
  const StreamFailure(this.reason);
  final String reason;
}

/// A product form was opened before a sale: the stock is now [stock], and
/// nothing was saved (ADR 0021, stock edits).
final class StockChangedFailure extends AppFailure {
  const StockChangedFailure(this.stock);
  final int stock;
}

/// A business rule refused the action. [code] is stable and maps to an
/// Arabizi message in the UI (never show raw codes to users).
final class RuleFailure extends AppFailure {
  const RuleFailure(this.code);
  final RuleCode code;
}

enum RuleCode {
  /// The product is missing a code, a price or a quantity (scope 18.2).
  notPinnable,

  /// No unit left and the line of backups is full.
  soldOut,

  /// The product cannot be bought this way (auction, or the seller's own).
  notForSale,
  notOwner,
  notFound,
  liveNotOn,

  /// Profile and address input (P1-01).
  invalidUsername,
  usernameTaken,
  invalidPhone,
  invalidName,
  missingAddressField,

  /// Shop (P1-02): a delivery fee below 0 or above the limit.
  invalidFee,

  /// Inventory (P1-03): a product that was bought cannot be deleted.
  itemHasSales,

  /// Inventory (P1-03): missing title, category, price or a bad quantity.
  invalidItem,

  /// Live preparation (P1-04).
  invalidLive,
  scheduleInPast,
  liveNotEditable,

  /// Auctions (P1-07).
  invalidAuction,
  auctionRunning,
  auctionOver,
  auctionNotOver,
  bidTooLow,
  alreadyHighest,

  /// Live chat (P1-08): an empty comment or one over 200 characters.
  invalidComment,

  /// Live chat (P1-08): only comments and seller messages can be pinned.
  notPinnableMessage,

  /// Checkout (P1-11): the order was already sent, confirmed or closed.
  orderNotOpen,

  /// Checkout (P1-11): nothing reserved in the order any more.
  emptyOrder,

  /// Orders (P1-12): not possible in the order's current status.
  wrongOrderStatus,

  /// Orders (P1-12): a cancel reason must be 3 to 300 characters.
  invalidReason,

  /// Delivery (P2-01): the cash collected or who collected it is missing.
  invalidCash,

  /// Orders (P2-02): the last product cannot be taken out; cancel the order.
  lastLine,

  /// Delivery (P2-03): carrier or tracking too long, or 1 to 10 packages.
  invalidShipment,

  /// Requests (P2-06): the order already has a request being handled.
  requestOpen,

  /// Requests (P2-06): the shop's return window after delivery is over.
  returnWindowClosed,

  /// Requests (P2-06): more than 5 photos, or a refund above the order total.
  invalidRequest,

  /// Already a seller: nothing to apply for (P2-08).
  alreadySeller,

  /// A seller application is already waiting for the owner (P2-08).
  applicationOpen,

  /// A per-person limit is reached, such as 20 saved searches (P3-01).
  limitReached,

  /// Reviews (P3-05): this order already has a review.
  alreadyReviewed,

  /// Reviews (P3-05): stars outside 1 to 5, a text over 1000 characters,
  /// more than 3 photos, or an empty answer.
  invalidReview,

  /// Messages (P3-04): one of the two blocked the other.
  blocked,

  /// Messages (P3-04): empty or over 1000 characters.
  invalidMessage,

  /// Flash sale settings out of range (P3-06).
  invalidFlashSale,

  /// Another flash sale is running in the live (P3-06).
  flashSaleRunning,

  /// Coupons (P3-07): code, discount or validity out of range.
  invalidCoupon,

  /// Coupons (P3-07): the seller already has that code.
  couponCodeTaken,

  /// Coupons (P3-07): unknown, switched off or expired code.
  couponNotValid,

  /// Coupons (P3-07): the order is below the code minimum.
  couponMinimum,

  /// Coupons (P3-07): no uses left, or this buyer used it.
  couponUsedUp,

  /// Coupons (P3-07): only for the shop followers.
  couponFollowersOnly,

  /// Price offers (P3-07): an amount below half the price or not below it,
  /// or a counter not between the offer and the price.
  invalidOffer,

  /// Price offers (P3-07): already answered, withdrawn, expired or the live
  /// is over.
  offerClosed,

  /// Price offers (P3-07): this buyer already has an open offer on it.
  offerAlreadyOpen,

  /// Coupons (P3-09): only for buyers with a completed order in the shop.
  couponReturningOnly,

  /// Loyalty program settings out of range (P3-09).
  invalidLoyalty,

  /// Audience (P3-10): the seller muted this viewer for a while.
  muted,

  /// Audience (P3-10): the comment has a word the seller blocked.
  blockedWord,

  /// Audience (P3-10): a blocked word must be one word of 2 to 30 characters.
  invalidBlockedWord,

  /// Audience (P3-10): mute for 5, 15 or 60 minutes, never the seller.
  invalidMute,

  /// Audience (P3-10): this live sells to verified buyers only.
  verifiedBuyersOnly,

  /// Audience (P3-10): a poll needs a question and 2 to 4 answers.
  invalidPoll,

  /// Audience (P3-10): another poll is open in this live.
  pollOpen,

  /// Audience (P3-10): the poll is closed or the live is over.
  pollClosed,

  /// Trust (P3-12): too many purchases or bids still waiting on a seller.
  reservationLimit,

  /// Trust (P3-12): the owner blocked this account from buying.
  accountRestricted,

  /// Trust (P3-12): too many actions in a short time.
  tooManyRequests,

  /// Trust (P3-12): an appeal needs 10 to 500 characters and a restriction.
  invalidAppeal,

  /// Trust (P3-12): an appeal is already waiting for an answer.
  appealOpen,

  /// Auctions (P4-01): an automatic bid max must be above 0 and at most
  /// 100 000 DT.
  invalidAutoBid,

  /// Pre-bids (P4-02): the seller did not open pre-bidding on this product.
  preBiddingOff,

  /// Account safety: the account was reported as hacked, so its shop, lives,
  /// orders and messages wait for the owner's check.
  accountFrozen,

  /// Outside a live (ADR 0021): the price or the total went up since the
  /// buyer saw it. Nothing is held; show the new one to confirm.
  priceChanged,

  /// Outside a live (ADR 0021): the buyer already has this product in an
  /// order the seller has not confirmed.
  alreadyOrdered,

  /// Mini boutique (ADR 0022): a buyer already has 5 items on sale.
  buyerItemLimit,

  /// Scores (scope 18.7): only an admin may do this.
  notAdmin,

  /// Scores (scope 18.7): the seller's profile is closed, so no live, no new
  /// product and no new order.
  sellerClosed,

  /// Scores (scope 18.7): the buyer already has an open report on this seller.
  alreadyReported,
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure(this.error);
  final Object error;
}
