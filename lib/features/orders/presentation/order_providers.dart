import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/features/orders/domain/order.dart';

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
