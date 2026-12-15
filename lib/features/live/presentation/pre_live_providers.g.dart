// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pre_live_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The camera, microphone and network checks before a live (P4-06).

@ProviderFor(deviceCheckService)
final deviceCheckServiceProvider = DeviceCheckServiceProvider._();

/// The camera, microphone and network checks before a live (P4-06).

final class DeviceCheckServiceProvider
    extends
        $FunctionalProvider<
          DeviceCheckService,
          DeviceCheckService,
          DeviceCheckService
        >
    with $Provider<DeviceCheckService> {
  /// The camera, microphone and network checks before a live (P4-06).
  DeviceCheckServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceCheckServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceCheckServiceHash();

  @$internal
  @override
  $ProviderElement<DeviceCheckService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DeviceCheckService create(Ref ref) {
    return deviceCheckService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceCheckService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceCheckService>(value),
    );
  }
}

String _$deviceCheckServiceHash() =>
    r'3a9b68be7f65aadb88ff699bd14f6774238c7f3d';

/// A private rehearsal of one live (scope 2.5). It reads the seller's
/// products once and then only changes its own copy on the phone: it calls
/// no repository, so nothing is reserved, ordered or sent.

@ProviderFor(Rehearsal)
final rehearsalProvider = RehearsalFamily._();

/// A private rehearsal of one live (scope 2.5). It reads the seller's
/// products once and then only changes its own copy on the phone: it calls
/// no repository, so nothing is reserved, ordered or sent.
final class RehearsalProvider
    extends $NotifierProvider<Rehearsal, RehearsalState> {
  /// A private rehearsal of one live (scope 2.5). It reads the seller's
  /// products once and then only changes its own copy on the phone: it calls
  /// no repository, so nothing is reserved, ordered or sent.
  RehearsalProvider._({
    required RehearsalFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'rehearsalProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$rehearsalHash();

  @override
  String toString() {
    return r'rehearsalProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  Rehearsal create() => Rehearsal();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RehearsalState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RehearsalState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RehearsalProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$rehearsalHash() => r'336471dfbc940e2d206d682dbe75fee2b6d36db6';

/// A private rehearsal of one live (scope 2.5). It reads the seller's
/// products once and then only changes its own copy on the phone: it calls
/// no repository, so nothing is reserved, ordered or sent.

final class RehearsalFamily extends $Family
    with
        $ClassFamilyOverride<
          Rehearsal,
          RehearsalState,
          RehearsalState,
          RehearsalState,
          (String, String)
        > {
  RehearsalFamily._()
    : super(
        retry: null,
        name: r'rehearsalProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A private rehearsal of one live (scope 2.5). It reads the seller's
  /// products once and then only changes its own copy on the phone: it calls
  /// no repository, so nothing is reserved, ordered or sent.

  RehearsalProvider call(String liveId, String sellerId) =>
      RehearsalProvider._(argument: (liveId, sellerId), from: this);

  @override
  String toString() => r'rehearsalProvider';
}

/// A private rehearsal of one live (scope 2.5). It reads the seller's
/// products once and then only changes its own copy on the phone: it calls
/// no repository, so nothing is reserved, ordered or sent.

abstract class _$Rehearsal extends $Notifier<RehearsalState> {
  late final _$args = ref.$arg as (String, String);
  String get liveId => _$args.$1;
  String get sellerId => _$args.$2;

  RehearsalState build(String liveId, String sellerId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RehearsalState, RehearsalState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RehearsalState, RehearsalState>,
              RehearsalState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
