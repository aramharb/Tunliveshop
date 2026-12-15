import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/orders/data/order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/shop/domain/shop.dart';

/// Mock-mode orders, grouped like the SQL trigger groups them.
class FakeOrderRepository implements OrderRepository {
  FakeOrderRepository(this._db);

  final FakeBackend _db;

  @override
  Stream<OrderSummary?> watchMyOrderInLive({
    required String buyerId,
    required String liveId,
  }) => _db.watch(
    () => _summaries().where((o) {
      return o.order.buyerId == buyerId &&
          o.order.liveId == liveId &&
          o.order.isActive;
    }).firstOrNull,
  );

  @override
  Stream<List<OrderSummary>> watchSellerOrders(String sellerId) => _db.watch(
    () => _summaries().where((o) => o.order.sellerId == sellerId).toList(),
  );

  @override
  Stream<List<OrderSummary>> watchBuyerOrders(String buyerId) => _db.watch(
    () => _summaries().where((o) => o.order.buyerId == buyerId).toList(),
  );

  @override
  Stream<OrderSummary?> watchOrder({
    required String orderId,
    required String userId,
  }) => _db.watch(
    () => _summaries().where((o) {
      return o.order.id == orderId &&
          (o.order.buyerId == userId || o.order.sellerId == userId);
    }).firstOrNull,
  );

  @override
  Future<Result<OrderSummary>> checkout({
    required String orderId,
    required String buyerId,
    required String addressId,
  }) async {
    await _db.delay();
    final summary = _summaries().where((o) => o.order.id == orderId);
    final order = _db.orders[orderId];
    if (order == null || order.buyerId != buyerId) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    if (order.status != OrderStatus.open) {
      return const Err(RuleFailure(RuleCode.orderNotOpen));
    }
    if (summary.isEmpty) return const Err(RuleFailure(RuleCode.emptyOrder));
    final address = _db.addresses[addressId];
    if (address == null || address.userId != buyerId) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    final shop =
        _db.shops[order.sellerId] ?? Shop(sellerId: order.sellerId, name: '');
    _db.orders[orderId] = order.copyWith(
      status: OrderStatus.awaitingSeller,
      delivery: OrderDelivery.fromAddress(address),
      deliveryFeeMillimes: deliveryFeeFor(shop, address.governorate),
      checkedOutAt: _db.clock(),
      confirmedSubtotalMillimes: summary.single.subtotalMillimes,
    );
    _db.notify();
    return Ok(_summaries().singleWhere((o) => o.order.id == orderId));
  }

  @override
  Future<Result<void>> confirmOrder({
    required String orderId,
    required String sellerId,
  }) async {
    await _db.delay();
    syncFakeOrders(_db);
    final order = _db.orders[orderId];
    if (order == null) return const Err(RuleFailure(RuleCode.notFound));
    if (order.sellerId != sellerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    if (order.status != OrderStatus.awaitingSeller) {
      return const Err(RuleFailure(RuleCode.wrongOrderStatus));
    }
    _db.orders[orderId] = order.copyWith(
      status: OrderStatus.confirmed,
      sellerConfirmedAt: _db.clock(),
    );
    _db.notify();
    return const Ok(null);
  }

  @override
  Future<Result<void>> cancelOrder({
    required String orderId,
    required String sellerId,
    required String reason,
  }) async {
    await _db.delay();
    syncFakeOrders(_db);
    final order = _db.orders[orderId];
    if (order == null) return const Err(RuleFailure(RuleCode.notFound));
    if (order.sellerId != sellerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    if (!order.isActive) {
      return const Err(RuleFailure(RuleCode.wrongOrderStatus));
    }
    final why = validCancelReason(reason);
    if (why == null) return const Err(RuleFailure(RuleCode.invalidReason));
    closeFakeOrder(
      _db,
      order.copyWith(status: OrderStatus.cancelled, cancelReason: why),
    );
    _db.notify();
    return const Ok(null);
  }

  /// Orders with at least one line, newest first. Mock mode runs here, on
  /// read, what the server's triggers and expiry job do.
  List<OrderSummary> _summaries() {
    syncFakeOrders(_db);
    final list = <OrderSummary>[];
    for (final order in _db.orders.values) {
      final lines = orderLines(
        orderPurchases(_db.purchases.values, order.id),
        (id) => _db.items[id],
      );
      if (lines.isEmpty) continue;
      final live = _db.lives[order.liveId];
      list.add(
        OrderSummary(
          order: order,
          lines: lines,
          buyerName: _db.users[order.buyerId]?.displayName ?? '',
          sellerName: _db.users[order.sellerId]?.displayName ?? '',
          liveTitle: live?.title ?? '',
          confirmBy: orderConfirmBy(order, live?.endedAt),
        ),
      );
    }
    return list..sort((a, b) => b.order.createdAt.compareTo(a.order.createdAt));
  }
}

/// What the server does around orders, on read: expire open orders whose
/// confirmation window passed (their products go to the next buyer in line
/// or back to stock), give every reserved purchase its buyer's order in that
/// live, take released purchases out of active orders, and reopen a sent
/// order whose products changed. Idempotent.
void syncFakeOrders(FakeBackend db) {
  final now = db.clock();
  for (final order in db.orders.values.toList()) {
    final by = orderConfirmBy(order, db.lives[order.liveId]?.endedAt);
    if (by != null && !now.isBefore(by)) {
      closeFakeOrder(db, order.copyWith(status: OrderStatus.expired));
    }
  }
  final reserved =
      db.purchases.values
          .where((p) => p.status == PurchaseStatus.reserved)
          .toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  for (final p in reserved) {
    // One active order per buyer and live; a closed one is never reused.
    final active = db.orders.values.where(
      (o) => o.liveId == p.liveId && o.buyerId == p.buyerId && o.isActive,
    );
    final String id;
    if (active.isNotEmpty) {
      id = active.first.id;
    } else if (p.orderId != null && db.orders.containsKey(p.orderId)) {
      continue; // already a line of a closed order
    } else {
      id = 'o-${10001 + db.orders.length}';
      db.orders[id] = Order(
        id: id,
        number: 10001 + db.orders.length,
        liveId: p.liveId,
        sellerId: p.sellerId,
        buyerId: p.buyerId,
        createdAt: now,
      );
    }
    if (p.orderId != id) db.purchases[p.id] = p.copyWith(orderId: id);
  }
  for (final p in db.purchases.values.toList()) {
    if (p.status == PurchaseStatus.reserved || p.orderId == null) continue;
    if (db.orders[p.orderId]?.isActive ?? false) {
      db.purchases[p.id] = p.copyWith(orderId: null);
    }
  }
  for (final MapEntry(:key, value: order) in db.orders.entries.toList()) {
    final subtotal = orderPurchases(
      db.purchases.values,
      order.id,
    ).fold(0, (s, p) => s + p.priceMillimes);
    db.orders[key] = reopenIfChanged(order, subtotal);
  }
}

/// Closes [closed] (expired or cancelled): its products are released, so
/// each goes to the next buyer in line or back to stock, and stay its lines.
void closeFakeOrder(FakeBackend db, Order closed) {
  db.orders[closed.id] = closed.copyWith(closedAt: db.clock());
  for (final p in orderPurchases(db.purchases.values, closed.id)) {
    releaseFakePurchase(db, p.id);
  }
}
