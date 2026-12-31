import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/features/profile/domain/tunisia.dart';

part 'seller_item.freezed.dart';
part 'seller_item.g.dart';

/// How a product is sold in a live (scope 2.3).
enum SellingMethod { fixedPrice, auction }

/// New or second-hand (scope 2.3).
enum ItemCondition { brandNew, secondHand }

/// Draft: saved with minimal information, never shown or pinned. Active: on
/// sale. Inactive: hidden by the seller, kept for later (scope 2.3).
enum ItemStatus { draft, active, inactive }

/// A product in the seller's inventory. Money is integer millimes (FE-27).
///
/// [code] is generated automatically and unique per seller (scope 2.3); the UI
/// shows it as `#001`. [stock] is the quantity still available to buy;
/// reserved units are counted from purchases, sold units in [soldCount].
/// For an auction, [priceMillimes] is the starting price.
@freezed
abstract class SellerItem with _$SellerItem {
  const factory SellerItem({
    required String id,
    required String sellerId,
    required int code,
    required String title,
    required String category,
    required int priceMillimes,
    required int stock,
    @Default(SellingMethod.fixedPrice) SellingMethod sellingMethod,
    @Default(ItemStatus.active) ItemStatus status,
    String? description,
    String? size,
    String? color,
    ItemCondition? condition,
    @Default(<String>[]) List<String> photoUrls,

    /// Ticked from the tag catalogue, 10 at most (scope 18.6).
    @Default(<String>[]) List<String> tags,

    /// Sold only during lives, not from the shop page (scope 2.3).
    @Default(false) bool liveOnly,
    @Default(0) int soldCount,

    /// Where the item is, for a buyer's mini boutique (ADR 0022). Ignored for
    /// a seller, whose shop decides.
    Governorate? governorate,
  }) = _SellerItem;

  factory SellerItem.fromJson(Map<String, dynamic> json) =>
      _$SellerItemFromJson(json);
}

/// `#001`, `#025`: how product codes are shown and searched.
String formatProductCode(int code) => '#${code.toString().padLeft(3, '0')}';

/// Stock at or under this shows a low-stock warning (scope 2.3).
const int lowStockThreshold = 1;
