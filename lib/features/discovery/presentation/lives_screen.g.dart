// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lives_screen.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Lives for the Live tab: on now first (most viewers), then upcoming, and
/// when they were loaded. Loading again keeps the old list until the new one
/// is there, also when it fails.

@ProviderFor(homeLives)
final homeLivesProvider = HomeLivesProvider._();

/// Lives for the Live tab: on now first (most viewers), then upcoming, and
/// when they were loaded. Loading again keeps the old list until the new one
/// is there, also when it fails.

final class HomeLivesProvider
    extends
        $FunctionalProvider<
          AsyncValue<({List<LiveSession> lives, DateTime loadedAt})>,
          ({List<LiveSession> lives, DateTime loadedAt}),
          FutureOr<({List<LiveSession> lives, DateTime loadedAt})>
        >
    with
        $FutureModifier<({List<LiveSession> lives, DateTime loadedAt})>,
        $FutureProvider<({List<LiveSession> lives, DateTime loadedAt})> {
  /// Lives for the Live tab: on now first (most viewers), then upcoming, and
  /// when they were loaded. Loading again keeps the old list until the new one
  /// is there, also when it fails.
  HomeLivesProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'homeLivesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeLivesHash();

  @$internal
  @override
  $FutureProviderElement<({List<LiveSession> lives, DateTime loadedAt})>
  $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<({List<LiveSession> lives, DateTime loadedAt})> create(Ref ref) {
    return homeLives(ref);
  }
}

String _$homeLivesHash() => r'6a87373a6eacafcb38ef103d80de72e7830077db';

/// Lives picked for the signed-in buyer, best first (P3-03); empty when
/// signed out. The Live tab follows this order.

@ProviderFor(forYou)
final forYouProvider = ForYouProvider._();

/// Lives picked for the signed-in buyer, best first (P3-03); empty when
/// signed out. The Live tab follows this order.

final class ForYouProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Recommendation>>,
          List<Recommendation>,
          FutureOr<List<Recommendation>>
        >
    with
        $FutureModifier<List<Recommendation>>,
        $FutureProvider<List<Recommendation>> {
  /// Lives picked for the signed-in buyer, best first (P3-03); empty when
  /// signed out. The Live tab follows this order.
  ForYouProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'forYouProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$forYouHash();

  @$internal
  @override
  $FutureProviderElement<List<Recommendation>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Recommendation>> create(Ref ref) {
    return forYou(ref);
  }
}

String _$forYouHash() => r'a6d8ec64ee9c179f5e694f0d5ce7a93680a5b6c0';

/// Seller ids for one home list (P3-02).

@ProviderFor(homeSellers)
final homeSellersProvider = HomeSellersFamily._();

/// Seller ids for one home list (P3-02).

final class HomeSellersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  /// Seller ids for one home list (P3-02).
  HomeSellersProvider._({
    required HomeSellersFamily super.from,
    required HomeSellerKind super.argument,
  }) : super(
         retry: _noRetry,
         name: r'homeSellersProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$homeSellersHash();

  @override
  String toString() {
    return r'homeSellersProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<String>> create(Ref ref) {
    final argument = this.argument as HomeSellerKind;
    return homeSellers(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is HomeSellersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$homeSellersHash() => r'e0d7909eaf2224c0af101797666c6929f5d32d77';

/// Seller ids for one home list (P3-02).

final class HomeSellersFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<String>>, HomeSellerKind> {
  HomeSellersFamily._()
    : super(
        retry: _noRetry,
        name: r'homeSellersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Seller ids for one home list (P3-02).

  HomeSellersProvider call(HomeSellerKind kind) =>
      HomeSellersProvider._(argument: kind, from: this);

  @override
  String toString() => r'homeSellersProvider';
}
