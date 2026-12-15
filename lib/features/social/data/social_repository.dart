import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/social/domain/social.dart';

/// Follows, bookmarks and saved searches (P3-01). All of it is private to
/// the person, except the follower count on a shop.
abstract interface class SocialRepository {
  Stream<Set<String>> watchFollowedSellers(String userId);

  /// Refused with `notFound` when [sellerId] has no shop.
  Future<Result<void>> setFollow({
    required String userId,
    required String sellerId,
    required bool follow,
  });

  Stream<int> watchFollowerCount(String sellerId);

  /// Followed sellers' lives that are on air or scheduled.
  Stream<List<LiveSession>> watchFollowedLives(String userId);

  /// Newest first.
  Stream<List<Bookmark>> watchBookmarks(String userId);

  Future<Result<void>> setBookmark({
    required String userId,
    required bool on,
    String? itemId,
    String? liveId,
  });

  /// Newest first.
  Stream<List<SavedSearch>> watchSavedSearches(String userId);

  /// Refused with `limitReached` past [maxSavedSearches].
  Future<Result<SavedSearch>> saveSearch({
    required String id,
    required String userId,
    required String name,
    required LiveFilter filter,
  });

  Future<void> deleteSavedSearch(String id);
}
