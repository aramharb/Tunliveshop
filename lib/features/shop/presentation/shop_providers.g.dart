// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shop_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The shop of [sellerId], or null when there is none yet.

@ProviderFor(shop)
final shopProvider = ShopFamily._();

/// The shop of [sellerId], or null when there is none yet.

final class ShopProvider
    extends $FunctionalProvider<AsyncValue<Shop?>, Shop?, Stream<Shop?>>
    with $FutureModifier<Shop?>, $StreamProvider<Shop?> {
  /// The shop of [sellerId], or null when there is none yet.
  ShopProvider._({
    required ShopFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'shopProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$shopHash();

  @override
  String toString() {
    return r'shopProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Shop?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Shop?> create(Ref ref) {
    final argument = this.argument as String;
    return shop(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ShopProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$shopHash() => r'd1003cb89100d481dbc6c98f847f0a67ba0749c3';

/// The shop of [sellerId], or null when there is none yet.

final class ShopFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Shop?>, String> {
  ShopFamily._()
    : super(
        retry: null,
        name: r'shopProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The shop of [sellerId], or null when there is none yet.

  ShopProvider call(String sellerId) =>
      ShopProvider._(argument: sellerId, from: this);

  @override
  String toString() => r'shopProvider';
}

/// The products of a shop page, loaded like the Accueil (scope 14).

@ProviderFor(ShopProducts)
final shopProductsProvider = ShopProductsFamily._();

/// The products of a shop page, loaded like the Accueil (scope 14).
final class ShopProductsProvider
    extends $NotifierProvider<ShopProducts, MarketState> {
  /// The products of a shop page, loaded like the Accueil (scope 14).
  ShopProductsProvider._({
    required ShopProductsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'shopProductsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$shopProductsHash();

  @override
  String toString() {
    return r'shopProductsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ShopProducts create() => ShopProducts();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MarketState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MarketState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ShopProductsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$shopProductsHash() => r'02fef1356ac54304d5c36cb72268c9fb8a932b90';

/// The products of a shop page, loaded like the Accueil (scope 14).

final class ShopProductsFamily extends $Family
    with
        $ClassFamilyOverride<
          ShopProducts,
          MarketState,
          MarketState,
          MarketState,
          String
        > {
  ShopProductsFamily._()
    : super(
        retry: null,
        name: r'shopProductsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The products of a shop page, loaded like the Accueil (scope 14).

  ShopProductsProvider call(String sellerId) =>
      ShopProductsProvider._(argument: sellerId, from: this);

  @override
  String toString() => r'shopProductsProvider';
}

/// The products of a shop page, loaded like the Accueil (scope 14).

abstract class _$ShopProducts extends $Notifier<MarketState> {
  late final _$args = ref.$arg as String;
  String get sellerId => _$args;

  MarketState build(String sellerId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<MarketState, MarketState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<MarketState, MarketState>,
              MarketState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
