// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_screen.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Lives for the home feed: on now first (most viewers), then upcoming.

@ProviderFor(homeLives)
final homeLivesProvider = HomeLivesProvider._();

/// Lives for the home feed: on now first (most viewers), then upcoming.

final class HomeLivesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LiveSession>>,
          List<LiveSession>,
          FutureOr<List<LiveSession>>
        >
    with
        $FutureModifier<List<LiveSession>>,
        $FutureProvider<List<LiveSession>> {
  /// Lives for the home feed: on now first (most viewers), then upcoming.
  HomeLivesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeLivesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeLivesHash();

  @$internal
  @override
  $FutureProviderElement<List<LiveSession>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<LiveSession>> create(Ref ref) {
    return homeLives(ref);
  }
}

String _$homeLivesHash() => r'd8349be820855d6ff59d40fd133a3afa98f3d7cb';
