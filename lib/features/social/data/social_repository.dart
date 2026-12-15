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

  /// When each of the seller's current followers followed (P3-11); the
  /// seller only. Real implementation: `follows` (seller read policy).
  Stream<List<DateTime>> watchFollowTimes(String sellerId);

  /// Counts one share of a live per person (P3-11). Real implementation:
  /// an insert into `live_shares` that ignores a second one.
  Future<void> countLiveShare({required String liveId, required String userId});

  /// How many people shared the live; read by its seller.
  Stream<int> watchLiveShareCount(String liveId);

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
