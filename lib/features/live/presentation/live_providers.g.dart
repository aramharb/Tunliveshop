// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// False in widget tests, where no camera plugin exists.

@ProviderFor(useDeviceCamera)
final useDeviceCameraProvider = UseDeviceCameraProvider._();

/// False in widget tests, where no camera plugin exists.

final class UseDeviceCameraProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// False in widget tests, where no camera plugin exists.
  UseDeviceCameraProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'useDeviceCameraProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$useDeviceCameraHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return useDeviceCamera(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$useDeviceCameraHash() => r'dbe8ba8863cc72be8c54f5e7add573a6aa0920e3';

/// How often a fake buyer presses Buy in mock mode.

@ProviderFor(fakeBuyerInterval)
final fakeBuyerIntervalProvider = FakeBuyerIntervalProvider._();

/// How often a fake buyer presses Buy in mock mode.

final class FakeBuyerIntervalProvider
    extends $FunctionalProvider<Duration, Duration, Duration>
    with $Provider<Duration> {
  /// How often a fake buyer presses Buy in mock mode.
  FakeBuyerIntervalProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fakeBuyerIntervalProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fakeBuyerIntervalHash();

  @$internal
  @override
  $ProviderElement<Duration> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Duration create(Ref ref) {
    return fakeBuyerInterval(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Duration value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Duration>(value),
    );
  }
}

String _$fakeBuyerIntervalHash() => r'3ee0dc6d2ef0cfbc46b626e33d9ee02c9f3a749b';

/// The camera and starting quality the pre-live check chose for a live
/// (P4-06). Kept until the app closes so the live screen can read it.

@ProviderFor(LiveCapture)
final liveCaptureProvider = LiveCaptureFamily._();

/// The camera and starting quality the pre-live check chose for a live
/// (P4-06). Kept until the app closes so the live screen can read it.
final class LiveCaptureProvider
    extends $NotifierProvider<LiveCapture, CaptureChoice> {
  /// The camera and starting quality the pre-live check chose for a live
  /// (P4-06). Kept until the app closes so the live screen can read it.
  LiveCaptureProvider._({
    required LiveCaptureFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'liveCaptureProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$liveCaptureHash();

  @override
  String toString() {
    return r'liveCaptureProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  LiveCapture create() => LiveCapture();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CaptureChoice value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CaptureChoice>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LiveCaptureProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$liveCaptureHash() => r'5b5b4c7af522200482c743d9c9d65d75d302d9b0';

/// The camera and starting quality the pre-live check chose for a live
/// (P4-06). Kept until the app closes so the live screen can read it.

final class LiveCaptureFamily extends $Family
    with
        $ClassFamilyOverride<
          LiveCapture,
          CaptureChoice,
          CaptureChoice,
          CaptureChoice,
          String
        > {
  LiveCaptureFamily._()
    : super(
        retry: null,
        name: r'liveCaptureProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// The camera and starting quality the pre-live check chose for a live
  /// (P4-06). Kept until the app closes so the live screen can read it.

  LiveCaptureProvider call(String liveId) =>
      LiveCaptureProvider._(argument: liveId, from: this);

  @override
  String toString() => r'liveCaptureProvider';
}

/// The camera and starting quality the pre-live check chose for a live
/// (P4-06). Kept until the app closes so the live screen can read it.

abstract class _$LiveCapture extends $Notifier<CaptureChoice> {
  late final _$args = ref.$arg as String;
  String get liveId => _$args;

  CaptureChoice build(String liveId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CaptureChoice, CaptureChoice>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CaptureChoice, CaptureChoice>,
              CaptureChoice,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// One stream connection per live screen, closed when the screen goes.

@ProviderFor(liveStreamService)
final liveStreamServiceProvider = LiveStreamServiceFamily._();

/// One stream connection per live screen, closed when the screen goes.

final class LiveStreamServiceProvider
    extends
        $FunctionalProvider<
          LiveStreamService,
          LiveStreamService,
          LiveStreamService
        >
    with $Provider<LiveStreamService> {
  /// One stream connection per live screen, closed when the screen goes.
  LiveStreamServiceProvider._({
    required LiveStreamServiceFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'liveStreamServiceProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$liveStreamServiceHash();

  @override
  String toString() {
    return r'liveStreamServiceProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<LiveStreamService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LiveStreamService create(Ref ref) {
    final argument = this.argument as String;
    return liveStreamService(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LiveStreamService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LiveStreamService>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LiveStreamServiceProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$liveStreamServiceHash() => r'471e00c165f6bc5511a5c8f807b22f4d49523f56';

/// One stream connection per live screen, closed when the screen goes.

final class LiveStreamServiceFamily extends $Family
    with $FunctionalFamilyOverride<LiveStreamService, String> {
  LiveStreamServiceFamily._()
    : super(
        retry: null,
        name: r'liveStreamServiceProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One stream connection per live screen, closed when the screen goes.

  LiveStreamServiceProvider call(String liveId) =>
      LiveStreamServiceProvider._(argument: liveId, from: this);

  @override
  String toString() => r'liveStreamServiceProvider';
}

/// Joins the live and reports the connection state (FE-12).

@ProviderFor(liveConnection)
final liveConnectionProvider = LiveConnectionFamily._();

/// Joins the live and reports the connection state (FE-12).

final class LiveConnectionProvider
    extends
        $FunctionalProvider<
          AsyncValue<LiveConnectionState>,
          LiveConnectionState,
          Stream<LiveConnectionState>
        >
    with
        $FutureModifier<LiveConnectionState>,
        $StreamProvider<LiveConnectionState> {
  /// Joins the live and reports the connection state (FE-12).
  LiveConnectionProvider._({
    required LiveConnectionFamily super.from,
    required (String, {bool asSeller}) super.argument,
  }) : super(
         retry: null,
         name: r'liveConnectionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$liveConnectionHash();

  @override
  String toString() {
    return r'liveConnectionProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<LiveConnectionState> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<LiveConnectionState> create(Ref ref) {
    final argument = this.argument as (String, {bool asSeller});
    return liveConnection(ref, argument.$1, asSeller: argument.asSeller);
  }

  @override
  bool operator ==(Object other) {
    return other is LiveConnectionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$liveConnectionHash() => r'd0ddbb7412aea6d9e30bfa31d46b19b5cfeb1ed0';

/// Joins the live and reports the connection state (FE-12).

final class LiveConnectionFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<LiveConnectionState>,
          (String, {bool asSeller})
        > {
  LiveConnectionFamily._()
    : super(
        retry: null,
        name: r'liveConnectionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Joins the live and reports the connection state (FE-12).

  LiveConnectionProvider call(String liveId, {required bool asSeller}) =>
      LiveConnectionProvider._(
        argument: (liveId, asSeller: asSeller),
        from: this,
      );

  @override
  String toString() => r'liveConnectionProvider';
}

/// The live as this phone sees it over the data channel, resynced after
/// every dropped connection (scope 4.2). In mock mode the fake backend plays
/// the server and sends the events.

@ProviderFor(liveSync)
final liveSyncProvider = LiveSyncFamily._();

/// The live as this phone sees it over the data channel, resynced after
/// every dropped connection (scope 4.2). In mock mode the fake backend plays
/// the server and sends the events.

final class LiveSyncProvider
    extends
        $FunctionalProvider<AsyncValue<LiveState>, LiveState, Stream<LiveState>>
    with $FutureModifier<LiveState>, $StreamProvider<LiveState> {
  /// The live as this phone sees it over the data channel, resynced after
  /// every dropped connection (scope 4.2). In mock mode the fake backend plays
  /// the server and sends the events.
  LiveSyncProvider._({
    required LiveSyncFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'liveSyncProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$liveSyncHash();

  @override
  String toString() {
    return r'liveSyncProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<LiveState> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<LiveState> create(Ref ref) {
    final argument = this.argument as String;
    return liveSync(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LiveSyncProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$liveSyncHash() => r'dc4db4871703d0b55c6070ad18df382bf4a2b81c';

/// The live as this phone sees it over the data channel, resynced after
/// every dropped connection (scope 4.2). In mock mode the fake backend plays
/// the server and sends the events.

final class LiveSyncFamily extends $Family
    with $FunctionalFamilyOverride<Stream<LiveState>, String> {
  LiveSyncFamily._()
    : super(
        retry: null,
        name: r'liveSyncProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The live as this phone sees it over the data channel, resynced after
  /// every dropped connection (scope 4.2). In mock mode the fake backend plays
  /// the server and sends the events.

  LiveSyncProvider call(String liveId) =>
      LiveSyncProvider._(argument: liveId, from: this);

  @override
  String toString() => r'liveSyncProvider';
}

@ProviderFor(live)
final liveProvider = LiveFamily._();

final class LiveProvider
    extends
        $FunctionalProvider<
          AsyncValue<LiveSession?>,
          LiveSession?,
          Stream<LiveSession?>
        >
    with $FutureModifier<LiveSession?>, $StreamProvider<LiveSession?> {
  LiveProvider._({
    required LiveFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'liveProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$liveHash();

  @override
  String toString() {
    return r'liveProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<LiveSession?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<LiveSession?> create(Ref ref) {
    final argument = this.argument as String;
    return live(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LiveProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$liveHash() => r'f3c776616c765514f902f370bb50ab476d99f14c';

final class LiveFamily extends $Family
    with $FunctionalFamilyOverride<Stream<LiveSession?>, String> {
  LiveFamily._()
    : super(
        retry: null,
        name: r'liveProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LiveProvider call(String liveId) =>
      LiveProvider._(argument: liveId, from: this);

  @override
  String toString() => r'liveProvider';
}

@ProviderFor(sellerItems)
final sellerItemsProvider = SellerItemsFamily._();

final class SellerItemsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SellerItem>>,
          List<SellerItem>,
          Stream<List<SellerItem>>
        >
    with $FutureModifier<List<SellerItem>>, $StreamProvider<List<SellerItem>> {
  SellerItemsProvider._({
    required SellerItemsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'sellerItemsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$sellerItemsHash();

  @override
  String toString() {
    return r'sellerItemsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<SellerItem>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<SellerItem>> create(Ref ref) {
    final argument = this.argument as String;
    return sellerItems(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SellerItemsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$sellerItemsHash() => r'8750b82b1b7acc64763bbd095e7fbce57af1725c';

final class SellerItemsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<SellerItem>>, String> {
  SellerItemsFamily._()
    : super(
        retry: null,
        name: r'sellerItemsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SellerItemsProvider call(String sellerId) =>
      SellerItemsProvider._(argument: sellerId, from: this);

  @override
  String toString() => r'sellerItemsProvider';
}

@ProviderFor(sellerLives)
final sellerLivesProvider = SellerLivesFamily._();

final class SellerLivesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LiveSession>>,
          List<LiveSession>,
          Stream<List<LiveSession>>
        >
    with
        $FutureModifier<List<LiveSession>>,
        $StreamProvider<List<LiveSession>> {
  SellerLivesProvider._({
    required SellerLivesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'sellerLivesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$sellerLivesHash();

  @override
  String toString() {
    return r'sellerLivesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<LiveSession>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<LiveSession>> create(Ref ref) {
    final argument = this.argument as String;
    return sellerLives(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SellerLivesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$sellerLivesHash() => r'ced82e3293d2ffb0b9934ec4ba72e3821ab2aaae';

final class SellerLivesFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<LiveSession>>, String> {
  SellerLivesFamily._()
    : super(
        retry: null,
        name: r'sellerLivesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SellerLivesProvider call(String sellerId) =>
      SellerLivesProvider._(argument: sellerId, from: this);

  @override
  String toString() => r'sellerLivesProvider';
}

@ProviderFor(item)
final itemProvider = ItemFamily._();

final class ItemProvider
    extends
        $FunctionalProvider<
          AsyncValue<SellerItem?>,
          SellerItem?,
          FutureOr<SellerItem?>
        >
    with $FutureModifier<SellerItem?>, $FutureProvider<SellerItem?> {
  ItemProvider._({
    required ItemFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'itemProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$itemHash();

  @override
  String toString() {
    return r'itemProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<SellerItem?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SellerItem?> create(Ref ref) {
    final argument = this.argument as String;
    return item(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ItemProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$itemHash() => r'6ee3ff45802c35b3a8f4750bf48b1d344c259351';

final class ItemFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<SellerItem?>, String> {
  ItemFamily._()
    : super(
        retry: null,
        name: r'itemProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ItemProvider call(String itemId) =>
      ItemProvider._(argument: itemId, from: this);

  @override
  String toString() => r'itemProvider';
}

/// The item the seller is showing right now, if any.

@ProviderFor(pinnedItem)
final pinnedItemProvider = PinnedItemFamily._();

/// The item the seller is showing right now, if any.

final class PinnedItemProvider
    extends
        $FunctionalProvider<
          AsyncValue<SellerItem?>,
          SellerItem?,
          Stream<SellerItem?>
        >
    with $FutureModifier<SellerItem?>, $StreamProvider<SellerItem?> {
  /// The item the seller is showing right now, if any.
  PinnedItemProvider._({
    required PinnedItemFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'pinnedItemProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pinnedItemHash();

  @override
  String toString() {
    return r'pinnedItemProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<SellerItem?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<SellerItem?> create(Ref ref) {
    final argument = this.argument as String;
    return pinnedItem(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PinnedItemProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pinnedItemHash() => r'50988e0f01a322ba77652e20dec6f18a5da7885b';

/// The item the seller is showing right now, if any.

final class PinnedItemFamily extends $Family
    with $FunctionalFamilyOverride<Stream<SellerItem?>, String> {
  PinnedItemFamily._()
    : super(
        retry: null,
        name: r'pinnedItemProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The item the seller is showing right now, if any.

  PinnedItemProvider call(String liveId) =>
      PinnedItemProvider._(argument: liveId, from: this);

  @override
  String toString() => r'pinnedItemProvider';
}

@ProviderFor(livePurchases)
final livePurchasesProvider = LivePurchasesFamily._();

final class LivePurchasesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Purchase>>,
          List<Purchase>,
          Stream<List<Purchase>>
        >
    with $FutureModifier<List<Purchase>>, $StreamProvider<List<Purchase>> {
  LivePurchasesProvider._({
    required LivePurchasesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'livePurchasesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$livePurchasesHash();

  @override
  String toString() {
    return r'livePurchasesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Purchase>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Purchase>> create(Ref ref) {
    final argument = this.argument as String;
    return livePurchases(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LivePurchasesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$livePurchasesHash() => r'bbac0286273b66ee3f40d570a3b122538a9fd6ab';

final class LivePurchasesFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Purchase>>, String> {
  LivePurchasesFamily._()
    : super(
        retry: null,
        name: r'livePurchasesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LivePurchasesProvider call(String liveId) =>
      LivePurchasesProvider._(argument: liveId, from: this);

  @override
  String toString() => r'livePurchasesProvider';
}

@ProviderFor(openPurchasesForSeller)
final openPurchasesForSellerProvider = OpenPurchasesForSellerFamily._();

final class OpenPurchasesForSellerProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Purchase>>,
          List<Purchase>,
          Stream<List<Purchase>>
        >
    with $FutureModifier<List<Purchase>>, $StreamProvider<List<Purchase>> {
  OpenPurchasesForSellerProvider._({
    required OpenPurchasesForSellerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'openPurchasesForSellerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$openPurchasesForSellerHash();

  @override
  String toString() {
    return r'openPurchasesForSellerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Purchase>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Purchase>> create(Ref ref) {
    final argument = this.argument as String;
    return openPurchasesForSeller(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is OpenPurchasesForSellerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$openPurchasesForSellerHash() =>
    r'dacff1afd2be6d6536e573aebf284c51bf1410fb';

final class OpenPurchasesForSellerFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Purchase>>, String> {
  OpenPurchasesForSellerFamily._()
    : super(
        retry: null,
        name: r'openPurchasesForSellerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  OpenPurchasesForSellerProvider call(String sellerId) =>
      OpenPurchasesForSellerProvider._(argument: sellerId, from: this);

  @override
  String toString() => r'openPurchasesForSellerProvider';
}

@ProviderFor(myPurchasesInLive)
final myPurchasesInLiveProvider = MyPurchasesInLiveFamily._();

final class MyPurchasesInLiveProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Purchase>>,
          List<Purchase>,
          Stream<List<Purchase>>
        >
    with $FutureModifier<List<Purchase>>, $StreamProvider<List<Purchase>> {
  MyPurchasesInLiveProvider._({
    required MyPurchasesInLiveFamily super.from,
    required ({String buyerId, String liveId}) super.argument,
  }) : super(
         retry: null,
         name: r'myPurchasesInLiveProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$myPurchasesInLiveHash();

  @override
  String toString() {
    return r'myPurchasesInLiveProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<Purchase>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Purchase>> create(Ref ref) {
    final argument = this.argument as ({String buyerId, String liveId});
    return myPurchasesInLive(
      ref,
      buyerId: argument.buyerId,
      liveId: argument.liveId,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MyPurchasesInLiveProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$myPurchasesInLiveHash() => r'2636e1bc1fd8fed45ae4a6d8558223910b4b6894';

final class MyPurchasesInLiveFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<Purchase>>,
          ({String buyerId, String liveId})
        > {
  MyPurchasesInLiveFamily._()
    : super(
        retry: null,
        name: r'myPurchasesInLiveProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MyPurchasesInLiveProvider call({
    required String buyerId,
    required String liveId,
  }) => MyPurchasesInLiveProvider._(
    argument: (buyerId: buyerId, liveId: liveId),
    from: this,
  );

  @override
  String toString() => r'myPurchasesInLiveProvider';
}

/// Mock mode only: fake buyers press Buy while the seller's live screen is
/// open.

@ProviderFor(fakeBuyerSimulator)
final fakeBuyerSimulatorProvider = FakeBuyerSimulatorFamily._();

/// Mock mode only: fake buyers press Buy while the seller's live screen is
/// open.

final class FakeBuyerSimulatorProvider
    extends
        $FunctionalProvider<
          FakeBuyerSimulator?,
          FakeBuyerSimulator?,
          FakeBuyerSimulator?
        >
    with $Provider<FakeBuyerSimulator?> {
  /// Mock mode only: fake buyers press Buy while the seller's live screen is
  /// open.
  FakeBuyerSimulatorProvider._({
    required FakeBuyerSimulatorFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'fakeBuyerSimulatorProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$fakeBuyerSimulatorHash();

  @override
  String toString() {
    return r'fakeBuyerSimulatorProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<FakeBuyerSimulator?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FakeBuyerSimulator? create(Ref ref) {
    final argument = this.argument as String;
    return fakeBuyerSimulator(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FakeBuyerSimulator? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FakeBuyerSimulator?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FakeBuyerSimulatorProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$fakeBuyerSimulatorHash() =>
    r'b4833011ff96d4b237af5df0d71e21c039744ff2';

/// Mock mode only: fake buyers press Buy while the seller's live screen is
/// open.

final class FakeBuyerSimulatorFamily extends $Family
    with $FunctionalFamilyOverride<FakeBuyerSimulator?, String> {
  FakeBuyerSimulatorFamily._()
    : super(
        retry: null,
        name: r'fakeBuyerSimulatorProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Mock mode only: fake buyers press Buy while the seller's live screen is
  /// open.

  FakeBuyerSimulatorProvider call(String liveId) =>
      FakeBuyerSimulatorProvider._(argument: liveId, from: this);

  @override
  String toString() => r'fakeBuyerSimulatorProvider';
}

/// The seller's mic, camera, camera side and face mask for one live
/// (scope 2.6 and 18.4). Every
/// change goes to the stream; the app going to the background only mutes the
/// camera for a moment and keeps the seller's own choice.

@ProviderFor(Broadcast)
final broadcastProvider = BroadcastFamily._();

/// The seller's mic, camera, camera side and face mask for one live
/// (scope 2.6 and 18.4). Every
/// change goes to the stream; the app going to the background only mutes the
/// camera for a moment and keeps the seller's own choice.
final class BroadcastProvider
    extends $NotifierProvider<Broadcast, BroadcastControls> {
  /// The seller's mic, camera, camera side and face mask for one live
  /// (scope 2.6 and 18.4). Every
  /// change goes to the stream; the app going to the background only mutes the
  /// camera for a moment and keeps the seller's own choice.
  BroadcastProvider._({
    required BroadcastFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'broadcastProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$broadcastHash();

  @override
  String toString() {
    return r'broadcastProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  Broadcast create() => Broadcast();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BroadcastControls value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BroadcastControls>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BroadcastProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$broadcastHash() => r'6fbb6321d187707a55c7dfc85dd83ecf3b12e13a';

/// The seller's mic, camera, camera side and face mask for one live
/// (scope 2.6 and 18.4). Every
/// change goes to the stream; the app going to the background only mutes the
/// camera for a moment and keeps the seller's own choice.

final class BroadcastFamily extends $Family
    with
        $ClassFamilyOverride<
          Broadcast,
          BroadcastControls,
          BroadcastControls,
          BroadcastControls,
          String
        > {
  BroadcastFamily._()
    : super(
        retry: null,
        name: r'broadcastProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The seller's mic, camera, camera side and face mask for one live
  /// (scope 2.6 and 18.4). Every
  /// change goes to the stream; the app going to the background only mutes the
  /// camera for a moment and keeps the seller's own choice.

  BroadcastProvider call(String liveId) =>
      BroadcastProvider._(argument: liveId, from: this);

  @override
  String toString() => r'broadcastProvider';
}

/// The seller's mic, camera, camera side and face mask for one live
/// (scope 2.6 and 18.4). Every
/// change goes to the stream; the app going to the background only mutes the
/// camera for a moment and keeps the seller's own choice.

abstract class _$Broadcast extends $Notifier<BroadcastControls> {
  late final _$args = ref.$arg as String;
  String get liveId => _$args;

  BroadcastControls build(String liveId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<BroadcastControls, BroadcastControls>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<BroadcastControls, BroadcastControls>,
              BroadcastControls,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// How many buyers bookmarked the live; null unless the signed-in user is
/// its seller (P4-07).

@ProviderFor(interestedCount)
final interestedCountProvider = InterestedCountFamily._();

/// How many buyers bookmarked the live; null unless the signed-in user is
/// its seller (P4-07).

final class InterestedCountProvider
    extends $FunctionalProvider<AsyncValue<int?>, int?, Stream<int?>>
    with $FutureModifier<int?>, $StreamProvider<int?> {
  /// How many buyers bookmarked the live; null unless the signed-in user is
  /// its seller (P4-07).
  InterestedCountProvider._({
    required InterestedCountFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'interestedCountProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$interestedCountHash();

  @override
  String toString() {
    return r'interestedCountProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<int?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<int?> create(Ref ref) {
    final argument = this.argument as String;
    return interestedCount(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is InterestedCountProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$interestedCountHash() => r'13cf0466ee56e8e4fb412b58577ebe75f0415196';

/// How many buyers bookmarked the live; null unless the signed-in user is
/// its seller (P4-07).

final class InterestedCountFamily extends $Family
    with $FunctionalFamilyOverride<Stream<int?>, String> {
  InterestedCountFamily._()
    : super(
        retry: null,
        name: r'interestedCountProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// How many buyers bookmarked the live; null unless the signed-in user is
  /// its seller (P4-07).

  InterestedCountProvider call(String liveId) =>
      InterestedCountProvider._(argument: liveId, from: this);

  @override
  String toString() => r'interestedCountProvider';
}

/// The giveaway on show in a live, for its two slots in the live room.
/// Always none for now: giveaways wait on the owner's legal check (P3-08).

@ProviderFor(liveGiveaway)
final liveGiveawayProvider = LiveGiveawayFamily._();

/// The giveaway on show in a live, for its two slots in the live room.
/// Always none for now: giveaways wait on the owner's legal check (P3-08).

final class LiveGiveawayProvider
    extends
        $FunctionalProvider<
          AsyncValue<GiveawayTeaser?>,
          GiveawayTeaser?,
          Stream<GiveawayTeaser?>
        >
    with $FutureModifier<GiveawayTeaser?>, $StreamProvider<GiveawayTeaser?> {
  /// The giveaway on show in a live, for its two slots in the live room.
  /// Always none for now: giveaways wait on the owner's legal check (P3-08).
  LiveGiveawayProvider._({
    required LiveGiveawayFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'liveGiveawayProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$liveGiveawayHash();

  @override
  String toString() {
    return r'liveGiveawayProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<GiveawayTeaser?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<GiveawayTeaser?> create(Ref ref) {
    final argument = this.argument as String;
    return liveGiveaway(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LiveGiveawayProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$liveGiveawayHash() => r'15f57dfc8fdfef0170ba240c28dcbe0ea3e8b24d';

/// The giveaway on show in a live, for its two slots in the live room.
/// Always none for now: giveaways wait on the owner's legal check (P3-08).

final class LiveGiveawayFamily extends $Family
    with $FunctionalFamilyOverride<Stream<GiveawayTeaser?>, String> {
  LiveGiveawayFamily._()
    : super(
        retry: null,
        name: r'liveGiveawayProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The giveaway on show in a live, for its two slots in the live room.
  /// Always none for now: giveaways wait on the owner's legal check (P3-08).

  LiveGiveawayProvider call(String liveId) =>
      LiveGiveawayProvider._(argument: liveId, from: this);

  @override
  String toString() => r'liveGiveawayProvider';
}
