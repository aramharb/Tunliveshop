import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/flash_sales/data/flash_sale_repository.dart';
import 'package:souk_live/features/flash_sales/domain/flash_sale.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/seller_items/domain/pin_rule.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

/// Mock-mode flash sales with the rules of `start_flash_sale`.
class FakeFlashSaleRepository implements FlashSaleRepository {
  FakeFlashSaleRepository(this._db);

  final FakeBackend _db;

  @override
  Future<Result<FlashSale>> start({
    required String saleId,
    required String callerId,
    required String liveId,
    required String itemId,
    required FlashDiscountKind kind,
    required int value,
    required int quantity,
    required Duration duration,
  }) async {
    await _db.delay();
    final existing = _db.flashSales[saleId];
    if (existing != null) {
      return existing.sellerId == callerId
          ? Ok(existing)
          : const Err(RuleFailure(RuleCode.notOwner));
    }
    final live = _db.lives[liveId];
    if (live == null) return const Err(RuleFailure(RuleCode.notFound));
    if (live.sellerId != callerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    if (live.status != LiveStatus.live) {
      return const Err(RuleFailure(RuleCode.liveNotOn));
    }
    final item = _db.items[itemId];
    if (item == null || item.sellerId != callerId) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    if (item.sellingMethod != SellingMethod.fixedPrice ||
        item.status != ItemStatus.active) {
      return const Err(RuleFailure(RuleCode.notForSale));
    }
    final now = _db.clock();
    if (runningFlashSale(_db, liveId) != null) {
      return const Err(RuleFailure(RuleCode.flashSaleRunning));
    }
    final minutes = duration.inMinutes;
    final checked = checkFlashSale(
      priceMillimes: item.priceMillimes,
      stock: item.stock,
      kind: kind,
      value: value,
      quantity: quantity,
      minutes: duration == Duration(minutes: minutes) ? minutes : 0,
    );
    final int salePrice;
    switch (checked) {
      case Ok(:final value):
        salePrice = value;
      case Err(:final failure):
        return Err(failure);
    }
    if (!canPin(item)) return const Err(RuleFailure(RuleCode.notPinnable));

    final sale = FlashSale(
      id: saleId,
      liveId: liveId,
      itemId: itemId,
      sellerId: callerId,
      kind: kind,
      value: value,
      regularPriceMillimes: item.priceMillimes,
      salePriceMillimes: salePrice,
      quantity: quantity,
      startedAt: now,
      endsAt: now.add(duration),
    );
    _db
      ..flashSales[saleId] = sale
      ..pinned[liveId] = itemId
      ..notify();
    return Ok(sale);
  }

  @override
  Future<Result<FlashSale>> end({
    required String callerId,
    required String saleId,
  }) async {
    await _db.delay();
    final sale = _db.flashSales[saleId];
    if (sale == null) return const Err(RuleFailure(RuleCode.notFound));
    if (sale.sellerId != callerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    if (sale.endedAt != null) return Ok(sale);
    final now = _db.clock();
    final ended = sale.copyWith(
      endedAt: now.isBefore(sale.endsAt) ? now : sale.endsAt,
    );
    _db
      ..flashSales[saleId] = ended
      ..notify();
    return Ok(ended);
  }

  @override
  Stream<FlashSale?> watchLatest(String liveId) => _db.watch(() {
    final sales = _db.flashSales.values.where((s) => s.liveId == liveId);
    if (sales.isEmpty) return null;
    return sales.reduce((a, b) => b.startedAt.isAfter(a.startedAt) ? b : a);
  });
}

/// The sale running now in [liveId] (on [itemId] when given), as
/// `running_flash_sale` in SQL.
FlashSale? runningFlashSale(FakeBackend db, String liveId, {String? itemId}) {
  final now = db.clock();
  return db.flashSales.values
      .where(
        (s) =>
            s.liveId == liveId &&
            (itemId == null || s.itemId == itemId) &&
            s.isRunning(now),
      )
      .firstOrNull;
}

/// Buy Now at the sale price takes one sale piece; the last one ends the
/// sale. Returns the price to charge and the sale id, if any.
({int price, String? saleId}) claimFlashPrice(
  FakeBackend db,
  String liveId,
  SellerItem item,
) {
  final sale = runningFlashSale(db, liveId, itemId: item.id);
  if (sale == null) return (price: item.priceMillimes, saleId: null);
  final claimed = sale.claimed + 1;
  db.flashSales[sale.id] = sale.copyWith(
    claimed: claimed,
    endedAt: claimed >= sale.quantity ? db.clock() : null,
  );
  return (price: sale.salePriceMillimes, saleId: sale.id);
}
