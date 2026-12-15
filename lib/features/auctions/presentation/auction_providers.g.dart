// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auction_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The live's running auction, or the last one that ended.

@ProviderFor(latestAuction)
final latestAuctionProvider = LatestAuctionFamily._();

/// The live's running auction, or the last one that ended.

final class LatestAuctionProvider
    extends
        $FunctionalProvider<AsyncValue<Auction?>, Auction?, Stream<Auction?>>
    with $FutureModifier<Auction?>, $StreamProvider<Auction?> {
  /// The live's running auction, or the last one that ended.
  LatestAuctionProvider._({
    required LatestAuctionFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'latestAuctionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$latestAuctionHash();

  @override
  String toString() {
    return r'latestAuctionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Auction?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Auction?> create(Ref ref) {
    final argument = this.argument as String;
    return latestAuction(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LatestAuctionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$latestAuctionHash() => r'916ccb00784edbe1c455a7aff58a988f76c971dd';

/// The live's running auction, or the last one that ended.

final class LatestAuctionFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Auction?>, String> {
  LatestAuctionFamily._()
    : super(
        retry: null,
        name: r'latestAuctionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The live's running auction, or the last one that ended.

  LatestAuctionProvider call(String liveId) =>
      LatestAuctionProvider._(argument: liveId, from: this);

  @override
  String toString() => r'latestAuctionProvider';
}
