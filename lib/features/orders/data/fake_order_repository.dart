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
          o.order.acceptsLines;
    }).firstOrNull,
  );

  @override
  Stream<List<OrderSummary>> watchSellerOrders(String sellerId) => _db.watch(
    () =>
        _summaries(forUser: sellerId)
            .where((o) => o.order.sellerId == sellerId)
            .toList(),
  );

  @override
  Stream<List<OrderSummary>> watchBuyerOrders(String buyerId) => _db.watch(
    () =>
        _summaries(forUser: buyerId)
            .where((o) => o.order.buyerId == buyerId)
            .toList(),
  );

  @override
  Stream<OrderSummary?> watchOrder({
    required String orderId,
    required String userId,
  }) => _db.watch(
    () => _summaries(forUser: userId).where((o) {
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
    putFakeOrder(
      _db,
      actorId: buyerId,
      order.copyWith(
        status: OrderStatus.awaitingSeller,
        delivery: OrderDelivery.fromAddress(address),
        deliveryFeeMillimes: checkoutFee(
          shop,
          address.governorate,
          summary.single.subtotalMillimes,
        ),
        checkedOutAt: _db.clock(),
        confirmedSubtotalMillimes: summary.single.subtotalMillimes,
      ),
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
    putFakeOrder(
      _db,
      actorId: sellerId,
      order.copyWith(
        status: OrderStatus.confirmed,
        sellerConfirmedAt: _db.clock(),
      ),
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
    if (!order.canCancel) {
      return const Err(RuleFailure(RuleCode.wrongOrderStatus));
    }
    final why = validCancelReason(reason);
    if (why == null) return const Err(RuleFailure(RuleCode.invalidReason));
    closeFakeOrder(
      _db,
      actorId: sellerId,
      order.copyWith(status: OrderStatus.cancelled, cancelReason: why),
    );
    _db.notify();
    return const Ok(null);
  }

  @override
  Future<Result<void>> advanceOrder({
    required String orderId,
    required String sellerId,
    required OrderStatus to,
    String? note,
    int? cashMillimes,
    CashCollector? collectedBy,
    bool restock = false,
  }) async {
    await _db.delay();
    syncFakeOrders(_db);
    final order = _db.orders[orderId];
    if (order == null) return const Err(RuleFailure(RuleCode.notFound));
    if (order.sellerId != sellerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    if (!orderNextSteps(order.status).contains(to)) {
      return const Err(RuleFailure(RuleCode.wrongOrderStatus));
    }
    final trimmed = note?.trim() ?? '';
    final why = trimmed.isEmpty ? null : validCancelReason(trimmed);
    if ((stepNeedsNote(to) && why == null) ||
        (trimmed.isNotEmpty && why == null)) {
      return const Err(RuleFailure(RuleCode.invalidReason));
    }
    final delivered = to == OrderStatus.delivered;
    if (delivered &&
        (cashMillimes == null || cashMillimes < 0 || collectedBy == null)) {
      return const Err(RuleFailure(RuleCode.invalidCash));
    }
    final now = _db.clock();
    var next = order.copyWith(
      status: to,
      statusNote: stepNeedsNote(to) ? why : null,
    );
    if (delivered) {
      final bySeller = collectedBy == CashCollector.seller;
      next = next.copyWith(
        cashStatus: CashStatus.collected,
        cashCollectedMillimes: cashMillimes,
        cashCollectedBy: collectedBy,
        settlementStatus: bySeller
            ? SettlementStatus.settled
            : SettlementStatus.awaiting,
        settledAt: bySeller ? now : null,
        deliveredAt: now,
      );
    }
    if (to == OrderStatus.returned) {
      next = next.copyWith(closedAt: now);
      if (restock) {
        for (final p in orderPurchases(_db.purchases.values, orderId)) {
          if (p.status != PurchaseStatus.reserved) continue;
          final item = _db.items[p.itemId];
          if (item != null) {
            _db.items[p.itemId] = item.copyWith(stock: item.stock + 1);
          }
        }
      }
    }
    putFakeOrder(_db, next, actorId: sellerId);
    _db.notify();
    return const Ok(null);
  }

  @override
  Future<Result<void>> confirmReceipt({
    required String orderId,
    required String buyerId,
  }) async {
    await _db.delay();
    syncFakeOrders(_db);
    final order = _db.orders[orderId];
    if (order == null || order.buyerId != buyerId) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    if (order.status != OrderStatus.delivered) {
      return const Err(RuleFailure(RuleCode.wrongOrderStatus));
    }
    putFakeOrder(_db, _completed(order, _db.clock()), actorId: buyerId);
    _db.notify();
    return const Ok(null);
  }

  @override
  Future<Result<void>> cancelOrderLine({
    required String orderId,
    required String purchaseId,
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
    if (!order.acceptsLines) {
      return const Err(RuleFailure(RuleCode.wrongOrderStatus));
    }
    final lines = orderPurchases(
      _db.purchases.values,
      orderId,
    ).where((p) => p.status == PurchaseStatus.reserved).toList();
    final purchase = lines.where((p) => p.id == purchaseId).firstOrNull;
    final item = _db.items[purchase?.itemId];
    if (purchase == null || item == null) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    final why = validCancelReason(reason);
    if (why == null) return const Err(RuleFailure(RuleCode.invalidReason));
    if (lines.length < 2) return const Err(RuleFailure(RuleCode.lastLine));
    releaseFakePurchase(_db, purchaseId);
    syncFakeOrders(_db);
    _db.orderEvents.add(
      OrderEvent(
        orderId: orderId,
        status: _db.orders[orderId]!.status,
        at: _db.clock(),
        note: '#${item.code}: $why',
        actorId: sellerId,
      ),
    );
    _db.notify();
    return const Ok(null);
  }

  @override
  Future<Result<void>> saveSellerNote({
    required String orderId,
    required String sellerId,
    required String note,
  }) async {
    await _db.delay();
    final order = _db.orders[orderId];
    if (order == null) return const Err(RuleFailure(RuleCode.notFound));
    if (order.sellerId != sellerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    final text = note.trim();
    if (text.runes.length > sellerNoteMaxLength) {
      return const Err(RuleFailure(RuleCode.invalidReason));
    }
    if (text.isEmpty) {
      _db.orderNotes.remove(orderId);
    } else {
      _db.orderNotes[orderId] = text;
    }
    _db.notify();
    return const Ok(null);
  }

  @override
  Future<void> markOrderSeen({
    required String orderId,
    required String userId,
  }) async {
    final order = _db.orders[orderId];
    if (order == null ||
        (order.buyerId != userId && order.sellerId != userId)) {
      return;
    }
    _db.orderReads[(orderId, userId)] = _db.clock();
    _db.notify();
  }

  @override
  Future<Result<void>> setShipment({
    required String orderId,
    required String sellerId,
    required String carrier,
    required String trackingNumber,
    required int packages,
  }) async {
    await _db.delay();
    final order = _db.orders[orderId];
    if (order == null) return const Err(RuleFailure(RuleCode.notFound));
    if (order.sellerId != sellerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    if (!canSetShipment(order.status)) {
      return const Err(RuleFailure(RuleCode.wrongOrderStatus));
    }
    final c = carrier.trim(), t = trackingNumber.trim();
    if (packages < 1 ||
        packages > maxPackages ||
        c.runes.length > 60 ||
        t.runes.length > 60) {
      return const Err(RuleFailure(RuleCode.invalidShipment));
    }
    _db.orders[orderId] = order.copyWith(
      carrier: c.isEmpty ? null : c,
      trackingNumber: t.isEmpty ? null : t,
      packageCount: packages,
    );
    _db.notify();
    return const Ok(null);
  }

  @override
  Future<Result<Settlement>> recordSettlement({
    required String sellerId,
    required List<String> orderIds,
    String? reference,
  }) async {
    await _db.delay();
    final ids = orderIds.toSet();
    final ref = reference?.trim() ?? '';
    if (ids.isEmpty) return const Err(RuleFailure(RuleCode.notFound));
    if (ref.runes.length > 80) {
      return const Err(RuleFailure(RuleCode.invalidReason));
    }
    final picked = [for (final id in ids) _db.orders[id]];
    if (picked.any((o) => o == null)) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    final orders = picked.cast<Order>();
    if (orders.any((o) => o.sellerId != sellerId)) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    if (orders.any((o) => o.settlementStatus != SettlementStatus.awaiting)) {
      return const Err(RuleFailure(RuleCode.wrongOrderStatus));
    }
    final now = _db.clock();
    final settlement = Settlement(
      id: 'st-${_db.settlements.length + 1}',
      sellerId: sellerId,
      amountMillimes: orders.fold(
        0,
        (s, o) => s + (o.cashCollectedMillimes ?? 0),
      ),
      orderCount: orders.length,
      createdAt: now,
      reference: ref.isEmpty ? null : ref,
    );
    _db.settlements[settlement.id] = settlement;
    for (final o in orders) {
      _db.orders[o.id] = o.copyWith(
        settlementStatus: SettlementStatus.settled,
        settledAt: now,
        settlementId: settlement.id,
      );
    }
    _db.notify();
    return Ok(settlement);
  }

  @override
  Stream<List<Settlement>> watchSettlements(String sellerId) => _db.watch(
    () =>
        _db.settlements.values.where((s) => s.sellerId == sellerId).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
  );

  @override
  Future<Result<void>> settleOrder({
    required String orderId,
    required String sellerId,
  }) async {
    await _db.delay();
    final order = _db.orders[orderId];
    if (order == null) return const Err(RuleFailure(RuleCode.notFound));
    if (order.sellerId != sellerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    if (order.settlementStatus != SettlementStatus.awaiting) {
      return const Err(RuleFailure(RuleCode.wrongOrderStatus));
    }
    _db.orders[orderId] = order.copyWith(
      settlementStatus: SettlementStatus.settled,
      settledAt: _db.clock(),
    );
    _db.notify();
    return const Ok(null);
  }

  /// Orders with at least one line, newest first. Mock mode runs here, on
  /// read, what the server's triggers and expiry job do. The seller's note
  /// is filled only when [forUser] is the order's seller.
  List<OrderSummary> _summaries({String? forUser}) {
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
          events: [
            for (final e in _db.orderEvents)
              if (e.orderId == order.id) e,
          ],
          sellerNote: forUser == order.sellerId
              ? _db.orderNotes[order.id]
              : null,
          hasUpdate:
              forUser != null &&
              hasUnseenUpdate(
                _db.orderEvents.where((e) => e.orderId == order.id),
                forUser,
                _db.orderReads[(order.id, forUser)],
              ),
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
    final delivered = order.deliveredAt;
    if (order.status == OrderStatus.delivered &&
        delivered != null &&
        !now.isBefore(delivered.add(receiptWindow))) {
      putFakeOrder(db, _completed(order, now));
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
      (o) => o.liveId == p.liveId && o.buyerId == p.buyerId && o.acceptsLines,
    );
    final String id;
    if (active.isNotEmpty) {
      id = active.first.id;
    } else if (p.orderId != null && db.orders.containsKey(p.orderId)) {
      continue; // already a line of a closed order
    } else {
      id = 'o-${10001 + db.orders.length}';
      putFakeOrder(
        db,
        Order(
          id: id,
          number: 10001 + db.orders.length,
          liveId: p.liveId,
          sellerId: p.sellerId,
          buyerId: p.buyerId,
          createdAt: now,
        ),
      );
    }
    if (p.orderId != id) db.purchases[p.id] = p.copyWith(orderId: id);
  }
  for (final p in db.purchases.values.toList()) {
    if (p.status == PurchaseStatus.reserved || p.orderId == null) continue;
    if (db.orders[p.orderId]?.acceptsLines ?? false) {
      db.purchases[p.id] = p.copyWith(orderId: null);
    }
  }
  for (final MapEntry(:key, value: order) in db.orders.entries.toList()) {
    final subtotal = orderPurchases(
      db.purchases.values,
      order.id,
    ).fold(0, (s, p) => s + p.priceMillimes);
    putFakeOrder(db, reopenIfChanged(db.orders[key]!, subtotal));
  }
}

/// Writes [order] as the server's triggers would: the cash follows the
/// status, and a new status lands in the history with [actorId].
void putFakeOrder(FakeBackend db, Order order, {String? actorId}) {
  final before = db.orders[order.id];
  final next = withCashRules(order);
  db.orders[order.id] = next;
  if (before?.status != next.status) {
    db.orderEvents.add(
      OrderEvent(
        orderId: next.id,
        status: next.status,
        at: db.clock(),
        note: switch (next.status) {
          OrderStatus.cancelled => next.cancelReason,
          OrderStatus.deliveryFailed || OrderStatus.refused => next.statusNote,
          _ => null,
        },
        actorId: actorId,
      ),
    );
  }
}

Order _completed(Order order, DateTime now) => order.copyWith(
  status: OrderStatus.completed,
  completedAt: now,
  closedAt: now,
);

/// Closes [closed] (expired or cancelled): its products are released, so
/// each goes to the next buyer in line or back to stock, and stay its lines.
void closeFakeOrder(FakeBackend db, Order closed, {String? actorId}) {
  putFakeOrder(db, closed.copyWith(closedAt: db.clock()), actorId: actorId);
  for (final p in orderPurchases(db.purchases.values, closed.id)) {
    releaseFakePurchase(db, p.id);
  }
}
