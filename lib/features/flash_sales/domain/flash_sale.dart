import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/core/result.dart';

part 'flash_sale.freezed.dart';

/// How the seller sets the sale price: a percentage off, or an amount off.
enum FlashDiscountKind { percent, amount }

/// Percentages offered as quick picks.
const List<int> flashPercentPicks = [10, 20, 30, 50];

/// Durations the seller picks from, in minutes.
const List<int> flashSaleMinutes = [1, 2, 5, 10, 15];

/// The most a percentage discount can take off.
const int maxFlashPercent = 90;

/// A temporary price on one fixed-price product during a live (scope 2.10).
///
/// The product's own price never changes: Buy Now takes [salePriceMillimes]
/// while the sale [isRunning], and each press at that price takes one of the
/// [quantity] sale pieces. One sale runs at a time per live.
@freezed
abstract class FlashSale with _$FlashSale {
  const factory FlashSale({
    required String id,
    required String liveId,
    required String itemId,
    required String sellerId,
    required FlashDiscountKind kind,
    required int value,
    required int regularPriceMillimes,
    required int salePriceMillimes,
    required int quantity,
    required DateTime startedAt,
    required DateTime endsAt,
    @Default(0) int claimed,

    /// Set when the last sale piece went or the seller stopped the sale.
    DateTime? endedAt,
  }) = _FlashSale;

  const FlashSale._();

  /// Sale pieces still at the sale price.
  int get left => quantity - claimed;

  /// Whether a press of Buy now gets the sale price.
  bool isRunning(DateTime now) =>
      endedAt == null && now.isBefore(endsAt) && claimed < quantity;

  /// Percentage taken off, rounded, for the label.
  int get percentOff =>
      ((regularPriceMillimes - salePriceMillimes) * 100 / regularPriceMillimes)
          .round();
}

/// The sale price, or null when the discount is out of range: a percentage
/// from 1 to [maxFlashPercent], or an amount below the price. Same rule as
/// `flash_sale_price` in SQL (rounded to the millime, half up).
int? flashSalePrice(int priceMillimes, FlashDiscountKind kind, int value) {
  if (priceMillimes <= 0 || value <= 0) return null;
  return switch (kind) {
    FlashDiscountKind.percent =>
      value <= maxFlashPercent
          ? (priceMillimes * (100 - value) / 100).round()
          : null,
    FlashDiscountKind.amount =>
      value < priceMillimes ? priceMillimes - value : null,
  };
}

/// Checks the seller's settings against the product.
Result<int> checkFlashSale({
  required int priceMillimes,
  required int stock,
  required FlashDiscountKind kind,
  required int value,
  required int quantity,
  required int minutes,
}) {
  final price = flashSalePrice(priceMillimes, kind, value);
  if (price == null ||
      quantity < 1 ||
      quantity > stock ||
      minutes < 1 ||
      minutes > 60) {
    return const Err(RuleFailure(RuleCode.invalidFlashSale));
  }
  return Ok(price);
}
