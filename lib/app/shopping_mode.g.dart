// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_mode.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A seller sees the Seller Hub bar; with this on they shop like a buyer
/// (scope 14). Buyers always have the buyer bar.

@ProviderFor(ShoppingMode)
final shoppingModeProvider = ShoppingModeProvider._();

/// A seller sees the Seller Hub bar; with this on they shop like a buyer
/// (scope 14). Buyers always have the buyer bar.
final class ShoppingModeProvider extends $NotifierProvider<ShoppingMode, bool> {
  /// A seller sees the Seller Hub bar; with this on they shop like a buyer
  /// (scope 14). Buyers always have the buyer bar.
  ShoppingModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shoppingModeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shoppingModeHash();

  @$internal
  @override
  ShoppingMode create() => ShoppingMode();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$shoppingModeHash() => r'e67f78f12586fd31b0e2684579efcb9ae2569648';

/// A seller sees the Seller Hub bar; with this on they shop like a buyer
/// (scope 14). Buyers always have the buyer bar.

abstract class _$ShoppingMode extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
