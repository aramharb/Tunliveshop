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

/// Every auction of the live, oldest first (post-live summary, P2-09).

@ProviderFor(liveAuctions)
final liveAuctionsProvider = LiveAuctionsFamily._();

/// Every auction of the live, oldest first (post-live summary, P2-09).

final class LiveAuctionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Auction>>,
          List<Auction>,
          Stream<List<Auction>>
        >
    with $FutureModifier<List<Auction>>, $StreamProvider<List<Auction>> {
  /// Every auction of the live, oldest first (post-live summary, P2-09).
  LiveAuctionsProvider._({
    required LiveAuctionsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'liveAuctionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$liveAuctionsHash();

  @override
  String toString() {
    return r'liveAuctionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Auction>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Auction>> create(Ref ref) {
    final argument = this.argument as String;
    return liveAuctions(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LiveAuctionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$liveAuctionsHash() => r'6e9527bf9a0affb7660c56dc511f146ed4641115';

/// Every auction of the live, oldest first (post-live summary, P2-09).

final class LiveAuctionsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Auction>>, String> {
  LiveAuctionsFamily._()
    : super(
        retry: null,
        name: r'liveAuctionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Every auction of the live, oldest first (post-live summary, P2-09).

  LiveAuctionsProvider call(String liveId) =>
      LiveAuctionsProvider._(argument: liveId, from: this);

  @override
  String toString() => r'liveAuctionsProvider';
}

/// The signed-in bidder's automatic bid on [auctionId] (P4-01).

@ProviderFor(myAutoBid)
final myAutoBidProvider = MyAutoBidFamily._();

/// The signed-in bidder's automatic bid on [auctionId] (P4-01).

final class MyAutoBidProvider
    extends
        $FunctionalProvider<AsyncValue<AutoBid?>, AutoBid?, Stream<AutoBid?>>
    with $FutureModifier<AutoBid?>, $StreamProvider<AutoBid?> {
  /// The signed-in bidder's automatic bid on [auctionId] (P4-01).
  MyAutoBidProvider._({
    required MyAutoBidFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'myAutoBidProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$myAutoBidHash();

  @override
  String toString() {
    return r'myAutoBidProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<AutoBid?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<AutoBid?> create(Ref ref) {
    final argument = this.argument as String;
    return myAutoBid(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MyAutoBidProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$myAutoBidHash() => r'689c185f96ba50180eaccb4911c96d9f037f3003';

/// The signed-in bidder's automatic bid on [auctionId] (P4-01).

final class MyAutoBidFamily extends $Family
    with $FunctionalFamilyOverride<Stream<AutoBid?>, String> {
  MyAutoBidFamily._()
    : super(
        retry: null,
        name: r'myAutoBidProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The signed-in bidder's automatic bid on [auctionId] (P4-01).

  MyAutoBidProvider call(String auctionId) =>
      MyAutoBidProvider._(argument: auctionId, from: this);

  @override
  String toString() => r'myAutoBidProvider';
}
