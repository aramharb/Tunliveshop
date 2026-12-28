// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offer_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The signed-in person's offers in the live (all of them for its seller),
/// newest first.

@ProviderFor(liveOffers)
final liveOffersProvider = LiveOffersFamily._();

/// The signed-in person's offers in the live (all of them for its seller),
/// newest first.

final class LiveOffersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PriceOffer>>,
          List<PriceOffer>,
          Stream<List<PriceOffer>>
        >
    with $FutureModifier<List<PriceOffer>>, $StreamProvider<List<PriceOffer>> {
  /// The signed-in person's offers in the live (all of them for its seller),
  /// newest first.
  LiveOffersProvider._({
    required LiveOffersFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'liveOffersProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$liveOffersHash();

  @override
  String toString() {
    return r'liveOffersProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<PriceOffer>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<PriceOffer>> create(Ref ref) {
    final argument = this.argument as String;
    return liveOffers(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LiveOffersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$liveOffersHash() => r'8c6e7605640dfe9ebf7184beddae0d35703ffc62';

/// The signed-in person's offers in the live (all of them for its seller),
/// newest first.

final class LiveOffersFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<PriceOffer>>, String> {
  LiveOffersFamily._()
    : super(
        retry: null,
        name: r'liveOffersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The signed-in person's offers in the live (all of them for its seller),
  /// newest first.

  LiveOffersProvider call(String liveId) =>
      LiveOffersProvider._(argument: liveId, from: this);

  @override
  String toString() => r'liveOffersProvider';
}

/// Offers made outside a live between the signed-in person and [otherId],
/// for the cards in their thread (ADR 0021).

@ProviderFor(directOffers)
final directOffersProvider = DirectOffersFamily._();

/// Offers made outside a live between the signed-in person and [otherId],
/// for the cards in their thread (ADR 0021).

final class DirectOffersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PriceOffer>>,
          List<PriceOffer>,
          Stream<List<PriceOffer>>
        >
    with $FutureModifier<List<PriceOffer>>, $StreamProvider<List<PriceOffer>> {
  /// Offers made outside a live between the signed-in person and [otherId],
  /// for the cards in their thread (ADR 0021).
  DirectOffersProvider._({
    required DirectOffersFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'directOffersProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$directOffersHash();

  @override
  String toString() {
    return r'directOffersProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<PriceOffer>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<PriceOffer>> create(Ref ref) {
    final argument = this.argument as String;
    return directOffers(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is DirectOffersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$directOffersHash() => r'de764d69fdd40c996d19a55ad7fdd249e61c0c98';

/// Offers made outside a live between the signed-in person and [otherId],
/// for the cards in their thread (ADR 0021).

final class DirectOffersFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<PriceOffer>>, String> {
  DirectOffersFamily._()
    : super(
        retry: null,
        name: r'directOffersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Offers made outside a live between the signed-in person and [otherId],
  /// for the cards in their thread (ADR 0021).

  DirectOffersProvider call(String otherId) =>
      DirectOffersProvider._(argument: otherId, from: this);

  @override
  String toString() => r'directOffersProvider';
}
