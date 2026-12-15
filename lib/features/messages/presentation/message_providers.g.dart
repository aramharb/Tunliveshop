// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(myConversations)
final myConversationsProvider = MyConversationsProvider._();

final class MyConversationsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Conversation>>,
          List<Conversation>,
          Stream<List<Conversation>>
        >
    with
        $FutureModifier<List<Conversation>>,
        $StreamProvider<List<Conversation>> {
  MyConversationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myConversationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myConversationsHash();

  @$internal
  @override
  $StreamProviderElement<List<Conversation>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Conversation>> create(Ref ref) {
    return myConversations(ref);
  }
}

String _$myConversationsHash() => r'8ce78643ad7624660070d2af193f337bc140149e';

/// Conversations with a message the person has not opened.

@ProviderFor(unreadConversationCount)
final unreadConversationCountProvider = UnreadConversationCountProvider._();

/// Conversations with a message the person has not opened.

final class UnreadConversationCountProvider
    extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// Conversations with a message the person has not opened.
  UnreadConversationCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unreadConversationCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unreadConversationCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return unreadConversationCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$unreadConversationCountHash() =>
    r'baf098e047df9df78086681f07724499b74f0771';

@ProviderFor(thread)
final threadProvider = ThreadFamily._();

final class ThreadProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<DirectMessage>>,
          List<DirectMessage>,
          Stream<List<DirectMessage>>
        >
    with
        $FutureModifier<List<DirectMessage>>,
        $StreamProvider<List<DirectMessage>> {
  ThreadProvider._({
    required ThreadFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'threadProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$threadHash();

  @override
  String toString() {
    return r'threadProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<DirectMessage>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<DirectMessage>> create(Ref ref) {
    final argument = this.argument as String;
    return thread(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ThreadProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$threadHash() => r'00bad9a628a5918821128acebf73c2845f8c34c9';

final class ThreadFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<DirectMessage>>, String> {
  ThreadFamily._()
    : super(
        retry: null,
        name: r'threadProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ThreadProvider call(String otherId) =>
      ThreadProvider._(argument: otherId, from: this);

  @override
  String toString() => r'threadProvider';
}

@ProviderFor(personName)
final personNameProvider = PersonNameFamily._();

final class PersonNameProvider
    extends $FunctionalProvider<AsyncValue<String>, String, Stream<String>>
    with $FutureModifier<String>, $StreamProvider<String> {
  PersonNameProvider._({
    required PersonNameFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'personNameProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$personNameHash();

  @override
  String toString() {
    return r'personNameProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<String> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<String> create(Ref ref) {
    final argument = this.argument as String;
    return personName(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PersonNameProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$personNameHash() => r'e2519386d4bf4839b6f5c20704fb4700f56b7b2b';

final class PersonNameFamily extends $Family
    with $FunctionalFamilyOverride<Stream<String>, String> {
  PersonNameFamily._()
    : super(
        retry: null,
        name: r'personNameProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PersonNameProvider call(String userId) =>
      PersonNameProvider._(argument: userId, from: this);

  @override
  String toString() => r'personNameProvider';
}

@ProviderFor(iBlocked)
final iBlockedProvider = IBlockedFamily._();

final class IBlockedProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  IBlockedProvider._({
    required IBlockedFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'iBlockedProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$iBlockedHash();

  @override
  String toString() {
    return r'iBlockedProvider'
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
    return iBlocked(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is IBlockedProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$iBlockedHash() => r'22f945db2999b9c0a2153c90885515de499ec956';

final class IBlockedFamily extends $Family
    with $FunctionalFamilyOverride<Stream<bool>, String> {
  IBlockedFamily._()
    : super(
        retry: null,
        name: r'iBlockedProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  IBlockedProvider call(String otherId) =>
      IBlockedProvider._(argument: otherId, from: this);

  @override
  String toString() => r'iBlockedProvider';
}
