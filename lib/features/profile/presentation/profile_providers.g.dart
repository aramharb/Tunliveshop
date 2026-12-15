// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The signed-in user's addresses, the default first. Empty when signed out.

@ProviderFor(myAddresses)
final myAddressesProvider = MyAddressesProvider._();

/// The signed-in user's addresses, the default first. Empty when signed out.

final class MyAddressesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<DeliveryAddress>>,
          List<DeliveryAddress>,
          Stream<List<DeliveryAddress>>
        >
    with
        $FutureModifier<List<DeliveryAddress>>,
        $StreamProvider<List<DeliveryAddress>> {
  /// The signed-in user's addresses, the default first. Empty when signed out.
  MyAddressesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myAddressesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myAddressesHash();

  @$internal
  @override
  $StreamProviderElement<List<DeliveryAddress>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<DeliveryAddress>> create(Ref ref) {
    return myAddresses(ref);
  }
}

String _$myAddressesHash() => r'8712bbccbdd1f5a3332392c4d3fac18bc725a949';
