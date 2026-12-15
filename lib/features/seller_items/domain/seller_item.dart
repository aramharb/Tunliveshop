import 'package:freezed_annotation/freezed_annotation.dart';

part 'seller_item.freezed.dart';
part 'seller_item.g.dart';

/// How a product is sold in a live (scope 2.3).
enum SellingMethod { fixedPrice, auction }

/// A product in the seller's inventory. Money is integer millimes (FE-27).
///
/// [code] is generated automatically and unique per seller (scope 2.3); the UI
/// shows it as `#001`. [stock] is the quantity still available to buy.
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
    String? size,
    String? color,
    String? condition,
    String? photoUrl,
  }) = _SellerItem;

  factory SellerItem.fromJson(Map<String, dynamic> json) =>
      _$SellerItemFromJson(json);
}

/// `#001`, `#025`: how product codes are shown and searched.
String formatProductCode(int code) => '#${code.toString().padLeft(3, '0')}';
