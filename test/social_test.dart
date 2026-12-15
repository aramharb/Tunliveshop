import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/data/fake_live_repository.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/features/social/data/fake_social_repository.dart';
import 'package:souk_live/features/social/domain/social.dart';

import 'profile_test.dart' show failsWith;

/// P3-01: follows, bookmarks, saved searches and share links.
void main() {
  late FakeBackend db;
  late FakeSocialRepository repo;
  final now = DateTime(2026, 12, 17, 20);

  setUp(() {
    db = FakeBackend(latency: Duration.zero, clock: () => now);
    repo = FakeSocialRepository(db);
  });
  tearDown(() => db.dispose());

  test('the following feed: on air by viewers, coming up by date', () {
    LiveSession live(
      String id,
      String seller,
      LiveStatus s, {
      int v = 0,
      int? inDays,
    }) => LiveSession(
      id: id,
      sellerId: seller,
      title: id,
      category: 'x',
      status: s,
      viewerCount: v,
      scheduledAt: inDays == null ? null : now.add(Duration(days: inDays)),
    );
    final feed = followingFeed(
      [
        live('a', 's1', LiveStatus.live, v: 3),
        live('b', 's2', LiveStatus.live, v: 9),
        live('c', 's1', LiveStatus.scheduled, inDays: 2),
        live('d', 's2', LiveStatus.scheduled, inDays: 1),
        live('e', 's3', LiveStatus.live, v: 99),
        live('f', 's1', LiveStatus.ended),
      ],
      {'s1', 's2'},
    );
    expect(feed.now.map((l) => l.id), ['b', 'a']);
    expect(feed.upcoming.map((l) => l.id), ['d', 'c']);
  });

  test('names and links', () {
    expect(checkSearchName('  jackets '), 'jackets');
    expect(checkSearchName(' '), isNull);
    expect(checkSearchName('x' * 61), isNull);
    expect(
      defaultSearchName(
        const LiveFilter(query: ' sbadri ', category: 'shoes'),
        category: (c) => c.toUpperCase(),
      ),
      'sbadri · SHOES',
    );
    expect(shopLink('https://a.tn', 's2'), 'https://a.tn/shop/s2');
    expect(liveLink('https://a.tn', 'l1'), 'https://a.tn/live/l1');
  });

  test('only a shop can be followed; the count follows', () async {
    expect(
      await repo.setFollow(userId: 'b1', sellerId: 'b2', follow: true),
      failsWith(RuleCode.notFound),
    );
    expect(
      await repo.setFollow(userId: 's2', sellerId: 's2', follow: true),
      failsWith(RuleCode.notFound),
    );
    await repo.setFollow(userId: 'b1', sellerId: 's2', follow: true);
    await repo.setFollow(userId: 'b2', sellerId: 's2', follow: true);
    expect(await repo.watchFollowerCount('s2').first, 2);
    await repo.setFollow(userId: 'b2', sellerId: 's2', follow: false);
    expect(await repo.watchFollowerCount('s2').first, 1);
    expect((await repo.watchFollowedLives('b1').first).map((l) => l.id), [
      'l1',
    ]);
  });

  test('followers hear when a followed seller goes live', () async {
    await repo.setFollow(userId: 'b1', sellerId: 's4', follow: true);
    await FakeLiveRepository(db).startLive('l3');
    final n = db.notifications.single;
    expect((n.userId, n.kind), ('b1', NotificationKind.followedLive));
    expect(n.data['live_id'], 'l3');
  });

  test('a bookmark is one product or one live, kept once', () async {
    expect(
      await repo.setBookmark(userId: 'b1', on: true),
      failsWith(RuleCode.invalidRequest),
    );
    expect(
      await repo.setBookmark(userId: 'b1', on: true, itemId: 'nope'),
      failsWith(RuleCode.notFound),
    );
    await repo.setBookmark(userId: 'b1', on: true, itemId: 's2-2');
    await repo.setBookmark(userId: 'b1', on: true, itemId: 's2-2');
    await repo.setBookmark(userId: 'b1', on: true, liveId: 'l3');
    expect(await repo.watchBookmarks('b1').first, hasLength(2));
    await repo.setBookmark(userId: 'b1', on: false, itemId: 's2-2');
    expect((await repo.watchBookmarks('b1').first).single.liveId, 'l3');
  });

  test('saved searches: named, idempotent, at most 20', () async {
    const f = LiveFilter(query: 'sbadri', page: 3);
    expect(
      await repo.saveSearch(id: 'x', userId: 'b1', name: ' ', filter: f),
      failsWith(RuleCode.invalidRequest),
    );
    final first = await repo.saveSearch(
      id: 'q0',
      userId: 'b1',
      name: 'Sbadri',
      filter: f,
    );
    expect((first as Ok<SavedSearch>).value.filter.page, 1);
    await repo.saveSearch(id: 'q0', userId: 'b1', name: 'Other', filter: f);
    for (var i = 1; i < maxSavedSearches; i++) {
      await repo.saveSearch(id: 'q$i', userId: 'b1', name: 'n$i', filter: f);
    }
    expect(
      await repo.saveSearch(id: 'q99', userId: 'b1', name: 'more', filter: f),
      failsWith(RuleCode.limitReached),
    );
    await repo.deleteSavedSearch('q0');
    expect(await repo.watchSavedSearches('b1').first, hasLength(19));
  });
}
