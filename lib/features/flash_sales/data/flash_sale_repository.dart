import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/flash_sales/domain/flash_sale.dart';

/// Flash sales in a live (P3-06). Real implementation: Edge Function
/// `flash-sale` (start, end) and the `flash_sales` table (read, Realtime).
abstract interface class FlashSaleRepository {
  /// Starts a sale on a fixed-price product and pins it. Refused with
  /// `flashSaleRunning` while another runs in the live, `invalidFlashSale`
  /// for settings out of range, `notForSale` for an auction product.
  /// Retrying with the same [saleId] starts nothing new.
  Future<Result<FlashSale>> start({
    required String saleId,
    required String callerId,
    required String liveId,
    required String itemId,
    required FlashDiscountKind kind,
    required int value,
    required int quantity,
    required Duration duration,
  });

  /// The seller stops the sale early; the regular price is back at once.
  Future<Result<FlashSale>> end({
    required String callerId,
    required String saleId,
  });

  /// The live's latest sale, running or not.
  Stream<FlashSale?> watchLatest(String liveId);
}
