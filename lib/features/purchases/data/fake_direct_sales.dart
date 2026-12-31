import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/flash_sales/data/fake_flash_sale_repository.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/score/data/fake_score_repository.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/trust/data/fake_trust_repository.dart';

/// `is_blocked_between()`: either side blocked the other.
bool fakeBlockedBetween(FakeBackend db, String a, String b) =>
    db.blocks.contains((a, b)) || db.blocks.contains((b, a));

/// `check_direct_sale()`: why [buyerId] cannot buy [item] outside a live
/// now (ADR 0021), in the server's order; null when they can.
RuleCode? fakeDirectSaleRefusal(
  FakeBackend db,
  SellerItem item,
  String buyerId,
) {
  if (item.sellerId == buyerId ||
      item.sellingMethod != SellingMethod.fixedPrice ||
      item.status != ItemStatus.active ||
      item.liveOnly ||
      fakeIsFrozen(db, item.sellerId)) {
    return RuleCode.notForSale;
  }
  if (fakeClosedRefusal(db, item.sellerId) case final code?) return code;
  if (fakeBlockedBetween(db, buyerId, item.sellerId)) return RuleCode.blocked;
  final onSaleInLive = db.lives.values.any(
    (l) =>
        l.sellerId == item.sellerId &&
        l.status == LiveStatus.live &&
        runningFlashSale(db, l.id, itemId: item.id) != null,
  );
  if (onSaleInLive) return RuleCode.flashSaleRunning;
  final ordered = db.purchases.values.any((p) {
    if (p.itemId != item.id ||
        p.buyerId != buyerId ||
        p.status == PurchaseStatus.released) {
      return false;
    }
    final status = db.orders[p.orderId]?.status;
    return status == null ||
        status == OrderStatus.open ||
        status == OrderStatus.awaitingSeller;
  });
  if (ordered) return RuleCode.alreadyOrdered;
  if (item.stock <= 0) return RuleCode.soldOut;
  return null;
}

/// `hold_direct()` with its triggers: takes one piece at [priceMillimes] in
/// a new open order. Run [fakeDirectSaleRefusal] and
/// `fakeReservationRefusal` first.
({Purchase purchase, Order order}) holdFakeDirect(
  FakeBackend db, {
  required String purchaseId,
  required SellerItem item,
  required String buyerId,
  required int priceMillimes,
  String? offerId,
}) {
  final now = db.clock();
  final order = newFakeOrder(
    db,
    liveId: null,
    sellerId: item.sellerId,
    buyerId: buyerId,
  );
  final purchase = Purchase(
    id: purchaseId,
    liveId: null,
    itemId: item.id,
    buyerId: buyerId,
    sellerId: item.sellerId,
    priceMillimes: priceMillimes,
    position: 1,
    status: PurchaseStatus.reserved,
    createdAt: now,
    offerId: offerId,
    orderId: order.id,
  );
  putFakeOrder(db, order);
  db.purchases[purchaseId] = purchase;
  db.takeOneFromStock(item);
  return (purchase: purchase, order: order);
}
