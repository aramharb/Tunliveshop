import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';

/// b1 buys s2-2 in live [liveId] (l1 by default) and the order goes all
/// the way to delivered. Returns the order id.
Future<String> deliveredOrder(
  FakeBackend db, {
  String liveId = 'l1',
  String purchaseId = 'p1',
}) async {
  final repo = FakeOrderRepository(db);
  await FakePurchaseRepository(db).buyNow(
    purchaseId: purchaseId,
    liveId: liveId,
    itemId: 's2-2',
    buyerId: 'b1',
  );
  final id = (await repo.watchBuyerOrders('b1').first)
      .singleWhere((o) => o.order.liveId == liveId)
      .order
      .id;
  await repo.checkout(orderId: id, buyerId: 'b1', addressId: 'a-b1-1');
  await repo.confirmOrder(orderId: id, sellerId: 's2');
  for (final to in [
    OrderStatus.preparing,
    OrderStatus.ready,
    OrderStatus.shipped,
    OrderStatus.outForDelivery,
  ]) {
    await repo.advanceOrder(orderId: id, sellerId: 's2', to: to);
  }
  final summary = await repo.watchOrder(orderId: id, userId: 's2').first;
  await repo.advanceOrder(
    orderId: id,
    sellerId: 's2',
    to: OrderStatus.delivered,
    cashMillimes: summary!.totalMillimes,
    collectedBy: CashCollector.courier,
  );
  return id;
}
