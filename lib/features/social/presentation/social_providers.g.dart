// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'social_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Sellers the signed-in person follows (P3-01).

@ProviderFor(followedSellers)
final followedSellersProvider = FollowedSellersProvider._();

/// Sellers the signed-in person follows (P3-01).

final class FollowedSellersProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          Stream<Set<String>>
        >
    with $FutureModifier<Set<String>>, $StreamProvider<Set<String>> {
  /// Sellers the signed-in person follows (P3-01).
  FollowedSellersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'followedSellersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$followedSellersHash();

  @$internal
  @override
  $StreamProviderElement<Set<String>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Set<String>> create(Ref ref) {
    return followedSellers(ref);
  }
}

String _$followedSellersHash() => r'7933ce0b94028abe1860c9f11728b7f6730d7588';

@ProviderFor(followerCount)
final followerCountProvider = FollowerCountFamily._();

final class FollowerCountProvider
    extends $FunctionalProvider<AsyncValue<int>, int, Stream<int>>
    with $FutureModifier<int>, $StreamProvider<int> {
  FollowerCountProvider._({
    required FollowerCountFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'followerCountProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$followerCountHash();

  @override
  String toString() {
    return r'followerCountProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<int> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<int> create(Ref ref) {
    final argument = this.argument as String;
    return followerCount(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FollowerCountProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$followerCountHash() => r'849d428cbc06f830418eaca03b8d24df012de6cd';

final class FollowerCountFamily extends $Family
    with $FunctionalFamilyOverride<Stream<int>, String> {
  FollowerCountFamily._()
    : super(
        retry: null,
        name: r'followerCountProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FollowerCountProvider call(String sellerId) =>
      FollowerCountProvider._(argument: sellerId, from: this);

  @override
  String toString() => r'followerCountProvider';
}

/// Followed sellers' lives on air and coming up.

@ProviderFor(followedLives)
final followedLivesProvider = FollowedLivesProvider._();

/// Followed sellers' lives on air and coming up.

final class FollowedLivesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LiveSession>>,
          List<LiveSession>,
          Stream<List<LiveSession>>
        >
    with
        $FutureModifier<List<LiveSession>>,
        $StreamProvider<List<LiveSession>> {
  /// Followed sellers' lives on air and coming up.
  FollowedLivesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'followedLivesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$followedLivesHash();

  @$internal
  @override
  $StreamProviderElement<List<LiveSession>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<LiveSession>> create(Ref ref) {
    return followedLives(ref);
  }
}

String _$followedLivesHash() => r'65d90c5e9cfe61fac225c98f1733a19dc7fd3371';

@ProviderFor(myBookmarks)
final myBookmarksProvider = MyBookmarksProvider._();

final class MyBookmarksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Bookmark>>,
          List<Bookmark>,
          Stream<List<Bookmark>>
        >
    with $FutureModifier<List<Bookmark>>, $StreamProvider<List<Bookmark>> {
  MyBookmarksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myBookmarksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myBookmarksHash();

  @$internal
  @override
  $StreamProviderElement<List<Bookmark>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Bookmark>> create(Ref ref) {
    return myBookmarks(ref);
  }
}

String _$myBookmarksHash() => r'62facd604bd8a37f9422813c190ee9022c6974fc';

@ProviderFor(mySavedSearches)
final mySavedSearchesProvider = MySavedSearchesProvider._();

final class MySavedSearchesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SavedSearch>>,
          List<SavedSearch>,
          Stream<List<SavedSearch>>
        >
    with
        $FutureModifier<List<SavedSearch>>,
        $StreamProvider<List<SavedSearch>> {
  MySavedSearchesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mySavedSearchesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mySavedSearchesHash();

  @$internal
  @override
  $StreamProviderElement<List<SavedSearch>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<SavedSearch>> create(Ref ref) {
    return mySavedSearches(ref);
  }
}

String _$mySavedSearchesHash() => r'99ca288440a5bac464bf864310dbacc6e645c22d';
