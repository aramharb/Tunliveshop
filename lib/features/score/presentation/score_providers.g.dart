// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'score_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The public figures of [userId] (scope 18.7).

@ProviderFor(profileScore)
final profileScoreProvider = ProfileScoreFamily._();

/// The public figures of [userId] (scope 18.7).

final class ProfileScoreProvider
    extends
        $FunctionalProvider<
          AsyncValue<ProfileScore>,
          ProfileScore,
          Stream<ProfileScore>
        >
    with $FutureModifier<ProfileScore>, $StreamProvider<ProfileScore> {
  /// The public figures of [userId] (scope 18.7).
  ProfileScoreProvider._({
    required ProfileScoreFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'profileScoreProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$profileScoreHash();

  @override
  String toString() {
    return r'profileScoreProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<ProfileScore> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<ProfileScore> create(Ref ref) {
    final argument = this.argument as String;
    return profileScore(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProfileScoreProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$profileScoreHash() => r'8b2c15fa5b80347510898d8646bb41bce728b923';

/// The public figures of [userId] (scope 18.7).

final class ProfileScoreFamily extends $Family
    with $FunctionalFamilyOverride<Stream<ProfileScore>, String> {
  ProfileScoreFamily._()
    : super(
        retry: null,
        name: r'profileScoreProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The public figures of [userId] (scope 18.7).

  ProfileScoreProvider call(String userId) =>
      ProfileScoreProvider._(argument: userId, from: this);

  @override
  String toString() => r'profileScoreProvider';
}

/// Whether the signed-in person already has an open report on [sellerId].

@ProviderFor(hasOpenReport)
final hasOpenReportProvider = HasOpenReportFamily._();

/// Whether the signed-in person already has an open report on [sellerId].

final class HasOpenReportProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  /// Whether the signed-in person already has an open report on [sellerId].
  HasOpenReportProvider._({
    required HasOpenReportFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'hasOpenReportProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$hasOpenReportHash();

  @override
  String toString() {
    return r'hasOpenReportProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    final argument = this.argument as String;
    return hasOpenReport(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is HasOpenReportProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$hasOpenReportHash() => r'45f7675d5350c52c64d30b4f043bc90815e2af54';

/// Whether the signed-in person already has an open report on [sellerId].

final class HasOpenReportFamily extends $Family
    with $FunctionalFamilyOverride<Stream<bool>, String> {
  HasOpenReportFamily._()
    : super(
        retry: null,
        name: r'hasOpenReportProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Whether the signed-in person already has an open report on [sellerId].

  HasOpenReportProvider call(String sellerId) =>
      HasOpenReportProvider._(argument: sellerId, from: this);

  @override
  String toString() => r'hasOpenReportProvider';
}
