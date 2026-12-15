// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_screen.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Lives for the home feed: on now first (most viewers), then upcoming.

@ProviderFor(homeLives)
final homeLivesProvider = HomeLivesProvider._();

/// Lives for the home feed: on now first (most viewers), then upcoming.

final class HomeLivesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LiveSession>>,
          List<LiveSession>,
          FutureOr<List<LiveSession>>
        >
    with
        $FutureModifier<List<LiveSession>>,
        $FutureProvider<List<LiveSession>> {
  /// Lives for the home feed: on now first (most viewers), then upcoming.
  HomeLivesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeLivesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeLivesHash();

  @$internal
  @override
  $FutureProviderElement<List<LiveSession>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<LiveSession>> create(Ref ref) {
    return homeLives(ref);
  }
}

String _$homeLivesHash() => r'd8349be820855d6ff59d40fd133a3afa98f3d7cb';

/// Lives picked for the signed-in buyer, best first (P3-03); empty when
/// signed out. The home lists follow this order.

@ProviderFor(forYou)
final forYouProvider = ForYouProvider._();

/// Lives picked for the signed-in buyer, best first (P3-03); empty when
/// signed out. The home lists follow this order.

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
  /// signed out. The home lists follow this order.
  ForYouProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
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

String _$forYouHash() => r'bb5a430a57b3b74d7c052ab5de7e5302df530a1b';

/// Seller ids for one home list (P3-02); empty when the server is away.

@ProviderFor(homeSellers)
final homeSellersProvider = HomeSellersFamily._();

/// Seller ids for one home list (P3-02); empty when the server is away.

final class HomeSellersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  /// Seller ids for one home list (P3-02); empty when the server is away.
  HomeSellersProvider._({
    required HomeSellersFamily super.from,
    required HomeSellerKind super.argument,
  }) : super(
         retry: null,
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

String _$homeSellersHash() => r'6c55c84534d7fd25e975f83c34eb53ebc3383c30';

/// Seller ids for one home list (P3-02); empty when the server is away.

final class HomeSellersFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<String>>, HomeSellerKind> {
  HomeSellersFamily._()
    : super(
        retry: null,
        name: r'homeSellersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Seller ids for one home list (P3-02); empty when the server is away.

  HomeSellersProvider call(HomeSellerKind kind) =>
      HomeSellersProvider._(argument: kind, from: this);

  @override
  String toString() => r'homeSellersProvider';
}
