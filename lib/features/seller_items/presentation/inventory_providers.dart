import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/seller_items/domain/inventory.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

part 'inventory_providers.g.dart';

/// Search and filters typed in the inventory screen.
@riverpod
class InventoryQueryState extends _$InventoryQueryState {
  @override
  InventoryQuery build() => const InventoryQuery();

  // A setter would hide that this updates shared state.
  // ignore: use_setters_to_change_properties
  void update(InventoryQuery query) => state = query;
}

/// The signed-in seller's products after search and filters.
@riverpod
List<SellerItem> filteredInventory(Ref ref) {
  final sellerId = ref.watch(currentUserProvider.select((u) => u.value?.id));
  if (sellerId == null) return const [];
  final items = ref.watch(sellerItemsProvider(sellerId)).value ?? const [];
  return filterInventory(items, ref.watch(inventoryQueryStateProvider));
}

/// itemId -> units held by buyers right now, for the signed-in seller.
@riverpod
Stream<Map<String, int>> reservedCounts(Ref ref) {
  final sellerId = ref.watch(currentUserProvider.select((u) => u.value?.id));
  if (sellerId == null) return Stream.value(const {});
  return ref.watch(itemRepositoryProvider).watchReservedCounts(sellerId);
}
