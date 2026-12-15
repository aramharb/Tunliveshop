import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/features/profile/domain/tunisia.dart';

part 'shop.freezed.dart';
part 'shop.g.dart';

/// A seller's shop (scope 2.2). One per seller; [sellerId] is the key.
/// Money is in millimes.
@freezed
abstract class Shop with _$Shop {
  const factory Shop({
    required String sellerId,
    required String name,
    String? description,
    String? logoUrl,
    String? coverUrl,
    @Default(<String>[]) List<String> categories,

    /// `+216XXXXXXXX`, shown to buyers on the shop page.
    String? contactPhone,
    Governorate? governorate,
    String? city,

    /// Fee for governorates not listed in [deliveryFees].
    @Default(7000) int defaultDeliveryFeeMillimes,
    @Default(<Governorate, int>{}) Map<Governorate, int> deliveryFees,
    String? deliveryPolicy,
    String? returnPolicy,
    String? exchangePolicy,
  }) = _Shop;

  factory Shop.fromJson(Map<String, dynamic> json) => _$ShopFromJson(json);
}

/// Delivery fee the shop charges for [to] (scope 2.2, 3.9).
int deliveryFeeFor(Shop shop, Governorate to) =>
    shop.deliveryFees[to] ?? shop.defaultDeliveryFeeMillimes;

/// Highest fee a delivery may cost (a sanity limit, 100 DT).
const int maxDeliveryFeeMillimes = 100000;
