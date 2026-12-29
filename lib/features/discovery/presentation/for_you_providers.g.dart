// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'for_you_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// "Lik inti" on the Accueil (P4-20): products picked from the buyer's
/// searches, views, bookmarks, purchases and followed sellers.

@ProviderFor(forYouProducts)
final forYouProductsProvider = ForYouProductsProvider._();

/// "Lik inti" on the Accueil (P4-20): products picked from the buyer's
/// searches, views, bookmarks, purchases and followed sellers.

final class ForYouProductsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<FeedProduct>>,
          List<FeedProduct>,
          FutureOr<List<FeedProduct>>
        >
    with
        $FutureModifier<List<FeedProduct>>,
        $FutureProvider<List<FeedProduct>> {
  /// "Lik inti" on the Accueil (P4-20): products picked from the buyer's
  /// searches, views, bookmarks, purchases and followed sellers.
  ForYouProductsProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'forYouProductsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$forYouProductsHash();

  @$internal
  @override
  $FutureProviderElement<List<FeedProduct>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<FeedProduct>> create(Ref ref) {
    return forYouProducts(ref);
  }
}

String _$forYouProductsHash() => r'6c4c00502c07fdb1d3102d0ac4f56d94eebf19c7';
