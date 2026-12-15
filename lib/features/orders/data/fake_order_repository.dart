import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/orders/data/order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';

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
      return o.order.buyerId == buyerId && o.order.liveId == liveId;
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

  /// Orders with at least one line, newest first. Mock mode creates them
  /// here, on read, as the server's trigger would have on the reservation.
  List<OrderSummary> _summaries() {
    syncFakeOrders(_db);
    final list = <OrderSummary>[];
    for (final order in _db.orders.values) {
      final lines = orderLines(
        orderPurchases(
          _db.purchases.values,
          liveId: order.liveId,
          buyerId: order.buyerId,
        ),
        (id) => _db.items[id],
      );
      if (lines.isEmpty) continue;
      list.add(
        OrderSummary(
          order: order,
          lines: lines,
          buyerName: _db.users[order.buyerId]?.displayName ?? '',
          liveTitle: _db.lives[order.liveId]?.title ?? '',
        ),
      );
    }
    return list..sort((a, b) => b.order.createdAt.compareTo(a.order.createdAt));
  }
}

/// Gives every (live, buyer) with a reserved purchase its order, numbered in
/// the order they appeared. Idempotent.
void syncFakeOrders(FakeBackend db) {
  final reserved =
      db.purchases.values
          .where((p) => p.status == PurchaseStatus.reserved)
          .toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  for (final p in reserved) {
    final id = fakeOrderId(p.liveId, p.buyerId);
    if (db.orders.containsKey(id)) continue;
    db.orders[id] = Order(
      id: id,
      number: 10001 + db.orders.length,
      liveId: p.liveId,
      sellerId: p.sellerId,
      buyerId: p.buyerId,
      createdAt: p.createdAt,
    );
  }
}

String fakeOrderId(String liveId, String buyerId) => 'o-$liveId-$buyerId';
