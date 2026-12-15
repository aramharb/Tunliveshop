// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Search and filters typed in the inventory screen.

@ProviderFor(InventoryQueryState)
final inventoryQueryStateProvider = InventoryQueryStateProvider._();

/// Search and filters typed in the inventory screen.
final class InventoryQueryStateProvider
    extends $NotifierProvider<InventoryQueryState, InventoryQuery> {
  /// Search and filters typed in the inventory screen.
  InventoryQueryStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inventoryQueryStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inventoryQueryStateHash();

  @$internal
  @override
  InventoryQueryState create() => InventoryQueryState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InventoryQuery value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InventoryQuery>(value),
    );
  }
}

String _$inventoryQueryStateHash() =>
    r'9c53c52ec0834ccd609cbe1899043bbe8b6bd520';

/// Search and filters typed in the inventory screen.

abstract class _$InventoryQueryState extends $Notifier<InventoryQuery> {
  InventoryQuery build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<InventoryQuery, InventoryQuery>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<InventoryQuery, InventoryQuery>,
              InventoryQuery,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The signed-in seller's products after search and filters.

@ProviderFor(filteredInventory)
final filteredInventoryProvider = FilteredInventoryProvider._();

/// The signed-in seller's products after search and filters.

final class FilteredInventoryProvider
    extends
        $FunctionalProvider<
          List<SellerItem>,
          List<SellerItem>,
          List<SellerItem>
        >
    with $Provider<List<SellerItem>> {
  /// The signed-in seller's products after search and filters.
  FilteredInventoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'filteredInventoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$filteredInventoryHash();

  @$internal
  @override
  $ProviderElement<List<SellerItem>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<SellerItem> create(Ref ref) {
    return filteredInventory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<SellerItem> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<SellerItem>>(value),
    );
  }
}

String _$filteredInventoryHash() => r'1b194be9c498768022e7d0fe203b71c5ed7bd22f';

/// itemId -> units held by buyers right now, for the signed-in seller.

@ProviderFor(reservedCounts)
final reservedCountsProvider = ReservedCountsProvider._();

/// itemId -> units held by buyers right now, for the signed-in seller.

final class ReservedCountsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, int>>,
          Map<String, int>,
          Stream<Map<String, int>>
        >
    with $FutureModifier<Map<String, int>>, $StreamProvider<Map<String, int>> {
  /// itemId -> units held by buyers right now, for the signed-in seller.
  ReservedCountsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reservedCountsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reservedCountsHash();

  @$internal
  @override
  $StreamProviderElement<Map<String, int>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Map<String, int>> create(Ref ref) {
    return reservedCounts(ref);
  }
}

String _$reservedCountsHash() => r'7a7d129ddb28a13b215a9722e6b47cd259abc0c0';
