// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_feed_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The Live tab's swipe feed: lives on air, one per screen, narrowed by the
/// top bar's search, category and filter sheet. Every filter goes to the
/// server, one page at a time, like Discover (FE-22). Without a search the
/// buyer's picks come first (P3-03), then the server's order (most viewers).

@ProviderFor(LiveFeedViewModel)
final liveFeedViewModelProvider = LiveFeedViewModelProvider._();

/// The Live tab's swipe feed: lives on air, one per screen, narrowed by the
/// top bar's search, category and filter sheet. Every filter goes to the
/// server, one page at a time, like Discover (FE-22). Without a search the
/// buyer's picks come first (P3-03), then the server's order (most viewers).
final class LiveFeedViewModelProvider
    extends $NotifierProvider<LiveFeedViewModel, LiveFeedState> {
  /// The Live tab's swipe feed: lives on air, one per screen, narrowed by the
  /// top bar's search, category and filter sheet. Every filter goes to the
  /// server, one page at a time, like Discover (FE-22). Without a search the
  /// buyer's picks come first (P3-03), then the server's order (most viewers).
  LiveFeedViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveFeedViewModelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveFeedViewModelHash();

  @$internal
  @override
  LiveFeedViewModel create() => LiveFeedViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LiveFeedState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LiveFeedState>(value),
    );
  }
}

String _$liveFeedViewModelHash() => r'f3bf219a34ce7c1df36071e52096c41912f261bf';

/// The Live tab's swipe feed: lives on air, one per screen, narrowed by the
/// top bar's search, category and filter sheet. Every filter goes to the
/// server, one page at a time, like Discover (FE-22). Without a search the
/// buyer's picks come first (P3-03), then the server's order (most viewers).

abstract class _$LiveFeedViewModel extends $Notifier<LiveFeedState> {
  LiveFeedState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<LiveFeedState, LiveFeedState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LiveFeedState, LiveFeedState>,
              LiveFeedState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
