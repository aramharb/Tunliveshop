import 'package:freezed_annotation/freezed_annotation.dart';

part 'purchase.freezed.dart';
part 'purchase.g.dart';

/// reserved: the unit is held for this buyer.
/// backup: the buyer pressed Buy after the stock ran out and waits in line.
/// released: the seller passed this buyer over (did not confirm).
enum PurchaseStatus { reserved, backup, released }

/// One press of Buy Now (scope 2.8, 3.6, 18.1), in a live or outside one
/// (ADR 0021).
///
/// [id] is generated on the phone so a retry never buys twice (FE-15).
/// [position] is the order of pressing for this product in this live,
/// starting at 1. The price is kept as it was when the buyer pressed (4.3).
@freezed
abstract class Purchase with _$Purchase {
  const factory Purchase({
    required String id,

    /// Null when bought outside a live; [position] is then always 1.
    required String? liveId,
    required String itemId,
    required String buyerId,
    required String sellerId,
    required int priceMillimes,
    required int position,
    required PurchaseStatus status,
    required DateTime createdAt,

    /// Set when the purchase is an auction win (P1-07).
    String? auctionId,

    /// Set when the buyer got the flash sale price (P3-06).
    String? flashSaleId,

    /// The price offer it came from (P3-07), if any.
    String? offerId,

    /// The order it is a line of (P1-10): set while reserved, kept after the
    /// order itself expired or was cancelled, so the order keeps its history.
    String? orderId,
  }) = _Purchase;

  factory Purchase.fromJson(Map<String, dynamic> json) =>
      _$PurchaseFromJson(json);
}
