import 'package:souk_live/features/audience/data/fake_audience_repository.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/trust/data/fake_trust_repository.dart';
import 'package:souk_live/features/flash_sales/data/fake_flash_sale_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/purchases/data/purchase_repository.dart';
import 'package:souk_live/features/purchases/domain/buy_now.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/score/data/fake_score_repository.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

/// Mock-mode Buy Now, with the same rules as the backend functions. Dart runs
/// one event at a time, so each call below is atomic like the database
/// transaction.
class FakePurchaseRepository implements PurchaseRepository {
  FakePurchaseRepository(this._db);

  final FakeBackend _db;

  List<Purchase> _line(String liveId, String itemId) => _db.purchases.values
      .where((p) => p.liveId == liveId && p.itemId == itemId)
      .toList();

  @override
  Future<Result<Purchase>> buyNow({
    required String purchaseId,
    required String liveId,
    required String itemId,
    required String buyerId,
  }) async {
    await _db.delay();
    final existing = _db.purchases[purchaseId];
    if (existing != null) return Ok(existing);

    final live = _db.lives[liveId];
    if (live == null) return const Err(RuleFailure(RuleCode.notFound));
    if (fakeClosedRefusal(_db, live.sellerId) case final code?) {
      return Err(RuleFailure(code));
    }
    if (live.status != LiveStatus.live) {
      return const Err(RuleFailure(RuleCode.liveNotOn));
    }
    final item = _db.items[itemId];
    if (item == null || item.sellerId != live.sellerId) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    if (item.sellingMethod != SellingMethod.fixedPrice ||
        item.status != ItemStatus.active) {
      return const Err(RuleFailure(RuleCode.notForSale));
    }
    if (buyerId == live.sellerId) {
      return const Err(RuleFailure(RuleCode.notForSale));
    }
    if (fakeBuyerRefusal(_db, liveId, buyerId) case final code?) {
      return Err(RuleFailure(code));
    }
    if (fakeReservationRefusal(_db, buyerId) case final code?) {
      return Err(RuleFailure(code));
    }

    switch (decideBuyNow(
      buyerId: buyerId,
      stock: item.stock,
      line: _line(liveId, itemId),
    )) {
      case AlreadyInLine(:final purchase):
        return Ok(purchase);
      case SoldOut():
        return const Err(RuleFailure(RuleCode.soldOut));
      case NewInLine(:final position, :final status):
        final flash = claimFlashPrice(_db, liveId, item);
        final purchase = Purchase(
          id: purchaseId,
          liveId: liveId,
          itemId: itemId,
          buyerId: buyerId,
          sellerId: live.sellerId,
          priceMillimes: flash.price,
          position: position,
          status: status,
          createdAt: _db.clock(),
          flashSaleId: flash.saleId,
        );
        _db.purchases[purchaseId] = purchase;
        if (status == PurchaseStatus.reserved) {
          _db.takeOneFromStock(item);
          notifyFakeHeld(_db, purchase);
        }
        notifyFakeBuyRequest(_db, purchase);
        _db.notify();
        return Ok(purchase);
    }
  }

  /// The product is in an order being prepared or on its way (P2-01): it can
  /// no longer be passed on and is no longer an open purchase.
  bool _inProgress(Purchase p) {
    final order = _db.orders[p.orderId];
    return order != null &&
        !order.acceptsLines &&
        order.status != OrderStatus.cancelled &&
        order.status != OrderStatus.expired;
  }

  @override
  Future<Result<void>> passToNext({
    required String purchaseId,
    required String sellerId,
  }) async {
    await _db.delay();
    final purchase = _db.purchases[purchaseId];
    if (purchase == null) return const Err(RuleFailure(RuleCode.notFound));
    if (purchase.sellerId != sellerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    if (_inProgress(purchase)) {
      return const Err(RuleFailure(RuleCode.wrongOrderStatus));
    }
    // Alone in its order: the seller cancels the order instead (ADR 0021).
    if (purchase.liveId == null &&
        (_db.orders[purchase.orderId]?.acceptsLines ?? false)) {
      return const Err(RuleFailure(RuleCode.lastLine));
    }
    releaseFakePurchase(_db, purchaseId);
    _db.notify();
    return const Ok(null);
  }

  @override
  Stream<List<Purchase>> watchForLive(String liveId) => _db.watch(
    () =>
        _db.purchases.values.where((p) => p.liveId == liveId).toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
  );

  @override
  Stream<List<Purchase>> watchOpenForSeller(String sellerId) => _db.watch(
    () =>
        _db.purchases.values
            .where(
              (p) =>
                  p.sellerId == sellerId &&
                  p.liveId != null &&
                  p.status != PurchaseStatus.released &&
                  !_inProgress(p),
            )
            .toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
  );

  @override
  Stream<List<Purchase>> watchBuyerInLive({
    required String buyerId,
    required String liveId,
  }) => _db.watch(
    () => _db.purchases.values
        .where((p) => p.buyerId == buyerId && p.liveId == liveId)
        .toList(),
  );
}

/// Releases a purchase like `pass_to_next`: a reserved unit goes to the next
/// backup in line, or back to the stock. Releasing twice changes nothing.
void releaseFakePurchase(FakeBackend db, String purchaseId) {
  final purchase = db.purchases[purchaseId];
  if (purchase == null || purchase.status == PurchaseStatus.released) return;
  final wasHolding = purchase.status == PurchaseStatus.reserved;
  db.purchases[purchaseId] = purchase.copyWith(status: PurchaseStatus.released);
  if (!wasHolding) return;
  final line =
      db.purchases.values
          .where(
            (p) => p.liveId == purchase.liveId && p.itemId == purchase.itemId,
          )
          .toList()
        ..sort((a, b) => a.position.compareTo(b.position));
  // Nobody new gets a piece of a closed seller: it goes back to stock.
  final next = fakeIsClosed(db, purchase.sellerId) ? null : nextBackup(line);
  if (next != null) {
    db.purchases[next.id] = next.copyWith(status: PurchaseStatus.reserved);
    notifyFakeHeld(db, next);
  } else {
    db.putOneBackInStock(purchase.itemId);
  }
}

/// Tells the buyer a piece is held for them (`notify_purchase`). Outside a
/// live it points at the order.
void notifyFakeHeld(FakeBackend db, Purchase p) =>
    db.notifyUser(p.buyerId, NotificationKind.purchaseConfirmed, {
      if (p.liveId != null) 'live_id': p.liveId else 'order_id': p.orderId,
      'item_id': p.itemId,
      'amount_millimes': p.priceMillimes,
    });

/// The phone a seller sees for a buyer, like `buyer_contact_phone`: the one
/// on their profile, or the one on their default delivery address.
String? fakeBuyerPhone(FakeBackend db, String buyerId) {
  final own = db.users[buyerId]?.phone;
  if (own != null) return own;
  final addresses = db.addresses.values.where((a) => a.userId == buyerId);
  return (addresses.where((a) => a.isDefault).firstOrNull ??
          addresses.firstOrNull)
      ?.phone;
}

/// Tells the seller who pressed Buy Now, with their phone, like
/// `notify_purchase`. Sent for every press, held or in line.
void notifyFakeBuyRequest(FakeBackend db, Purchase p) {
  final item = db.items[p.itemId];
  db.notifyUser(p.sellerId, NotificationKind.buyRequest, {
    'live_id': p.liveId,
    'item_id': p.itemId,
    'purchase_id': p.id,
    'buyer_id': p.buyerId,
    'buyer_name': db.users[p.buyerId]?.displayName ?? '',
    'buyer_phone': fakeBuyerPhone(db, p.buyerId),
    'title': item?.title ?? '',
    'code': item?.code,
    'amount_millimes': p.priceMillimes,
    'position': p.position,
  });
}
