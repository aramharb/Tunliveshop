// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'discovery_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Search and filter across lives and products, two lists that load and
/// fail on their own. Typing is debounced 300 ms and every
/// filter goes to the server, one page at a time (FE-22). Kept alive so a
/// saved search opened from the saved page is there when Discover shows.

@ProviderFor(DiscoveryViewModel)
final discoveryViewModelProvider = DiscoveryViewModelProvider._();

/// Search and filter across lives and products, two lists that load and
/// fail on their own. Typing is debounced 300 ms and every
/// filter goes to the server, one page at a time (FE-22). Kept alive so a
/// saved search opened from the saved page is there when Discover shows.
final class DiscoveryViewModelProvider
    extends $NotifierProvider<DiscoveryViewModel, DiscoveryState> {
  /// Search and filter across lives and products, two lists that load and
  /// fail on their own. Typing is debounced 300 ms and every
  /// filter goes to the server, one page at a time (FE-22). Kept alive so a
  /// saved search opened from the saved page is there when Discover shows.
  DiscoveryViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'discoveryViewModelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$discoveryViewModelHash();

  @$internal
  @override
  DiscoveryViewModel create() => DiscoveryViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DiscoveryState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DiscoveryState>(value),
    );
  }
}

String _$discoveryViewModelHash() =>
    r'9e725b176866b6a87c5968ed69e517ff1813fced';

/// Search and filter across lives and products, two lists that load and
/// fail on their own. Typing is debounced 300 ms and every
/// filter goes to the server, one page at a time (FE-22). Kept alive so a
/// saved search opened from the saved page is there when Discover shows.

abstract class _$DiscoveryViewModel extends $Notifier<DiscoveryState> {
  DiscoveryState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DiscoveryState, DiscoveryState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DiscoveryState, DiscoveryState>,
              DiscoveryState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
