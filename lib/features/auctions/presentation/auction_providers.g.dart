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

/// Products of the live with pre-bidding open (P4-02).

@ProviderFor(preBiddingItems)
final preBiddingItemsProvider = PreBiddingItemsFamily._();

/// Products of the live with pre-bidding open (P4-02).

final class PreBiddingItemsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          Stream<Set<String>>
        >
    with $FutureModifier<Set<String>>, $StreamProvider<Set<String>> {
  /// Products of the live with pre-bidding open (P4-02).
  PreBiddingItemsProvider._({
    required PreBiddingItemsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'preBiddingItemsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$preBiddingItemsHash();

  @override
  String toString() {
    return r'preBiddingItemsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Set<String>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Set<String>> create(Ref ref) {
    final argument = this.argument as String;
    return preBiddingItems(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PreBiddingItemsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$preBiddingItemsHash() => r'f2c5b06f917a45cb61c9f0af36dcb4129813e671';

/// Products of the live with pre-bidding open (P4-02).

final class PreBiddingItemsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Set<String>>, String> {
  PreBiddingItemsFamily._()
    : super(
        retry: null,
        name: r'preBiddingItemsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Products of the live with pre-bidding open (P4-02).

  PreBiddingItemsProvider call(String liveId) =>
      PreBiddingItemsProvider._(argument: liveId, from: this);

  @override
  String toString() => r'preBiddingItemsProvider';
}

/// The signed-in buyer's pre-bids in the live, by product id (P4-02).

@ProviderFor(myPreBids)
final myPreBidsProvider = MyPreBidsFamily._();

/// The signed-in buyer's pre-bids in the live, by product id (P4-02).

final class MyPreBidsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, PreBid>>,
          Map<String, PreBid>,
          Stream<Map<String, PreBid>>
        >
    with
        $FutureModifier<Map<String, PreBid>>,
        $StreamProvider<Map<String, PreBid>> {
  /// The signed-in buyer's pre-bids in the live, by product id (P4-02).
  MyPreBidsProvider._({
    required MyPreBidsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'myPreBidsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$myPreBidsHash();

  @override
  String toString() {
    return r'myPreBidsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Map<String, PreBid>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Map<String, PreBid>> create(Ref ref) {
    final argument = this.argument as String;
    return myPreBids(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MyPreBidsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$myPreBidsHash() => r'67150c5d9a098b67ed7bd7460fb81c5ec46b7dd1';

/// The signed-in buyer's pre-bids in the live, by product id (P4-02).

final class MyPreBidsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Map<String, PreBid>>, String> {
  MyPreBidsFamily._()
    : super(
        retry: null,
        name: r'myPreBidsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The signed-in buyer's pre-bids in the live, by product id (P4-02).

  MyPreBidsProvider call(String liveId) =>
      MyPreBidsProvider._(argument: liveId, from: this);

  @override
  String toString() => r'myPreBidsProvider';
}

/// For the seller: how many people pre-bid on each product (P4-02).

@ProviderFor(preBidCounts)
final preBidCountsProvider = PreBidCountsFamily._();

/// For the seller: how many people pre-bid on each product (P4-02).

final class PreBidCountsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, int>>,
          Map<String, int>,
          Stream<Map<String, int>>
        >
    with $FutureModifier<Map<String, int>>, $StreamProvider<Map<String, int>> {
  /// For the seller: how many people pre-bid on each product (P4-02).
  PreBidCountsProvider._({
    required PreBidCountsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'preBidCountsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$preBidCountsHash();

  @override
  String toString() {
    return r'preBidCountsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Map<String, int>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Map<String, int>> create(Ref ref) {
    final argument = this.argument as String;
    return preBidCounts(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PreBidCountsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$preBidCountsHash() => r'd579b7c55685a76cdecff89703c4de496b682420';

/// For the seller: how many people pre-bid on each product (P4-02).

final class PreBidCountsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Map<String, int>>, String> {
  PreBidCountsFamily._()
    : super(
        retry: null,
        name: r'preBidCountsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// For the seller: how many people pre-bid on each product (P4-02).

  PreBidCountsProvider call(String liveId) =>
      PreBidCountsProvider._(argument: liveId, from: this);

  @override
  String toString() => r'preBidCountsProvider';
}
