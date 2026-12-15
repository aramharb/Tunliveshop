import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/social/data/social_repository.dart';
import 'package:souk_live/features/social/domain/social.dart';

class FakeSocialRepository implements SocialRepository {
  FakeSocialRepository(this._db);

  final FakeBackend _db;

  @override
  Stream<Set<String>> watchFollowedSellers(String userId) =>
      _db.watch(() => {...?_db.follows[userId]});

  @override
  Future<Result<void>> setFollow({
    required String userId,
    required String sellerId,
    required bool follow,
  }) async {
    await _db.delay();
    if (!_db.shops.containsKey(sellerId) || sellerId == userId) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    final mine = _db.follows.putIfAbsent(userId, () => {});
    if (follow) {
      if (mine.add(sellerId)) _db.followedAt[(userId, sellerId)] = _db.clock();
    } else {
      mine.remove(sellerId);
      _db.followedAt.remove((userId, sellerId));
    }
    _db.notify();
    return const Ok(null);
  }

  @override
  Stream<int> watchFollowerCount(String sellerId) => _db.watch(
    () => _db.follows.values.where((s) => s.contains(sellerId)).length,
  );

  @override
  Stream<List<DateTime>> watchFollowTimes(String sellerId) => _db.watch(
    () => [
      for (final e in _db.follows.entries)
        if (e.value.contains(sellerId))
          // Seeded follows have no date: they count as old.
          _db.followedAt[(e.key, sellerId)] ?? DateTime(2000),
    ],
  );

  @override
  Future<void> countLiveShare({
    required String liveId,
    required String userId,
  }) async {
    if (_db.liveShares.putIfAbsent(liveId, () => {}).add(userId)) _db.notify();
  }

  @override
  Stream<int> watchLiveShareCount(String liveId) =>
      _db.watch(() => _db.liveShares[liveId]?.length ?? 0);

  @override
  Stream<List<LiveSession>> watchFollowedLives(String userId) => _db.watch(() {
    final followed = _db.follows[userId] ?? const {};
    return _db.lives.values
        .where(
          (l) =>
              followed.contains(l.sellerId) &&
              (l.status == LiveStatus.live || l.status == LiveStatus.scheduled),
        )
        .toList();
  });

  @override
  Stream<List<Bookmark>> watchBookmarks(String userId) => _db.watch(
    () =>
        _db.bookmarks.where((b) => b.userId == userId).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
  );

  @override
  Future<Result<void>> setBookmark({
    required String userId,
    required bool on,
    String? itemId,
    String? liveId,
  }) async {
    await _db.delay();
    if ((itemId == null) == (liveId == null)) {
      return const Err(RuleFailure(RuleCode.invalidRequest));
    }
    if (itemId != null && !_db.items.containsKey(itemId) ||
        liveId != null && !_db.lives.containsKey(liveId)) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    bool same(Bookmark b) =>
        b.userId == userId && b.itemId == itemId && b.liveId == liveId;
    _db.bookmarks.removeWhere(same);
    if (on) {
      _db.bookmarks.add(
        Bookmark(
          userId: userId,
          itemId: itemId,
          liveId: liveId,
          createdAt: _db.clock(),
        ),
      );
    }
    _db.notify();
    return const Ok(null);
  }

  @override
  Stream<List<SavedSearch>> watchSavedSearches(String userId) => _db.watch(
    () =>
        _db.savedSearches.values.where((s) => s.userId == userId).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
  );

  @override
  Future<Result<SavedSearch>> saveSearch({
    required String id,
    required String userId,
    required String name,
    required LiveFilter filter,
  }) async {
    await _db.delay();
    final existing = _db.savedSearches[id];
    if (existing != null) return Ok(existing);
    final clean = checkSearchName(name);
    if (clean == null) return const Err(RuleFailure(RuleCode.invalidRequest));
    final count = _db.savedSearches.values
        .where((s) => s.userId == userId)
        .length;
    if (count >= maxSavedSearches) {
      return const Err(RuleFailure(RuleCode.limitReached));
    }
    final saved = SavedSearch(
      id: id,
      userId: userId,
      name: clean,
      // The page is not part of what is kept.
      filter: filter.copyWith(page: 1),
      createdAt: _db.clock(),
    );
    _db
      ..savedSearches[id] = saved
      ..notify();
    return Ok(saved);
  }

  @override
  Future<void> deleteSavedSearch(String id) async {
    await _db.delay();
    _db
      ..savedSearches.remove(id)
      ..notify();
  }
}
