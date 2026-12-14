import 'package:uuid/uuid.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/page.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/text/arabizi.dart';
import 'package:souk_live/features/discovery/data/live_repository.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/seller_items/domain/item_check.dart';

/// Mock-mode lives. Applies the same rules the Edge Functions will enforce.
class FakeLiveRepository implements LiveRepository {
  FakeLiveRepository(this._db, {this._uuid = const Uuid()});

  final FakeBackend _db;
  final Uuid _uuid;

  static const int pageSize = 20;

  @override
  Future<Result<PageResult<LiveSession>>> search(LiveFilter filter) async {
    await _db.delay();
    final query = normalizeArabizi(filter.query);
    final matches = _db.lives.values.where((live) {
      if (live.status == LiveStatus.ended) return false;
      if (filter.status != null && live.status != filter.status) return false;
      if (filter.category != null && live.category != filter.category) {
        return false;
      }
      if (filter.sellerId != null && live.sellerId != filter.sellerId) {
        return false;
      }
      if (!_inPriceRange(live, filter)) return false;
      if (query.isEmpty) return true;
      final seller = _db.users[live.sellerId]?.displayName ?? '';
      final itemTitles = _db.items.values
          .where((i) => i.sellerId == live.sellerId)
          .map((i) => i.title);
      final haystack = normalizeArabizi(
        [live.title, live.category, seller, ...itemTitles].join(' '),
      );
      return haystack.contains(query);
    }).toList()..sort((a, b) => _compare(a, b, filter.sort));

    final start = (filter.page - 1) * pageSize;
    final pageItems = matches.skip(start).take(pageSize).toList();
    final hasMore = start + pageSize < matches.length;
    return Ok(
      PageResult(items: pageItems, nextPage: hasMore ? filter.page + 1 : null),
    );
  }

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
  Stream<List<LiveSession>> watchSellerLives(String sellerId) => _db.watch(
    () => _db.lives.values.where((l) => l.sellerId == sellerId).toList()
      ..sort((a, b) => _db.liveOrder[b.id]!.compareTo(_db.liveOrder[a.id]!)),
  );

  @override
  Future<Result<LiveSession>> createLive({
    required String sellerId,
    required String title,
    required String category,
  }) async {
    await _db.delay();
    final seller = _db.users[sellerId];
    if (seller == null || !seller.isSeller) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    final live = LiveSession(
      id: _uuid.v4(),
      sellerId: sellerId,
      title: title,
      category: category,
      status: LiveStatus.scheduled,
      scheduledAt: _db.clock(),
    );
    _db.addLive(live);
    return Ok(live);
  }

  @override
  Stream<List<ItemCheck>> watchChecks(String liveId) =>
      _db.watch(() => _db.checks[liveId]?.values.toList() ?? const []);

  @override
  Future<Result<void>> saveCheck(ItemCheck check) async {
    final live = _db.lives[check.liveId];
    final item = _db.items[check.itemId];
    if (live == null || item == null) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    if (item.sellerId != live.sellerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    (_db.checks[check.liveId] ??= {})[check.itemId] = check;
    // An item that is no longer fully checked cannot stay pinned.
    if (!check.isComplete && _db.pinned[check.liveId] == check.itemId) {
      _db.pinned.remove(check.liveId);
    }
    _db.notify();
    return const Ok(null);
  }

  @override
  Future<Result<void>> startLive(String liveId) async {
    await _db.delay();
    final live = _db.lives[liveId];
    if (live == null) return const Err(RuleFailure(RuleCode.notFound));
    final checks = _db.checks[liveId]?.values ?? const <ItemCheck>[];
    if (!canGoLive(checks)) {
      return const Err(RuleFailure(RuleCode.noCheckedItem));
    }
    _db.addLive(live.copyWith(status: LiveStatus.live));
    return const Ok(null);
  }

  @override
  Future<Result<void>> endLive(String liveId) async {
    await _db.delay();
    final live = _db.lives[liveId];
    if (live == null) return const Err(RuleFailure(RuleCode.notFound));
    _db.pinned.remove(liveId);
    _db.addLive(live.copyWith(status: LiveStatus.ended, viewerCount: 0));
    return const Ok(null);
  }

  @override
  Future<Result<void>> pinItem({
    required String liveId,
    required String itemId,
  }) async {
    final live = _db.lives[liveId];
    if (live == null) return const Err(RuleFailure(RuleCode.notFound));
    if (live.status != LiveStatus.live) {
      return const Err(RuleFailure(RuleCode.liveNotOn));
    }
    final checks = _db.checks[liveId]?.values ?? const <ItemCheck>[];
    if (!canPin(itemId, checks)) {
      return const Err(RuleFailure(RuleCode.itemNotChecked));
    }
    _db
      ..pinned[liveId] = itemId
      ..notify();
    return const Ok(null);
  }

  @override
  Stream<String?> watchPinnedItem(String liveId) =>
      _db.watch(() => _db.pinned[liveId]);
}
