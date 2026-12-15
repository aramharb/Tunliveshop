import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/domain/order_request.dart';

part 'order_providers.g.dart';

/// The signed-in buyer's order in one live, with its running total.
@riverpod
Stream<OrderSummary?> myOrderInLive(Ref ref, String liveId) {
  final buyerId = ref.watch(currentUserProvider.select((u) => u.value?.id));
  if (buyerId == null) return Stream.value(null);
  return ref
      .watch(orderRepositoryProvider)
      .watchMyOrderInLive(buyerId: buyerId, liveId: liveId);
}

/// The signed-in seller's orders, newest first.
@riverpod
Stream<List<OrderSummary>> sellerOrders(Ref ref) {
  final sellerId = ref.watch(currentUserProvider.select((u) => u.value?.id));
  if (sellerId == null) return Stream.value(const []);
  return ref.watch(orderRepositoryProvider).watchSellerOrders(sellerId);
}

/// One order of the signed-in person (buyer or seller).
@riverpod
Stream<OrderSummary?> order(Ref ref, String orderId) {
  final userId = ref.watch(currentUserProvider.select((u) => u.value?.id));
  if (userId == null) return Stream.value(null);
  return ref
      .watch(orderRepositoryProvider)
      .watchOrder(orderId: orderId, userId: userId);
}

/// The signed-in buyer's orders, newest first.
@riverpod
Stream<List<OrderSummary>> buyerOrders(Ref ref) {
  final buyerId = ref.watch(currentUserProvider.select((u) => u.value?.id));
  if (buyerId == null) return Stream.value(const []);
  return ref.watch(orderRepositoryProvider).watchBuyerOrders(buyerId);
}

/// The signed-in seller's settlements, newest first (P2-03).
@riverpod
Stream<List<Settlement>> sellerSettlements(Ref ref) {
  final sellerId = ref.watch(currentUserProvider.select((u) => u.value?.id));
  if (sellerId == null) return Stream.value(const []);
  return ref.watch(orderRepositoryProvider).watchSettlements(sellerId);
}

/// How many of the signed-in buyer's orders changed since they last opened
/// them (P2-05): the badge on the Orders tab.
@riverpod
int unseenBuyerOrders(Ref ref) =>
    (ref.watch(buyerOrdersProvider).value ?? const [])
        .where((o) => o.hasUpdate)
        .length;

/// The same for the signed-in seller's orders.
@riverpod
int unseenSellerOrders(Ref ref) =>
    (ref.watch(sellerOrdersProvider).value ?? const [])
        .where((o) => o.hasUpdate)
        .length;

/// Messages about one request, for the signed-in buyer or seller (P2-06).
@riverpod
Stream<List<RequestMessage>> requestMessages(Ref ref, String requestId) {
  final userId = ref.watch(currentUserProvider.select((u) => u.value?.id));
  if (userId == null) return Stream.value(const []);
  return ref
      .watch(orderRepositoryProvider)
      .watchRequestMessages(requestId: requestId, userId: userId);
}
