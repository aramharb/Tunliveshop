// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'coupon_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The signed-in seller's discount codes, newest first.

@ProviderFor(myCoupons)
final myCouponsProvider = MyCouponsProvider._();

/// The signed-in seller's discount codes, newest first.

final class MyCouponsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Coupon>>,
          List<Coupon>,
          Stream<List<Coupon>>
        >
    with $FutureModifier<List<Coupon>>, $StreamProvider<List<Coupon>> {
  /// The signed-in seller's discount codes, newest first.
  MyCouponsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myCouponsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myCouponsHash();

  @$internal
  @override
  $StreamProviderElement<List<Coupon>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Coupon>> create(Ref ref) {
    return myCoupons(ref);
  }
}

String _$myCouponsHash() => r'07388e20e2977d64f1fefdee7f54d36ad7684e69';
