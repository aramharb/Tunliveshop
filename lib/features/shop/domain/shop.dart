import 'dart:math';

import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

part 'shop.freezed.dart';
part 'shop.g.dart';

/// A shop counts as new for this many days.
const int newShopDays = 30;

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

    /// New, used or both; empty when the seller has not said.
    @Default(<ItemCondition>[]) List<ItemCondition> conditions,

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

    /// Delivery is free when the order's products reach this amount
    /// (scope 2.16); null means never free.
    int? freeDeliveryFromMillimes,

    /// Days after delivery a buyer can report a problem or ask for a return
    /// (P2-06); 0 = no returns.
    @Default(7) int returnWindowDays,

    /// Usual days from the order to the buyer's door (scope 2.2), shown in
    /// the shop and the live room; null when the seller has not said.
    int? deliveryDays,

    /// When the shop was made; set by the server. Shops made in the last
    /// [newShopDays] days show as new sellers on the home page (P3-02).
    DateTime? createdAt,
  }) = _Shop;

  factory Shop.fromJson(Map<String, dynamic> json) => _$ShopFromJson(json);
}

/// Delivery fee the shop charges for [to] (scope 2.2, 3.9).
int deliveryFeeFor(Shop shop, Governorate to) =>
    shop.deliveryFees[to] ?? shop.defaultDeliveryFeeMillimes;

/// The lowest fee of [shop], for "delivery from".
int lowestDeliveryFee(Shop shop) =>
    [shop.defaultDeliveryFeeMillimes, ...shop.deliveryFees.values].reduce(min);

/// The delivery fee at checkout: free from the shop's threshold
/// ([Shop.freeDeliveryFromMillimes]), otherwise [deliveryFeeFor]. Same rule
/// as the server's `checkout_fee`.
int checkoutFee(Shop shop, Governorate to, int subtotalMillimes) {
  final free = shop.freeDeliveryFromMillimes;
  return free != null && subtotalMillimes >= free
      ? 0
      : deliveryFeeFor(shop, to);
}

/// Highest free-delivery threshold (10 000 DT).
const int maxFreeDeliveryFromMillimes = 10000000;

/// Highest fee a delivery may cost (a sanity limit, 100 DT).
const int maxDeliveryFeeMillimes = 100000;

/// Most days a shop can give as its usual delivery time.
const int maxDeliveryDays = 15;
