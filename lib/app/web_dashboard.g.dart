// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'web_dashboard.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// True in the browser: the app is then the seller's web dashboard
/// (scope 1, P4-08). Buyers use the phone apps; a web buyer app is out of
/// scope (18.3). Tests override it.

@ProviderFor(webDashboard)
final webDashboardProvider = WebDashboardProvider._();

/// True in the browser: the app is then the seller's web dashboard
/// (scope 1, P4-08). Buyers use the phone apps; a web buyer app is out of
/// scope (18.3). Tests override it.

final class WebDashboardProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// True in the browser: the app is then the seller's web dashboard
  /// (scope 1, P4-08). Buyers use the phone apps; a web buyer app is out of
  /// scope (18.3). Tests override it.
  WebDashboardProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'webDashboardProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$webDashboardHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return webDashboard(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$webDashboardHash() => r'cb70967f0bbbc5e070277cf0a5e4b0281dc8e173';
