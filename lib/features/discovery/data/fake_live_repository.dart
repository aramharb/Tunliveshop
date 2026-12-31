import 'package:uuid/uuid.dart';

import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/core/catalog/tags.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/page.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/text/arabizi.dart';
import 'package:souk_live/features/discovery/data/live_repository.dart';
import 'package:souk_live/features/discovery/data/fake_product_feed_repository.dart';
import 'package:souk_live/features/discovery/data/fake_ranking.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/discovery/domain/ranking.dart';
import 'package:souk_live/features/discovery/domain/text_match.dart';
import 'package:souk_live/features/live/domain/live_plan.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/reviews/domain/review.dart';
import 'package:souk_live/features/score/data/fake_score_repository.dart';
import 'package:souk_live/features/seller_items/domain/pin_rule.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/trust/data/fake_trust_repository.dart';

/// Mock-mode lives. Applies the same rules the Edge Functions will enforce.
class FakeLiveRepository implements LiveRepository {
  FakeLiveRepository(this._db, {this._uuid = const Uuid()});

  final FakeBackend _db;
  final Uuid _uuid;

  static const int pageSize = 20;

  @override
  Future<Result<PageResult<LiveSession>>> search(
    LiveFilter filter, {
    WordLabels labels = const {},
  }) async {
    await _db.delay();
    final words = queryWords(filter.query);
    final tagGroups = tagFilterGroups(filter.tags);
    final matches = _db.lives.values.where((live) {
      if (live.status == LiveStatus.ended ||
          live.status == LiveStatus.cancelled) {
        return false;
      }
      if (fakeIsClosed(_db, live.sellerId)) return false;
      if (filter.status != null && live.status != filter.status) return false;
      if (filter.sellerId != null && live.sellerId != filter.sellerId) {
        return false;
      }
      if (!_inPriceRange(live, filter)) return false;
      if (!_matchesPlace(_db.shops[live.sellerId]?.governorate, filter) ||
          !_matchesRating(live.sellerId, filter)) {
        return false;
      }
      if (!_hasFormat(live, filter.format)) return false;
      if (!_hasCategoryAndTags(live, filter.category, tagGroups)) return false;
      if (words.isEmpty) return true;
      // Every word in the live and seller texts, or every word in one of
      // the seller's products.
      final seller = _db.users[live.sellerId]?.displayName ?? '';
      return matchesWords(
            words,
            text:
                '${normalizeArabizi('${live.title} ${live.category}')} '
                '${normalizeArabizi(seller)}',
            category: live.category,
            tags: live.tags,
            labels: labels,
          ) ||
          _db.items.values.any(
            (i) =>
                i.sellerId == live.sellerId &&
                i.status == ItemStatus.active &&
                _itemMatchesWords(i, words, labels),
          );
    }).toList()..sort((a, b) => _compare(a, b, filter.sort));
    return Ok(_page(matches, filter.page));
  }

  @override
  Future<Result<PageResult<SellerItem>>> searchProducts(
    LiveFilter filter, {
    WordLabels labels = const {},
  }) async {
    await _db.delay();
    final words = queryWords(filter.query);
    final tagGroups = tagFilterGroups(filter.tags);
    final min = filter.minPriceMillimes;
    final max = filter.maxPriceMillimes;
    final matches = _db.items.values
        .where(
          (i) =>
              fakeOnSale(_db, i) &&
              (filter.sellerId == null || i.sellerId == filter.sellerId) &&
              (filter.category == null ||
                  matchesCategory(i.category, filter.category!)) &&
              matchesTagGroups(i.tags, tagGroups) &&
              (min == null || i.priceMillimes >= min) &&
              (max == null || i.priceMillimes <= max) &&
              (filter.format == null || i.sellingMethod == filter.format) &&
              _matchesPlace(fakeGovernorate(_db, i), filter) &&
              _matchesRating(i.sellerId, filter) &&
              _itemMatchesWords(i, words, labels),
        )
        .toList();
    // Sellers first, the last one added on top. Then the buyers (scope 18.8):
    // the highest buyer score, then the newest.
    final sorted = matches.reversed.indexed.toList()
      ..sort((x, y) {
        final (a, b) = (x.$2, y.$2);
        final fromBuyer = fakeFromBuyer(_db, a);
        if (fromBuyer != fakeFromBuyer(_db, b)) return fromBuyer ? 1 : -1;
        if (fromBuyer) {
          final byScore = fakeBuyerScore(
            _db,
            b.sellerId,
          ).compareTo(fakeBuyerScore(_db, a.sellerId));
          if (byScore != 0) return byScore;
          final byDate = fakeAddedAt(_db, b).compareTo(fakeAddedAt(_db, a));
          if (byDate != 0) return byDate;
        }
        return x.$1.compareTo(y.$1);
      });
    return Ok(_page([for (final (_, item) in sorted) item], filter.page));
  }

  PageResult<T> _page<T>(List<T> all, int page) {
    final start = (page - 1) * pageSize;
    return PageResult(
      items: all.skip(start).take(pageSize).toList(),
      nextPage: start + pageSize < all.length ? page + 1 : null,
    );
  }

  /// Name, description, category and tags, like `items.search_text` in SQL.
  bool _itemMatchesWords(SellerItem i, List<String> words, WordLabels labels) =>
      matchesWords(
        words,
        text: normalizeArabizi(
          '${i.title} ${i.description ?? ''} ${i.category}',
        ),
        category: i.category,
        tags: i.tags,
        labels: labels,
      );

  bool _inPriceRange(LiveSession live, LiveFilter filter) {
    final min = filter.minPriceMillimes;
    final max = filter.maxPriceMillimes;
    if (min == null && max == null) return true;
    return _db.items.values.any(
      (i) =>
          i.sellerId == live.sellerId &&
          (min == null || i.priceMillimes >= min) &&
          (max == null || i.priceMillimes <= max),
    );
  }

  bool _matchesPlace(Governorate? place, LiveFilter filter) =>
      filter.governorate == null || place == filter.governorate;

  /// Without a review, a seller or a buyer who sells counts as 0.
  bool _matchesRating(String sellerId, LiveFilter filter) {
    final minRating = filter.minRating;
    if (minRating == null) return true;
    final rating = shopRating(
      _db.reviews.values.where((r) => r.sellerId == sellerId),
    );
    return (rating.average ?? 0) >= minRating;
  }

  /// A live with its own product list shows those; otherwise every product
  /// of the seller.
  Iterable<SellerItem> _shown(LiveSession live) => live.productIds.isEmpty
      ? _db.items.values.where((i) => i.sellerId == live.sellerId)
      : live.productIds.map((id) => _db.items[id]).nonNulls;

  bool _hasFormat(LiveSession live, SellingMethod? format) =>
      format == null || _shown(live).any((i) => i.sellingMethod == format);

  /// The category is the live's own or that of a product on sale it shows,
  /// and the ticked tags are all met by the live or by one such product.
  bool _hasCategoryAndTags(
    LiveSession live,
    String? category,
    List<List<String>> tagGroups,
  ) {
    final active = _shown(live).where((i) => i.status == ItemStatus.active);
    return (category == null ||
            matchesCategory(live.category, category) ||
            active.any((i) => matchesCategory(i.category, category))) &&
        (matchesTagGroups(live.tags, tagGroups) ||
            active.any((i) => matchesTagGroups(i.tags, tagGroups)));
  }

  int _compare(LiveSession a, LiveSession b, LiveSort sort) {
    // Lives on air always come before scheduled ones.
    final byStatus = a.status.index.compareTo(b.status.index);
    if (byStatus != 0) return -byStatus;
    return switch (sort) {
      LiveSort.viewers => b.viewerCount.compareTo(a.viewerCount),
      LiveSort.newest => _db.liveOrder[b.id]!.compareTo(_db.liveOrder[a.id]!),
    };
  }

  @override
  Stream<LiveSession?> watchLive(String liveId) =>
      _db.watch(() => _db.lives[liveId]);

  @override
  Stream<int?> watchInterestedCount({
    required String callerId,
    required String liveId,
  }) => _db.watch(() {
    final live = _db.lives[liveId];
    if (live == null || live.sellerId != callerId) return null;
    return _db.bookmarks.where((b) => b.liveId == liveId).length;
  });

  @override
  Stream<List<LiveSession>> watchSellerLives(String sellerId) => _db.watch(
    () => _db.lives.values.where((l) => l.sellerId == sellerId).toList()
      ..sort((a, b) => _db.liveOrder[b.id]!.compareTo(_db.liveOrder[a.id]!)),
  );

  @override
  Future<Result<LiveSession>> createLive({
    required String sellerId,
    required String title,
    required String category,
    String? description,
    List<String> tags = const [],
    String? coverUrl,
    DateTime? scheduledAt,
    List<String> productIds = const [],
    bool repeatWeekly = false,
  }) async {
    await _db.delay();
    final seller = _db.users[sellerId];
    if (seller == null || !seller.isSeller) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    if (fakeFrozenRefusal(_db, [sellerId]) case final code?) {
      return Err(RuleFailure(code));
    }
    if (fakeClosedRefusal(_db, sellerId) case final code?) {
      return Err(RuleFailure(code));
    }
    final checked = validateLivePlan(
      LiveSession(
        id: _uuid.v4(),
        sellerId: sellerId,
        title: title,
        category: category,
        status: LiveStatus.scheduled,
        scheduledAt: scheduledAt ?? _db.clock(),
        description: description,
        tags: tags,
        thumbnailUrl: coverUrl,
        productIds: productIds,
        repeatWeekly: repeatWeekly,
      ),
      now: _db.clock(),
      items: _db.items,
    );
    if (checked is Ok<LiveSession>) {
      _db.addLive(checked.value, notifyListeners: false);
      announceFakeLive(_db, checked.value);
      _db.notify();
    }
    return checked;
  }

  @override
  Future<Result<LiveSession>> updateLive({
    required String callerId,
    required LiveSession live,
  }) async {
    await _db.delay();
    final existing = _db.lives[live.id];
    if (existing == null) return const Err(RuleFailure(RuleCode.notFound));
    if (existing.sellerId != callerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    if (fakeFrozenRefusal(_db, [callerId]) case final code?) {
      return Err(RuleFailure(code));
    }
    if (existing.status != LiveStatus.scheduled) {
      return const Err(RuleFailure(RuleCode.liveNotEditable));
    }
    final checked = validateLivePlan(
      live.copyWith(
        sellerId: existing.sellerId,
        status: existing.status,
        viewerCount: existing.viewerCount,
      ),
      now: _db.clock(),
      items: _db.items,
    );
    if (checked is Ok<LiveSession>) {
      // A new time gets a new reminder (`lives_reminder_reset`).
      if (checked.value.scheduledAt != existing.scheduledAt) {
        _db.liveRemindersSent.remove(live.id);
        if (startsWithinReminderLead(checked.value.scheduledAt, _db.clock())) {
          _db.liveRemindersSent.add(live.id);
        }
      }
      _db.addLive(checked.value);
    }
    return checked;
  }

  @override
  Future<Result<void>> cancelLive({
    required String callerId,
    required String liveId,
  }) async {
    await _db.delay();
    final live = _db.lives[liveId];
    if (live == null) return const Err(RuleFailure(RuleCode.notFound));
    if (live.sellerId != callerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    if (live.status != LiveStatus.scheduled) {
      return const Err(RuleFailure(RuleCode.liveNotEditable));
    }
    _db.addLive(live.copyWith(status: LiveStatus.cancelled));
    return const Ok(null);
  }

  @override
  Future<Result<void>> startLive(String liveId) async {
    await _db.delay();
    final live = _db.lives[liveId];
    if (live == null) return const Err(RuleFailure(RuleCode.notFound));
    if (fakeFrozenRefusal(_db, [live.sellerId]) case final code?) {
      return Err(RuleFailure(code));
    }
    if (fakeClosedRefusal(_db, live.sellerId) case final code?) {
      return Err(RuleFailure(code));
    }
    if (live.status != LiveStatus.scheduled) {
      return const Err(RuleFailure(RuleCode.liveNotEditable));
    }
    _db.addLive(
      live.copyWith(status: LiveStatus.live, startedAt: _db.clock()),
      notifyListeners: false,
    );
    // Like `notify_live_started`: followers and the people who saved the
    // live hear about it (P2-10, owner 17 Dec 2026).
    for (final person in fakeLiveAudience(_db, live)) {
      _db.notifyUser(person, NotificationKind.followedLive, {
        'live_id': live.id,
        'seller_id': live.sellerId,
        'title': live.title,
      });
    }
    _db.notify();
    return const Ok(null);
  }

  @override
  Future<Result<void>> endLive(String liveId) async {
    await _db.delay();
    final live = _db.lives[liveId];
    if (live == null) return const Err(RuleFailure(RuleCode.notFound));
    _db.pinned.remove(liveId);
    final ended = live.copyWith(
      status: LiveStatus.ended,
      viewerCount: 0,
      endedAt: _db.clock(),
    );
    _db.addLive(ended);
    // Like `plan_next_weekly_live`: a weekly live plans the next week once.
    final next = live.status == LiveStatus.ended
        ? null
        : nextWeeklyLive(
            ended,
            id: _uuid.v4(),
            now: _db.clock(),
            items: _db.items,
          );
    if (next != null && !_db.lives.values.any((l) => l.repeatOf == live.id)) {
      _db.addLive(next, notifyListeners: false);
      announceFakeLive(_db, next);
      _db.notify();
    }
    return const Ok(null);
  }

  @override
  Future<Result<void>> pinItem({
    required String liveId,
    required String itemId,
  }) async {
    final live = _db.lives[liveId];
    if (live == null) return const Err(RuleFailure(RuleCode.notFound));
    if (fakeFrozenRefusal(_db, [live.sellerId]) case final code?) {
      return Err(RuleFailure(code));
    }
    if (live.status != LiveStatus.live) {
      return const Err(RuleFailure(RuleCode.liveNotOn));
    }
    final item = _db.items[itemId];
    if (item == null || item.sellerId != live.sellerId) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    if (!canPin(item)) return const Err(RuleFailure(RuleCode.notPinnable));
    _db
      ..pinned[liveId] = itemId
      ..notify();
    return const Ok(null);
  }

  @override
  Future<Result<void>> unpinItem({required String liveId}) async {
    if (_db.lives[liveId] == null) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    _db
      ..pinned.remove(liveId)
      ..notify();
    return const Ok(null);
  }

  @override
  Future<Result<LiveSession>> addProductsToLive({
    required String callerId,
    required String liveId,
    required List<String> itemIds,
  }) async {
    await _db.delay();
    final live = _db.lives[liveId];
    if (live == null) return const Err(RuleFailure(RuleCode.notFound));
    if (live.sellerId != callerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    if (fakeFrozenRefusal(_db, [callerId]) case final code?) {
      return Err(RuleFailure(code));
    }
    if (live.status != LiveStatus.scheduled && live.status != LiveStatus.live) {
      return const Err(RuleFailure(RuleCode.liveNotEditable));
    }
    // A live that showed every product keeps showing them, plus the new ones.
    final base = live.productIds.isEmpty
        ? [
            for (final i
                in _db.items.values
                    .where(
                      (i) =>
                          i.sellerId == live.sellerId &&
                          i.status == ItemStatus.active,
                    )
                    .toList()
                  ..sort((a, b) => a.code.compareTo(b.code)))
              i.id,
          ]
        : live.productIds;
    final checked = validateLivePlan(
      live.copyWith(productIds: [...base, ...itemIds], scheduledAt: null),
      now: _db.clock(),
      items: _db.items,
    );
    switch (checked) {
      case Ok(:final value):
        final updated = live.copyWith(productIds: value.productIds);
        _db.addLive(updated);
        return Ok(updated);
      case Err(:final failure):
        return Err(failure);
    }
  }

  @override
  Stream<String?> watchPinnedItem(String liveId) =>
      _db.watch(() => _db.pinned[liveId]);

  @override
  Future<Result<List<Recommendation>>> recommended({
    required String userId,
    int limit = 20,
  }) async {
    await _db.delay();
    return Ok(fakeRecommendations(_db, userId, limit: limit));
  }
}

/// Who hears about a live (`live_audience()` in SQL): the seller's followers
/// and the people who saved the live, never the seller.
Set<String> fakeLiveAudience(FakeBackend db, LiveSession live) => {
  for (final MapEntry(key: follower, value: sellers) in db.follows.entries)
    if (sellers.contains(live.sellerId)) follower,
  for (final b in db.bookmarks)
    if (b.liveId == live.id) b.userId,
}..remove(live.sellerId);

/// A newly planned live (`notify_live_scheduled`): its seller's followers
/// hear about it. One starting within the hour gets no separate reminder.
void announceFakeLive(FakeBackend db, LiveSession live) {
  final at = live.scheduledAt;
  if (live.status != LiveStatus.scheduled || at == null) return;
  final now = db.clock();
  if (startsWithinReminderLead(at, now)) db.liveRemindersSent.add(live.id);
  if (!at.isAfter(now)) return;
  for (final person in fakeLiveAudience(db, live)) {
    db.notifyUser(person, NotificationKind.liveScheduled, {
      'live_id': live.id,
      'seller_id': live.sellerId,
      'title': live.title,
      'scheduled_at': at.toUtc().toIso8601String(),
    });
  }
}

/// What `live_reminders()` does every few minutes on the server, on read
/// here: one reminder per live, an hour before it starts. Idempotent.
void sendFakeLiveReminders(FakeBackend db) {
  final now = db.clock();
  for (final live in db.lives.values.toList()) {
    if (db.liveRemindersSent.contains(live.id) ||
        fakeIsClosed(db, live.sellerId) ||
        !liveReminderDue(live, now)) {
      continue;
    }
    db.liveRemindersSent.add(live.id);
    for (final person in fakeLiveAudience(db, live)) {
      db.notifyUser(person, NotificationKind.liveReminder, {
        'live_id': live.id,
        'seller_id': live.sellerId,
        'title': live.title,
        'scheduled_at': live.scheduledAt!.toUtc().toIso8601String(),
      });
    }
  }
}
