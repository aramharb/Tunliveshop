// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seller_application_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The signed-in user's latest seller application (P2-08).

@ProviderFor(mySellerApplication)
final mySellerApplicationProvider = MySellerApplicationProvider._();

/// The signed-in user's latest seller application (P2-08).

final class MySellerApplicationProvider
    extends
        $FunctionalProvider<
          AsyncValue<SellerApplication?>,
          SellerApplication?,
          Stream<SellerApplication?>
        >
    with
        $FutureModifier<SellerApplication?>,
        $StreamProvider<SellerApplication?> {
  /// The signed-in user's latest seller application (P2-08).
  MySellerApplicationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mySellerApplicationProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mySellerApplicationHash();

  @$internal
  @override
  $StreamProviderElement<SellerApplication?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<SellerApplication?> create(Ref ref) {
    return mySellerApplication(ref);
  }
}

String _$mySellerApplicationHash() =>
    r'fafefe63e560350afb95a022daac0edffa2134f9';
