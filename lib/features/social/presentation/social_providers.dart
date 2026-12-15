import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/social/domain/social.dart';

part 'social_providers.g.dart';

String? _me(Ref ref) =>
    ref.watch(currentUserProvider.select((u) => u.value?.id));

/// Sellers the signed-in person follows (P3-01).
@riverpod
Stream<Set<String>> followedSellers(Ref ref) {
  final me = _me(ref);
  if (me == null) return Stream.value(const {});
  return ref.watch(socialRepositoryProvider).watchFollowedSellers(me);
}

@riverpod
Stream<int> followerCount(Ref ref, String sellerId) =>
    ref.watch(socialRepositoryProvider).watchFollowerCount(sellerId);

/// When each of the signed-in seller's followers followed (P3-11).
@riverpod
Stream<List<DateTime>> myFollowTimes(Ref ref) {
  final me = _me(ref);
  if (me == null) return Stream.value(const []);
  return ref.watch(socialRepositoryProvider).watchFollowTimes(me);
}

/// How many people shared the live (P3-11).
@riverpod
Stream<int> liveShareCount(Ref ref, String liveId) =>
    ref.watch(socialRepositoryProvider).watchLiveShareCount(liveId);

/// Followed sellers' lives on air and coming up.
@riverpod
Stream<List<LiveSession>> followedLives(Ref ref) {
  final me = _me(ref);
  if (me == null) return Stream.value(const []);
  return ref.watch(socialRepositoryProvider).watchFollowedLives(me);
}

@riverpod
Stream<List<Bookmark>> myBookmarks(Ref ref) {
  final me = _me(ref);
  if (me == null) return Stream.value(const []);
  return ref.watch(socialRepositoryProvider).watchBookmarks(me);
}

@riverpod
Stream<List<SavedSearch>> mySavedSearches(Ref ref) {
  final me = _me(ref);
  if (me == null) return Stream.value(const []);
  return ref.watch(socialRepositoryProvider).watchSavedSearches(me);
}
