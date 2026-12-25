// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'face_mask_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(faceMaskStore)
final faceMaskStoreProvider = FaceMaskStoreProvider._();

final class FaceMaskStoreProvider
    extends $FunctionalProvider<FaceMaskStore, FaceMaskStore, FaceMaskStore>
    with $Provider<FaceMaskStore> {
  FaceMaskStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'faceMaskStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$faceMaskStoreHash();

  @$internal
  @override
  $ProviderElement<FaceMaskStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FaceMaskStore create(Ref ref) {
    return faceMaskStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FaceMaskStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FaceMaskStore>(value),
    );
  }
}

String _$faceMaskStoreHash() => r'e34a86e3e1f637eed6b965d5206854353e45aabd';

/// Whether this phone can mask the seller's face (scope 18.4). The button is
/// hidden when it cannot.

@ProviderFor(faceMaskSupported)
final faceMaskSupportedProvider = FaceMaskSupportedProvider._();

/// Whether this phone can mask the seller's face (scope 18.4). The button is
/// hidden when it cannot.

final class FaceMaskSupportedProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether this phone can mask the seller's face (scope 18.4). The button is
  /// hidden when it cannot.
  FaceMaskSupportedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'faceMaskSupportedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$faceMaskSupportedHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return faceMaskSupported(ref);
  }
}

String _$faceMaskSupportedHash() => r'4098697b2787f5454394adae65d9e8ad13a6eb9a';

/// The seller's face mask choice: off the first time, then the last one.
/// Every camera waits for it before it opens.

@ProviderFor(FaceMaskChoice)
final faceMaskChoiceProvider = FaceMaskChoiceProvider._();

/// The seller's face mask choice: off the first time, then the last one.
/// Every camera waits for it before it opens.
final class FaceMaskChoiceProvider
    extends $AsyncNotifierProvider<FaceMaskChoice, bool> {
  /// The seller's face mask choice: off the first time, then the last one.
  /// Every camera waits for it before it opens.
  FaceMaskChoiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'faceMaskChoiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$faceMaskChoiceHash();

  @$internal
  @override
  FaceMaskChoice create() => FaceMaskChoice();
}

String _$faceMaskChoiceHash() => r'3340fe7f1c5ec5dd84b175f1dd01c2de36e998d2';

/// The seller's face mask choice: off the first time, then the last one.
/// Every camera waits for it before it opens.

abstract class _$FaceMaskChoice extends $AsyncNotifier<bool> {
  FutureOr<bool> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool>, bool>,
              AsyncValue<bool>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
