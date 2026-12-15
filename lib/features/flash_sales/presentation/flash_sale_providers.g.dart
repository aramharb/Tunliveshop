// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flash_sale_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The live's latest flash sale, running or not.

@ProviderFor(latestFlashSale)
final latestFlashSaleProvider = LatestFlashSaleFamily._();

/// The live's latest flash sale, running or not.

final class LatestFlashSaleProvider
    extends
        $FunctionalProvider<
          AsyncValue<FlashSale?>,
          FlashSale?,
          Stream<FlashSale?>
        >
    with $FutureModifier<FlashSale?>, $StreamProvider<FlashSale?> {
  /// The live's latest flash sale, running or not.
  LatestFlashSaleProvider._({
    required LatestFlashSaleFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'latestFlashSaleProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$latestFlashSaleHash();

  @override
  String toString() {
    return r'latestFlashSaleProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<FlashSale?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<FlashSale?> create(Ref ref) {
    final argument = this.argument as String;
    return latestFlashSale(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LatestFlashSaleProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$latestFlashSaleHash() => r'e871752809d3fc79ce2240e01a9b2c7fe3c324b3';

/// The live's latest flash sale, running or not.

final class LatestFlashSaleFamily extends $Family
    with $FunctionalFamilyOverride<Stream<FlashSale?>, String> {
  LatestFlashSaleFamily._()
    : super(
        retry: null,
        name: r'latestFlashSaleProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The live's latest flash sale, running or not.

  LatestFlashSaleProvider call(String liveId) =>
      LatestFlashSaleProvider._(argument: liveId, from: this);

  @override
  String toString() => r'latestFlashSaleProvider';
}
