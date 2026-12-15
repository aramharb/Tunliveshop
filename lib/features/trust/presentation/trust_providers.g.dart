// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trust_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The signed-in person's standing, or null when signed out.

@ProviderFor(myTrust)
final myTrustProvider = MyTrustProvider._();

/// The signed-in person's standing, or null when signed out.

final class MyTrustProvider
    extends
        $FunctionalProvider<AsyncValue<MyTrust?>, MyTrust?, Stream<MyTrust?>>
    with $FutureModifier<MyTrust?>, $StreamProvider<MyTrust?> {
  /// The signed-in person's standing, or null when signed out.
  MyTrustProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myTrustProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myTrustHash();

  @$internal
  @override
  $StreamProviderElement<MyTrust?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<MyTrust?> create(Ref ref) {
    return myTrust(ref);
  }
}

String _$myTrustHash() => r'f5d398321cbcd54d162becd1f35326dfdd846e35';
