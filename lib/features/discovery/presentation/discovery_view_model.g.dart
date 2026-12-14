// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'discovery_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Search and filter across lives. Typing is debounced 300 ms and every
/// filter goes to the server, one page at a time (FE-22).

@ProviderFor(DiscoveryViewModel)
final discoveryViewModelProvider = DiscoveryViewModelProvider._();

/// Search and filter across lives. Typing is debounced 300 ms and every
/// filter goes to the server, one page at a time (FE-22).
final class DiscoveryViewModelProvider
    extends $NotifierProvider<DiscoveryViewModel, DiscoveryState> {
  /// Search and filter across lives. Typing is debounced 300 ms and every
  /// filter goes to the server, one page at a time (FE-22).
  DiscoveryViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'discoveryViewModelProvider',
        isAutoDispose: true,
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
    r'2c45cbc24c9626c25359b2ff7dd70699974b75e2';

/// Search and filter across lives. Typing is debounced 300 ms and every
/// filter goes to the server, one page at a time (FE-22).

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
