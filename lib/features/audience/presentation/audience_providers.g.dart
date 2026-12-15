// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audience_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Who is watching the signed-in seller's live.

@ProviderFor(liveViewers)
final liveViewersProvider = LiveViewersFamily._();

/// Who is watching the signed-in seller's live.

final class LiveViewersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LiveViewer>>,
          List<LiveViewer>,
          Stream<List<LiveViewer>>
        >
    with $FutureModifier<List<LiveViewer>>, $StreamProvider<List<LiveViewer>> {
  /// Who is watching the signed-in seller's live.
  LiveViewersProvider._({
    required LiveViewersFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'liveViewersProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$liveViewersHash();

  @override
  String toString() {
    return r'liveViewersProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<LiveViewer>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<LiveViewer>> create(Ref ref) {
    final argument = this.argument as String;
    return liveViewers(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LiveViewersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$liveViewersHash() => r'f83c4be445e2b22bc98817da4981e33e971a94be';

/// Who is watching the signed-in seller's live.

final class LiveViewersFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<LiveViewer>>, String> {
  LiveViewersFamily._()
    : super(
        retry: null,
        name: r'liveViewersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Who is watching the signed-in seller's live.

  LiveViewersProvider call(String liveId) =>
      LiveViewersProvider._(argument: liveId, from: this);

  @override
  String toString() => r'liveViewersProvider';
}

/// When the signed-in viewer's mute in the live ends, or null.

@ProviderFor(myMute)
final myMuteProvider = MyMuteFamily._();

/// When the signed-in viewer's mute in the live ends, or null.

final class MyMuteProvider
    extends
        $FunctionalProvider<AsyncValue<DateTime?>, DateTime?, Stream<DateTime?>>
    with $FutureModifier<DateTime?>, $StreamProvider<DateTime?> {
  /// When the signed-in viewer's mute in the live ends, or null.
  MyMuteProvider._({
    required MyMuteFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'myMuteProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$myMuteHash();

  @override
  String toString() {
    return r'myMuteProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<DateTime?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<DateTime?> create(Ref ref) {
    final argument = this.argument as String;
    return myMute(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MyMuteProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$myMuteHash() => r'85ba638738a05ef38c29baf348fd3ad2ab3aa19c';

/// When the signed-in viewer's mute in the live ends, or null.

final class MyMuteFamily extends $Family
    with $FunctionalFamilyOverride<Stream<DateTime?>, String> {
  MyMuteFamily._()
    : super(
        retry: null,
        name: r'myMuteProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// When the signed-in viewer's mute in the live ends, or null.

  MyMuteProvider call(String liveId) =>
      MyMuteProvider._(argument: liveId, from: this);

  @override
  String toString() => r'myMuteProvider';
}

/// The signed-in seller's blocked words.

@ProviderFor(myBlockedWords)
final myBlockedWordsProvider = MyBlockedWordsProvider._();

/// The signed-in seller's blocked words.

final class MyBlockedWordsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          Stream<List<String>>
        >
    with $FutureModifier<List<String>>, $StreamProvider<List<String>> {
  /// The signed-in seller's blocked words.
  MyBlockedWordsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myBlockedWordsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myBlockedWordsHash();

  @$internal
  @override
  $StreamProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<String>> create(Ref ref) {
    return myBlockedWords(ref);
  }
}

String _$myBlockedWordsHash() => r'29a5011baec4e76d01ad48b0f42016eeb0f9e7b7';

/// The live's newest poll with the signed-in viewer's vote.

@ProviderFor(livePoll)
final livePollProvider = LivePollFamily._();

/// The live's newest poll with the signed-in viewer's vote.

final class LivePollProvider
    extends
        $FunctionalProvider<AsyncValue<LivePoll?>, LivePoll?, Stream<LivePoll?>>
    with $FutureModifier<LivePoll?>, $StreamProvider<LivePoll?> {
  /// The live's newest poll with the signed-in viewer's vote.
  LivePollProvider._({
    required LivePollFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'livePollProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$livePollHash();

  @override
  String toString() {
    return r'livePollProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<LivePoll?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<LivePoll?> create(Ref ref) {
    final argument = this.argument as String;
    return livePoll(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LivePollProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$livePollHash() => r'5ec83ffe9d80ad3f63e4c7e9548d174ecd39d83f';

/// The live's newest poll with the signed-in viewer's vote.

final class LivePollFamily extends $Family
    with $FunctionalFamilyOverride<Stream<LivePoll?>, String> {
  LivePollFamily._()
    : super(
        retry: null,
        name: r'livePollProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The live's newest poll with the signed-in viewer's vote.

  LivePollProvider call(String liveId) =>
      LivePollProvider._(argument: liveId, from: this);

  @override
  String toString() => r'livePollProvider';
}
