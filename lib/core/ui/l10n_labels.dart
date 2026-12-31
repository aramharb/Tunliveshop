import 'package:souk_live/features/live/domain/broadcast.dart';
import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/core/catalog/tags.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/finance/domain/finance.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/seller_items/domain/inventory.dart';
import 'package:souk_live/features/seller_items/domain/pin_rule.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Arabizi text for a failure. Raw codes never reach the user.
String failureText(AppLocalizations l10n, AppFailure failure) =>
    switch (failure) {
      NetworkFailure() => l10n.networkError,
      StockChangedFailure(:final stock) => l10n.itemStockChanged('$stock'),
      UnauthorizedFailure() => l10n.ruleNotOwner,
      StreamFailure() => l10n.liveFailed,
      UnknownFailure() => l10n.liveFailed,
      RuleFailure(:final code) => switch (code) {
        RuleCode.notPinnable => l10n.ruleNotPinnable,
        RuleCode.soldOut => l10n.ruleSoldOut,
        RuleCode.notForSale => l10n.ruleNotForSale,
        RuleCode.notOwner => l10n.ruleNotOwner,
        RuleCode.notFound => l10n.ruleNotFound,
        RuleCode.liveNotOn => l10n.ruleLiveNotOn,
        RuleCode.invalidUsername => l10n.ruleInvalidUsername,
        RuleCode.usernameTaken => l10n.ruleUsernameTaken,
        RuleCode.invalidPhone => l10n.ruleInvalidPhone,
        RuleCode.invalidName => l10n.ruleInvalidName,
        RuleCode.missingAddressField => l10n.ruleMissingAddressField,
        RuleCode.invalidFee => l10n.ruleInvalidFee,
        RuleCode.itemHasSales => l10n.ruleItemHasSales,
        RuleCode.invalidItem => l10n.ruleInvalidItem,
        RuleCode.invalidLive => l10n.ruleInvalidLive,
        RuleCode.scheduleInPast => l10n.ruleScheduleInPast,
        RuleCode.liveNotEditable => l10n.ruleLiveNotEditable,
        RuleCode.invalidAuction => l10n.ruleInvalidAuction,
        RuleCode.auctionRunning => l10n.ruleAuctionRunning,
        RuleCode.auctionOver => l10n.ruleAuctionOver,
        RuleCode.auctionNotOver => l10n.ruleAuctionNotOver,
        RuleCode.bidTooLow => l10n.ruleBidTooLow,
        RuleCode.alreadyHighest => l10n.ruleAlreadyHighest,
        RuleCode.invalidComment => l10n.ruleInvalidComment,
        RuleCode.notPinnableMessage => l10n.ruleNotPinnableMessage,
        RuleCode.orderNotOpen => l10n.ruleOrderNotOpen,
        RuleCode.emptyOrder => l10n.ruleEmptyOrder,
        RuleCode.wrongOrderStatus => l10n.ruleWrongOrderStatus,
        RuleCode.invalidReason => l10n.ruleInvalidReason,
        RuleCode.invalidCash => l10n.ruleInvalidCash,
        RuleCode.lastLine => l10n.ruleLastLine,
        RuleCode.invalidShipment => l10n.ruleInvalidShipment,
        RuleCode.requestOpen => l10n.ruleRequestOpen,
        RuleCode.returnWindowClosed => l10n.ruleReturnWindowClosed,
        RuleCode.invalidRequest => l10n.ruleInvalidRequest,
        RuleCode.alreadySeller => l10n.ruleAlreadySeller,
        RuleCode.applicationOpen => l10n.ruleApplicationOpen,
        RuleCode.limitReached => l10n.ruleLimitReached,
        RuleCode.alreadyReviewed => l10n.ruleAlreadyReviewed,
        RuleCode.invalidReview => l10n.ruleInvalidReview,
        RuleCode.blocked => l10n.ruleBlocked,
        RuleCode.invalidMessage => l10n.ruleInvalidMessage,
        RuleCode.invalidFlashSale => l10n.ruleInvalidFlashSale,
        RuleCode.flashSaleRunning => l10n.ruleFlashSaleRunning,
        RuleCode.invalidCoupon => l10n.ruleInvalidCoupon,
        RuleCode.couponCodeTaken => l10n.ruleCouponCodeTaken,
        RuleCode.couponNotValid => l10n.ruleCouponNotValid,
        RuleCode.couponMinimum => l10n.ruleCouponMinimum,
        RuleCode.couponUsedUp => l10n.ruleCouponUsedUp,
        RuleCode.couponFollowersOnly => l10n.ruleCouponFollowersOnly,
        RuleCode.invalidOffer => l10n.ruleInvalidOffer,
        RuleCode.offerClosed => l10n.ruleOfferClosed,
        RuleCode.offerAlreadyOpen => l10n.ruleOfferAlreadyOpen,
        RuleCode.couponReturningOnly => l10n.ruleCouponReturningOnly,
        RuleCode.invalidLoyalty => l10n.ruleInvalidLoyalty,
        RuleCode.muted => l10n.ruleMuted,
        RuleCode.blockedWord => l10n.ruleBlockedWord,
        RuleCode.invalidBlockedWord => l10n.ruleInvalidBlockedWord,
        RuleCode.invalidMute => l10n.ruleInvalidMute,
        RuleCode.verifiedBuyersOnly => l10n.ruleVerifiedBuyersOnly,
        RuleCode.invalidPoll => l10n.ruleInvalidPoll,
        RuleCode.pollOpen => l10n.rulePollOpen,
        RuleCode.pollClosed => l10n.rulePollClosed,
        RuleCode.reservationLimit => l10n.ruleReservationLimit,
        RuleCode.accountRestricted => l10n.ruleAccountRestricted,
        RuleCode.tooManyRequests => l10n.ruleTooManyRequests,
        RuleCode.invalidAppeal => l10n.ruleInvalidAppeal,
        RuleCode.appealOpen => l10n.ruleAppealOpen,
        RuleCode.invalidAutoBid => l10n.ruleInvalidAutoBid,
        RuleCode.preBiddingOff => l10n.rulePreBiddingOff,
        RuleCode.accountFrozen => l10n.ruleAccountFrozen,
        RuleCode.priceChanged => l10n.rulePriceChanged,
        RuleCode.alreadyOrdered => l10n.ruleAlreadyOrdered,
        RuleCode.buyerItemLimit => l10n.miniShopLimit,
        RuleCode.notAdmin => l10n.adminForbidden,
        RuleCode.sellerClosed => l10n.ruleSellerClosed,
        RuleCode.alreadyReported => l10n.reportSellerAlready,
      },
    };

/// The name of a category or subcategory in the app's language; the id
/// itself when it is not in the catalogue.
String categoryLabel(AppLocalizations l10n, String category) {
  final label = l10n.categoryName(category.replaceAll('.', '_'));
  return label.isEmpty ? category : label;
}

/// `7wayej · Mrawel`: a subcategory with its group in front.
String categoryPathLabel(AppLocalizations l10n, String category) {
  final group = groupOf(category);
  return [
    categoryLabel(l10n, group),
    if (group != category) categoryLabel(l10n, category),
  ].join(' · ');
}

/// The name of a tag; the tag itself for one typed before the catalogue.
String tagLabel(AppLocalizations l10n, String tag) {
  final label = l10n.tagName(tag);
  return label.isEmpty ? tag : label;
}

String tagGroupLabel(AppLocalizations l10n, TagGroup group) => switch (group) {
  TagGroup.forWhom => l10n.tagGroupForWhom,
  TagGroup.material => l10n.tagGroupMaterial,
  TagGroup.style => l10n.tagGroupStyle,
  TagGroup.occasion => l10n.tagGroupOccasion,
  TagGroup.season => l10n.tagGroupSeason,
  TagGroup.extras => l10n.tagGroupExtras,
};

String purchaseStatusLabel(AppLocalizations l10n, PurchaseStatus status) =>
    switch (status) {
      PurchaseStatus.reserved => l10n.purchaseStatusReserved,
      PurchaseStatus.backup => l10n.purchaseStatusBackup,
      PurchaseStatus.released => l10n.passedToNext,
    };

String sellingMethodLabel(AppLocalizations l10n, SellingMethod method) =>
    switch (method) {
      SellingMethod.fixedPrice => l10n.sellingMethodFixed,
      SellingMethod.auction => l10n.sellingMethodAuction,
    };

/// "7adher", or what the product still needs before it can be pinned.
String pinReadinessLabel(AppLocalizations l10n, SellerItem item) {
  final blockers = pinBlockers(item);
  if (blockers.isEmpty) return l10n.productReady;
  final missing = blockers
      .map(
        (b) => switch (b) {
          PinBlocker.notActive => l10n.pinMissingActive,
          PinBlocker.noCode => l10n.pinMissingCode,
          PinBlocker.noPrice => l10n.pinMissingPrice,
          PinBlocker.noStock => l10n.pinMissingStock,
        },
      )
      .join(', ');
  return l10n.productMissing(missing);
}

/// The price as buyers see it in lists: "15 DT", or "Men 15 DT" for an
/// auction, whose price is only where it starts.
String buyerPriceLabel(
  AppLocalizations l10n,
  SellingMethod method,
  int priceMillimes,
) => switch (method) {
  SellingMethod.fixedPrice => formatMillimesShort(priceMillimes),
  // In a right-to-left sentence "15 DT" would turn into "DT 15": keep it as
  // one left-to-right piece.
  SellingMethod.auction when l10n.localeName == 'ar' => l10n.priceFrom(
    '\u2066${formatMillimesShort(priceMillimes)}\u2069',
  ),
  SellingMethod.auction => l10n.priceFrom(formatMillimesShort(priceMillimes)),
};

String conditionLabel(AppLocalizations l10n, ItemCondition condition) =>
    switch (condition) {
      ItemCondition.brandNew => l10n.conditionNew,
      ItemCondition.secondHand => l10n.conditionSecondHand,
    };

String itemStatusLabel(AppLocalizations l10n, ItemStatus status) =>
    switch (status) {
      ItemStatus.draft => l10n.itemStatusDraft,
      ItemStatus.active => l10n.itemStatusActive,
      ItemStatus.inactive => l10n.itemStatusInactive,
    };

String stockFilterLabel(AppLocalizations l10n, StockFilter filter) =>
    switch (filter) {
      StockFilter.all => l10n.categoryAll,
      StockFilter.inStock => l10n.stockFilterInStock,
      StockFilter.lowStock => l10n.inventoryLowStock,
      StockFilter.soldOut => l10n.inventorySoldOut,
    };

String linkQualityLabel(AppLocalizations l10n, LinkQuality quality) =>
    switch (quality) {
      LinkQuality.excellent => l10n.linkExcellent,
      LinkQuality.good => l10n.linkGood,
      LinkQuality.poor => l10n.linkPoor,
      LinkQuality.lost => l10n.linkLost,
      LinkQuality.unknown => l10n.linkUnknown,
    };

/// The name of a dashboard range (P2-07, P2-09).
String rangeLabel(AppLocalizations l10n, FinanceRange r) => switch (r) {
  FinanceRange.today => l10n.financeRangeToday,
  FinanceRange.week => l10n.financeRangeWeek,
  FinanceRange.month => l10n.financeRangeMonth,
  FinanceRange.year => l10n.financeRangeYear,
  FinanceRange.all => l10n.financeRangeAll,
};
