// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loyalty_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The signed-in buyer's points history, newest first.

@ProviderFor(myLoyaltyEntries)
final myLoyaltyEntriesProvider = MyLoyaltyEntriesProvider._();

/// The signed-in buyer's points history, newest first.

final class MyLoyaltyEntriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LoyaltyEntry>>,
          List<LoyaltyEntry>,
          Stream<List<LoyaltyEntry>>
        >
    with
        $FutureModifier<List<LoyaltyEntry>>,
        $StreamProvider<List<LoyaltyEntry>> {
  /// The signed-in buyer's points history, newest first.
  MyLoyaltyEntriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myLoyaltyEntriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myLoyaltyEntriesHash();

  @$internal
  @override
  $StreamProviderElement<List<LoyaltyEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<LoyaltyEntry>> create(Ref ref) {
    return myLoyaltyEntries(ref);
  }
}

String _$myLoyaltyEntriesHash() => r'6e0653511dce9e331910841edcd6ade9dae517b0';

/// The signed-in buyer's personal reward codes.

@ProviderFor(myRewardCodes)
final myRewardCodesProvider = MyRewardCodesProvider._();

/// The signed-in buyer's personal reward codes.

final class MyRewardCodesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Coupon>>,
          List<Coupon>,
          Stream<List<Coupon>>
        >
    with $FutureModifier<List<Coupon>>, $StreamProvider<List<Coupon>> {
  /// The signed-in buyer's personal reward codes.
  MyRewardCodesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myRewardCodesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myRewardCodesHash();

  @$internal
  @override
  $StreamProviderElement<List<Coupon>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Coupon>> create(Ref ref) {
    return myRewardCodes(ref);
  }
}

String _$myRewardCodesHash() => r'128ffde689e99581d660fed693775dbec7dde5b7';

/// The signed-in seller's program.

@ProviderFor(myLoyaltyProgram)
final myLoyaltyProgramProvider = MyLoyaltyProgramProvider._();

/// The signed-in seller's program.

final class MyLoyaltyProgramProvider
    extends
        $FunctionalProvider<
          AsyncValue<LoyaltyProgram?>,
          LoyaltyProgram?,
          Stream<LoyaltyProgram?>
        >
    with $FutureModifier<LoyaltyProgram?>, $StreamProvider<LoyaltyProgram?> {
  /// The signed-in seller's program.
  MyLoyaltyProgramProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myLoyaltyProgramProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myLoyaltyProgramHash();

  @$internal
  @override
  $StreamProviderElement<LoyaltyProgram?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<LoyaltyProgram?> create(Ref ref) {
    return myLoyaltyProgram(ref);
  }
}

String _$myLoyaltyProgramHash() => r'1a33fa3bb542875d398aea963f6d65d4f52572f2';

/// The signed-in seller's returning-buyer numbers.

@ProviderFor(myLoyaltyStats)
final myLoyaltyStatsProvider = MyLoyaltyStatsProvider._();

/// The signed-in seller's returning-buyer numbers.

final class MyLoyaltyStatsProvider
    extends
        $FunctionalProvider<
          AsyncValue<SellerLoyaltyStats>,
          SellerLoyaltyStats,
          Stream<SellerLoyaltyStats>
        >
    with
        $FutureModifier<SellerLoyaltyStats>,
        $StreamProvider<SellerLoyaltyStats> {
  /// The signed-in seller's returning-buyer numbers.
  MyLoyaltyStatsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myLoyaltyStatsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myLoyaltyStatsHash();

  @$internal
  @override
  $StreamProviderElement<SellerLoyaltyStats> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<SellerLoyaltyStats> create(Ref ref) {
    return myLoyaltyStats(ref);
  }
}

String _$myLoyaltyStatsHash() => r'2dbd393a0c8204972098a8b9825c937cd6f6af8b';
