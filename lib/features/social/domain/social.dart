import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/live/domain/live_session.dart';

part 'social.freezed.dart';

/// At most this many saved searches per person (P3-01).
const int maxSavedSearches = 20;

/// A product or an upcoming live the person keeps for later. Exactly one of
/// [itemId] and [liveId] is set.
@freezed
abstract class Bookmark with _$Bookmark {
  const factory Bookmark({
    required String userId,
    required DateTime createdAt,
    String? itemId,
    String? liveId,
  }) = _Bookmark;
}

/// A discovery search kept under a name, opened again from the saved page.
@freezed
abstract class SavedSearch with _$SavedSearch {
  const factory SavedSearch({
    required String id,
    required String userId,
    required String name,
    required LiveFilter filter,
    required DateTime createdAt,
  }) = _SavedSearch;
}

/// The name kept for a search, trimmed, or null when it is empty or longer
/// than 60 characters.
String? checkSearchName(String raw) {
  final name = raw.trim();
  return name.isEmpty || name.length > 60 ? null : name;
}

/// A short name for a search the person did not name: the words typed, or
/// the category.
String defaultSearchName(
  LiveFilter f, {
  required String Function(String) category,
}) => [
  if (f.query.trim().isNotEmpty) f.query.trim(),
  if (f.category != null) category(f.category!),
  if (f.governorate != null) f.governorate!.label,
].join(' · ');

/// Saved page: followed sellers' lives on air (most watched first) and
/// coming up (soonest first).
({List<LiveSession> now, List<LiveSession> upcoming}) followingFeed(
  Iterable<LiveSession> lives,
  Set<String> followed,
) {
  final mine = lives.where((l) => followed.contains(l.sellerId));
  final now = mine.where((l) => l.status == LiveStatus.live).toList()
    ..sort((a, b) => b.viewerCount.compareTo(a.viewerCount));
  final far = DateTime(9999);
  final upcoming = mine.where((l) => l.status == LiveStatus.scheduled).toList()
    ..sort((a, b) => (a.scheduledAt ?? far).compareTo(b.scheduledAt ?? far));
  return (now: now, upcoming: upcoming);
}

/// Links people can send to a friend. [base] is the app's web address
/// (`SHARE_BASE_URL`); the paths match the app's own routes.
String shopLink(String base, String sellerId) => '$base/shop/$sellerId';
String liveLink(String base, String liveId) => '$base/live/$liveId';
