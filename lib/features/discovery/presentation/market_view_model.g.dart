// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'market_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Where the buyer lives: the governorate of their default address.

@ProviderFor(buyerGovernorate)
final buyerGovernorateProvider = BuyerGovernorateProvider._();

/// Where the buyer lives: the governorate of their default address.

final class BuyerGovernorateProvider
    extends $FunctionalProvider<Governorate?, Governorate?, Governorate?>
    with $Provider<Governorate?> {
  /// Where the buyer lives: the governorate of their default address.
  BuyerGovernorateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'buyerGovernorateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$buyerGovernorateHash();

  @$internal
  @override
  $ProviderElement<Governorate?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Governorate? create(Ref ref) {
    return buyerGovernorate(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Governorate? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Governorate?>(value),
    );
  }
}

String _$buyerGovernorateHash() => r'3e46387973c2a8f7c4cad5f554952b7b5cb61287';

/// The product feed of the Accueil (scope 14).

@ProviderFor(MarketViewModel)
final marketViewModelProvider = MarketViewModelProvider._();

/// The product feed of the Accueil (scope 14).
final class MarketViewModelProvider
    extends $NotifierProvider<MarketViewModel, MarketState> {
  /// The product feed of the Accueil (scope 14).
  MarketViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'marketViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$marketViewModelHash();

  @$internal
  @override
  MarketViewModel create() => MarketViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MarketState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MarketState>(value),
    );
  }
}

String _$marketViewModelHash() => r'91d74912b51dd049949d6564f6d2f97a007e1335';

/// The product feed of the Accueil (scope 14).

abstract class _$MarketViewModel extends $Notifier<MarketState> {
  MarketState build();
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
    return element.handleCreate(ref, build);
  }
}
