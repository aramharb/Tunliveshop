import 'package:souk_live/features/orders/domain/order.dart';

/// Orders (scope 3.8, 2.15). An order is created by the server the first
/// time a buyer gets a reserved product in a live; every later reservation
/// of that buyer in that live joins it, auction wins included.
abstract interface class OrderRepository {
  /// The buyer's order in one live, with its running total; null before the
  /// first reservation.
  Stream<OrderSummary?> watchMyOrderInLive({
    required String buyerId,
    required String liveId,
  });

  /// Every order of the seller, newest first.
  Stream<List<OrderSummary>> watchSellerOrders(String sellerId);

  /// Every order of the buyer, newest first.
  Stream<List<OrderSummary>> watchBuyerOrders(String buyerId);
}
