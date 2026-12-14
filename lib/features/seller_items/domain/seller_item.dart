import 'package:freezed_annotation/freezed_annotation.dart';

part 'seller_item.freezed.dart';
part 'seller_item.g.dart';

/// An article in the seller's catalogue.
@freezed
abstract class SellerItem with _$SellerItem {
  const factory SellerItem({
    required String id,
    required String sellerId,
    required String title,
    required int priceMillimes,
    required int stock,
    String? size,
    String? color,
    String? photoUrl,
  }) = _SellerItem;

  factory SellerItem.fromJson(Map<String, dynamic> json) =>
      _$SellerItemFromJson(json);
}
