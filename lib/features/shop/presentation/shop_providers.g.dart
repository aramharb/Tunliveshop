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
