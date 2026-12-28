import 'package:souk_live/features/loyalty/data/fake_loyalty_repository.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/coupons/data/fake_coupon_repository.dart';
import 'package:souk_live/features/coupons/domain/coupon.dart';
import 'package:souk_live/features/orders/data/order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/domain/order_package.dart';
import 'package:souk_live/features/orders/domain/order_request.dart';
import 'package:souk_live/features/profile/domain/delivery_address.dart';
import 'package:souk_live/features/purchases/data/fake_direct_sales.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/shop/domain/shop.dart';
import 'package:souk_live/features/trust/data/fake_trust_repository.dart';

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
    String? couponCode,
  }) async {
    await _db.delay();
    final summary = _summaries().where((o) => o.order.id == orderId);
    final order = _db.orders[orderId];
    if (order == null || order.buyerId != buyerId) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    if (fakeFrozenRefusal(_db, [order.buyerId, order.sellerId])
        case final code?) {
      return Err(RuleFailure(code));
    }
    if (order.status != OrderStatus.open) {
      return const Err(RuleFailure(RuleCode.orderNotOpen));
    }
    if (summary.isEmpty) return const Err(RuleFailure(RuleCode.emptyOrder));
    final address = _db.addresses[addressId];
    if (address == null || address.userId != buyerId) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    Coupon? coupon;
    if (couponCode != null && couponCode.trim().isNotEmpty) {
      switch (checkFakeCoupon(
        _db,
        buyerId: buyerId,
        orderId: orderId,
        code: couponCode,
      )) {
        case Ok(:final value):
          coupon = value;
        case Err(:final failure):
          return Err(failure);
      }
    }
    putFakeOrder(
      _db,
      actorId: buyerId,
      _checkedOut(order, address, coupon, summary.single.subtotalMillimes),
    );
    _db.notify();
    return Ok(_summaries().singleWhere((o) => o.order.id == orderId));
  }

  /// [order] as sent at checkout: address, fee, package and coupon.
  Order _checkedOut(
    Order order,
    DeliveryAddress address,
    Coupon? coupon,
    int subtotalMillimes,
  ) {
    final shop =
        _db.shops[order.sellerId] ?? Shop(sellerId: order.sellerId, name: '');
    final delivery = OrderDelivery.fromAddress(address);
    // Joins the package of an order to the same address (P4-05).
    final lead = packageLeadFor(order, delivery, _db.orders.values);
    return order.copyWith(
      status: OrderStatus.awaitingSeller,
      delivery: delivery,
      packageLeadId: lead?.id,
      carrier: lead?.carrier ?? order.carrier,
      trackingNumber: lead?.trackingNumber ?? order.trackingNumber,
      packageCount: lead?.packageCount ?? order.packageCount,
      deliveryFeeMillimes: lead != null
          ? 0
          : checkoutFee(shop, address.governorate, subtotalMillimes),
      checkedOutAt: _db.clock(),
      confirmedSubtotalMillimes: subtotalMillimes,
      couponId: coupon?.id,
      couponCode: coupon?.code,
      couponKind: coupon?.kind,
      couponValue: coupon?.value,
    );
  }

  @override
  Future<Result<OrderSummary>> buyDirect({
    required String purchaseId,
    required String buyerId,
    required String itemId,
    required String addressId,
    required int expectedPriceMillimes,
    required int expectedTotalMillimes,
    String? couponCode,
  }) async {
    await _db.delay();
    // From here on nothing waits, so this is one transaction. Everything is
    // checked before anything is written, in the order of `buy_direct`.
    syncFakeOrders(_db);
    if (_db.purchases[purchaseId] case final existing?) {
      if (existing.buyerId != buyerId) {
        return const Err(RuleFailure(RuleCode.notOwner));
      }
      final sent = _summaries()
          .where((o) => o.order.id == existing.orderId)
          .firstOrNull;
      return sent == null
          ? const Err(RuleFailure(RuleCode.notFound))
          : Ok(sent);
    }
    final item = _db.items[itemId];
    if (item == null) return const Err(RuleFailure(RuleCode.notFound));
    if (fakeDirectSaleRefusal(_db, item, buyerId) case final code?) {
      return Err(RuleFailure(code));
    }
    final price = item.priceMillimes;
    if (price != expectedPriceMillimes) {
      return const Err(RuleFailure(RuleCode.priceChanged));
    }
    if (fakeReservationRefusal(_db, buyerId) case final code?) {
      return Err(RuleFailure(code));
    }
    final address = _db.addresses[addressId];
    if (address == null || address.userId != buyerId) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    Coupon? coupon;
    if (couponCode != null && couponCode.trim().isNotEmpty) {
      switch (checkFakeCouponFor(
        _db,
        buyerId: buyerId,
        sellerId: item.sellerId,
        subtotalMillimes: price,
        code: couponCode,
      )) {
        case Ok(:final value):
          coupon = value;
        case Err(:final failure):
          return Err(failure);
      }
    }
    final draft = newFakeOrder(
      _db,
      liveId: null,
      sellerId: item.sellerId,
      buyerId: buyerId,
    );
    final total = codTotal(
      price,
      _checkedOut(draft, address, coupon, price).deliveryFeeMillimes!,
      discountMillimes: couponDiscount(coupon?.kind, coupon?.value, price),
    );
    if (total > expectedTotalMillimes) {
      return const Err(RuleFailure(RuleCode.priceChanged));
    }

    final held = holdFakeDirect(
      _db,
      purchaseId: purchaseId,
      item: item,
      buyerId: buyerId,
      priceMillimes: price,
    );
    notifyFakeHeld(_db, held.purchase);
    putFakeOrder(
      _db,
      actorId: buyerId,
      _checkedOut(held.order, address, coupon, price),
    );
    _db.notify();
    return Ok(_summaries().singleWhere((o) => o.order.id == held.order.id));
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
    if (fakeFrozenRefusal(_db, [order.buyerId, order.sellerId])
        case final code?) {
      return Err(RuleFailure(code));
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
    if (fakeFrozenRefusal(_db, [order.buyerId, order.sellerId])
        case final code?) {
      return Err(RuleFailure(code));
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
    if (fakeFrozenRefusal(_db, [order.buyerId, order.sellerId])
        case final code?) {
      return Err(RuleFailure(code));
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
    _db.addOrderEvent(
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
    if (fakeFrozenRefusal(_db, [order.buyerId, order.sellerId])
        case final code?) {
      return Err(RuleFailure(code));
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
    // Through putFakeOrder, so a lead's shipment reaches its package.
    putFakeOrder(
      _db,
      order.copyWith(
        carrier: c.isEmpty ? null : c,
        trackingNumber: t.isEmpty ? null : t,
        packageCount: packages,
      ),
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

  /// A request or message on [orderId] from the other side since [userId]
  /// last opened the order.
  bool _requestNews(String orderId, String userId) {
    final seen = _db.orderReads[(orderId, userId)];
    bool fresh(DateTime at) => seen == null || at.isAfter(seen);
    final requests = _db.orderRequests.values.where(
      (r) => r.orderId == orderId,
    );
    return requests.any((r) => r.updatedBy != userId && fresh(r.updatedAt)) ||
        _db.requestMessages.any(
          (m) =>
              m.authorId != userId &&
              fresh(m.createdAt) &&
              requests.any((r) => r.id == m.requestId),
        );
  }

  @override
  Future<Result<OrderRequest>> openRequest({
    required String requestId,
    required String orderId,
    required String buyerId,
    required RequestKind kind,
    required RequestReason reason,
    required String details,
    String? purchaseId,
    List<String> photoUrls = const [],
    bool wantsReturn = false,
  }) async {
    await _db.delay();
    syncFakeOrders(_db);
    if (_db.orderRequests[requestId] case final existing?) {
      return existing.buyerId == buyerId
          ? Ok(existing)
          : const Err(RuleFailure(RuleCode.notFound));
    }
    final order = _db.orders[orderId];
    if (order == null || order.buyerId != buyerId) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    final text = details.trim();
    if (text.runes.length < 3 ||
        text.runes.length > 500 ||
        !reasonsFor(kind).contains(reason)) {
      return const Err(RuleFailure(RuleCode.invalidReason));
    }
    if (photoUrls.length > maxRequestPhotos) {
      return const Err(RuleFailure(RuleCode.invalidRequest));
    }
    if (_db.orderRequests.values.any((r) => r.orderId == orderId && r.isOpen)) {
      return const Err(RuleFailure(RuleCode.requestOpen));
    }
    final reserved = orderPurchases(
      _db.purchases.values,
      orderId,
    ).where((p) => p.status == PurchaseStatus.reserved).toList();
    switch (kind) {
      case RequestKind.cancelOrder:
        if (!canRequestCancel(order.status)) {
          return const Err(RuleFailure(RuleCode.wrongOrderStatus));
        }
      case RequestKind.cancelLine:
        if (!order.acceptsLines) {
          return const Err(RuleFailure(RuleCode.wrongOrderStatus));
        }
        if (!reserved.any((p) => p.id == purchaseId)) {
          return const Err(RuleFailure(RuleCode.notFound));
        }
        if (reserved.length < 2) {
          return const Err(RuleFailure(RuleCode.lastLine));
        }
      case RequestKind.report:
        if (order.status != OrderStatus.delivered &&
            order.status != OrderStatus.completed) {
          return const Err(RuleFailure(RuleCode.wrongOrderStatus));
        }
        final until = reportDeadline(
          order,
          _db.shops[order.sellerId]?.returnWindowDays ??
              defaultReturnWindowDays,
        );
        if (until == null || _db.clock().isAfter(until)) {
          return const Err(RuleFailure(RuleCode.returnWindowClosed));
        }
        if (purchaseId != null &&
            _db.purchases[purchaseId]?.orderId != orderId) {
          return const Err(RuleFailure(RuleCode.notFound));
        }
    }
    final now = _db.clock();
    final request = OrderRequest(
      id: requestId,
      orderId: orderId,
      buyerId: buyerId,
      sellerId: order.sellerId,
      kind: kind,
      reason: reason,
      details: text,
      createdAt: now,
      updatedAt: now,
      purchaseId: kind == RequestKind.cancelOrder ? null : purchaseId,
      photoUrls: photoUrls,
      wantsReturn: kind == RequestKind.report && wantsReturn,
      updatedBy: buyerId,
    );
    _db.orderRequests[requestId] = request;
    _notifyRequest(request);
    _db.notify();
    return Ok(request);
  }

  /// [requestId] for its buyer, or a failure.
  Result<OrderRequest> _buyerRequest(String requestId, String buyerId) {
    final r = _db.orderRequests[requestId];
    return r == null || r.buyerId != buyerId
        ? const Err(RuleFailure(RuleCode.notFound))
        : Ok(r);
  }

  void _putRequest(OrderRequest r, String by) {
    final before = _db.orderRequests[r.id];
    final next = r.copyWith(updatedAt: _db.clock(), updatedBy: by);
    _db.orderRequests[r.id] = next;
    if (before?.status != next.status) _notifyRequest(next);
    _db.notify();
  }

  /// Like `notify_order_request`: the buyer's moves go to the seller, the
  /// seller's answers to the buyer.
  void _notifyRequest(OrderRequest r) {
    final toSeller = r.updatedBy != r.sellerId;
    _db.notifyUser(
      toSeller ? r.sellerId : r.buyerId,
      NotificationKind.requestUpdate,
      {
        'to_seller': toSeller,
        'order_id': r.orderId,
        'request_id': r.id,
        'kind': r.kind.name,
        'status': r.status.name,
      },
    );
  }

  @override
  Future<Result<void>> withdrawRequest({
    required String requestId,
    required String buyerId,
  }) async {
    await _db.delay();
    switch (_buyerRequest(requestId, buyerId)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final r):
        if (r.status != RequestStatus.pending) {
          return const Err(RuleFailure(RuleCode.wrongOrderStatus));
        }
        _putRequest(r.copyWith(status: RequestStatus.withdrawn), buyerId);
        return const Ok(null);
    }
  }

  @override
  Future<Result<void>> escalateRequest({
    required String requestId,
    required String buyerId,
  }) async {
    await _db.delay();
    switch (_buyerRequest(requestId, buyerId)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final r):
        if (r.status != RequestStatus.refused) {
          return const Err(RuleFailure(RuleCode.wrongOrderStatus));
        }
        if (_db.orderRequests.values.any(
          (o) => o.orderId == r.orderId && o.id != r.id && o.isOpen,
        )) {
          return const Err(RuleFailure(RuleCode.requestOpen));
        }
        _putRequest(r.copyWith(status: RequestStatus.disputed), buyerId);
        return const Ok(null);
    }
  }

  @override
  Future<Result<void>> answerRequest({
    required String requestId,
    required String sellerId,
    required bool accept,
    String? note,
  }) async {
    await _db.delay();
    final r = _db.orderRequests[requestId];
    if (r == null) return const Err(RuleFailure(RuleCode.notFound));
    if (r.sellerId != sellerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    if (r.status != RequestStatus.pending) {
      return const Err(RuleFailure(RuleCode.wrongOrderStatus));
    }
    final text = note?.trim() ?? '';
    if (text.runes.length > 300 || (!accept && text.runes.length < 3)) {
      return const Err(RuleFailure(RuleCode.invalidReason));
    }
    final sellerNote = text.isEmpty ? null : text;
    if (!accept) {
      _putRequest(
        r.copyWith(status: RequestStatus.refused, sellerNote: sellerNote),
        sellerId,
      );
      return const Ok(null);
    }
    final why = _clip('Talab el client: ${r.details}', 300);
    final done = switch (r.kind) {
      RequestKind.cancelOrder => await cancelOrder(
        orderId: r.orderId,
        sellerId: sellerId,
        reason: why,
      ),
      RequestKind.cancelLine => await cancelOrderLine(
        orderId: r.orderId,
        purchaseId: r.purchaseId!,
        sellerId: sellerId,
        reason: why,
      ),
      RequestKind.report => const Ok<void>(null),
    };
    if (done is Err) return done;
    if (r.kind == RequestKind.report && r.wantsReturn) {
      final order = _db.orders[r.orderId]!;
      if (order.status == OrderStatus.delivered ||
          order.status == OrderStatus.completed) {
        putFakeOrder(
          _db,
          order.copyWith(
            status: OrderStatus.returning,
            statusNote: _clip(r.details, 300),
          ),
          actorId: sellerId,
        );
      }
    }
    _putRequest(
      r.copyWith(
        status: r.kind == RequestKind.report
            ? RequestStatus.accepted
            : RequestStatus.resolved,
        sellerNote: sellerNote,
      ),
      sellerId,
    );
    return const Ok(null);
  }

  @override
  Future<Result<void>> resolveRequest({
    required String requestId,
    required String sellerId,
    required int refundMillimes,
    String? note,
  }) async {
    await _db.delay();
    final r = _db.orderRequests[requestId];
    if (r == null) return const Err(RuleFailure(RuleCode.notFound));
    if (r.sellerId != sellerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    if (r.status != RequestStatus.accepted) {
      return const Err(RuleFailure(RuleCode.wrongOrderStatus));
    }
    final total =
        _summaries()
            .where((o) => o.order.id == r.orderId)
            .firstOrNull
            ?.totalMillimes ??
        0;
    if (refundMillimes < 0 || refundMillimes > total) {
      return const Err(RuleFailure(RuleCode.invalidRequest));
    }
    final text = note?.trim() ?? '';
    if (text.runes.length > 300) {
      return const Err(RuleFailure(RuleCode.invalidReason));
    }
    _putRequest(
      r.copyWith(
        status: RequestStatus.resolved,
        refundMillimes: refundMillimes,
        sellerNote: text.isEmpty ? r.sellerNote : text,
      ),
      sellerId,
    );
    return const Ok(null);
  }

  @override
  Stream<List<RequestMessage>> watchRequestMessages({
    required String requestId,
    required String userId,
  }) => _db.watch(() {
    final r = _db.orderRequests[requestId];
    if (r == null || (r.buyerId != userId && r.sellerId != userId)) {
      return const <RequestMessage>[];
    }
    return [
      for (final m in _db.requestMessages)
        if (m.requestId == requestId) m,
    ];
  });

  @override
  Future<Result<void>> sendRequestMessage({
    required String requestId,
    required String userId,
    required String body,
  }) async {
    await _db.delay();
    final r = _db.orderRequests[requestId];
    if (r == null || (r.buyerId != userId && r.sellerId != userId)) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    if (r.status == RequestStatus.withdrawn) {
      return const Err(RuleFailure(RuleCode.wrongOrderStatus));
    }
    final text = body.trim();
    if (text.isEmpty || text.runes.length > 500) {
      return const Err(RuleFailure(RuleCode.invalidComment));
    }
    _db.requestMessages.add(
      RequestMessage(
        id: 'rm-${_db.requestMessages.length + 1}',
        requestId: requestId,
        authorId: userId,
        body: text,
        createdAt: _db.clock(),
      ),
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
      final requests =
          _db.orderRequests.values.where((r) => r.orderId == order.id).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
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
              (hasUnseenUpdate(
                    _db.orderEvents.where((e) => e.orderId == order.id),
                    forUser,
                    _db.orderReads[(order.id, forUser)],
                  ) ||
                  _requestNews(order.id, forUser)),
          requests: requests,
          reportUntil: reportDeadline(
            order,
            _db.shops[order.sellerId]?.returnWindowDays ??
                defaultReturnWindowDays,
          ),
          packageLeadNumber: _db.orders[order.packageLeadId]?.number,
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
    // The orders of a frozen account wait for the owner's check.
    final frozen =
        fakeFrozenRefusal(db, [order.buyerId, order.sellerId]) != null;
    if (by != null && !now.isBefore(by) && !frozen) {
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
    // Outside a live each purchase is made with its own order.
    if (p.liveId == null) continue;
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
      final order = newFakeOrder(
        db,
        liveId: p.liveId,
        sellerId: p.sellerId,
        buyerId: p.buyerId,
      );
      id = order.id;
      putFakeOrder(db, order);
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

/// A new open order with the next number, not stored yet.
Order newFakeOrder(
  FakeBackend db, {
  required String? liveId,
  required String sellerId,
  required String buyerId,
}) => Order(
  id: 'o-${10001 + db.orders.length}',
  number: 10001 + db.orders.length,
  liveId: liveId,
  sellerId: sellerId,
  buyerId: buyerId,
  createdAt: db.clock(),
);

/// Writes [order] as the server's triggers would: the cash follows the
/// status, and a new status lands in the history with [actorId].
void putFakeOrder(FakeBackend db, Order order, {String? actorId}) {
  final before = db.orders[order.id];
  var next = withCashRules(order);
  if (leavesPackage(next.status) && before?.status != next.status) {
    next = next.copyWith(packageLeadId: null);
  }
  db.orders[order.id] = next;
  if (before != null) _fakePackageAfter(db, before, next);
  if (before?.status != next.status) {
    fakeLoyaltyOnOrder(db, before, next);
    db.addOrderEvent(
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

/// `orders_package_after()` in SQL (P4-05): a lead leaving before its
/// package hands it to the oldest joined order, which pays the delivery fee;
/// a lead's shipment goes to the whole package.
void _fakePackageAfter(FakeBackend db, Order before, Order next) {
  if (before.packageLeadId == null &&
      isPackageOpen(before.status) &&
      leavesPackage(next.status)) {
    final heir = nextPackageLead(before, db.orders.values);
    if (heir != null) {
      final shop =
          db.shops[heir.sellerId] ?? Shop(sellerId: heir.sellerId, name: '');
      final subtotal =
          heir.confirmedSubtotalMillimes ??
          orderPurchases(
            db.purchases.values,
            heir.id,
          ).fold<int>(0, (s, p) => s + p.priceMillimes);
      db.orders[heir.id] = heir.copyWith(
        packageLeadId: null,
        deliveryFeeMillimes: checkoutFee(
          shop,
          heir.delivery!.governorate,
          subtotal,
        ),
      );
      for (final o in db.orders.values.toList()) {
        if (o.packageLeadId == before.id) {
          db.orders[o.id] = o.copyWith(packageLeadId: heir.id);
        }
      }
    }
  }
  if (next.packageLeadId == null &&
      (next.carrier, next.trackingNumber, next.packageCount) !=
          (before.carrier, before.trackingNumber, before.packageCount)) {
    for (final o in db.orders.values.toList()) {
      if (o.packageLeadId == next.id) {
        db.orders[o.id] = o.copyWith(
          carrier: next.carrier,
          trackingNumber: next.trackingNumber,
          packageCount: next.packageCount,
        );
      }
    }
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

String _clip(String text, int max) => text.runes.length <= max
    ? text
    : String.fromCharCodes(text.runes.take(max));
