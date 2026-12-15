// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A live's chat lines, pinned message and reactions, live.

@ProviderFor(liveChat)
final liveChatProvider = LiveChatFamily._();

/// A live's chat lines, pinned message and reactions, live.

final class LiveChatProvider
    extends
        $FunctionalProvider<AsyncValue<LiveChat>, LiveChat, Stream<LiveChat>>
    with $FutureModifier<LiveChat>, $StreamProvider<LiveChat> {
  /// A live's chat lines, pinned message and reactions, live.
  LiveChatProvider._({
    required LiveChatFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'liveChatProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$liveChatHash();

  @override
  String toString() {
    return r'liveChatProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<LiveChat> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<LiveChat> create(Ref ref) {
    final argument = this.argument as String;
    return liveChat(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LiveChatProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$liveChatHash() => r'd8691dea54a38a73583240d084249a68c12dd248';

/// A live's chat lines, pinned message and reactions, live.

final class LiveChatFamily extends $Family
    with $FunctionalFamilyOverride<Stream<LiveChat>, String> {
  LiveChatFamily._()
    : super(
        retry: null,
        name: r'liveChatProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A live's chat lines, pinned message and reactions, live.

  LiveChatProvider call(String liveId) =>
      LiveChatProvider._(argument: liveId, from: this);

  @override
  String toString() => r'liveChatProvider';
}
