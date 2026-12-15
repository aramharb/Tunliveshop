import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/data/fake_live_repository.dart';
import 'package:souk_live/features/live/domain/live_plan.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/social/domain/social.dart';

void main() {
  test('next weekly start is whole weeks later, in the future', () {
    final base = DateTime.utc(2026, 12, 1, 20);
    expect(
      nextWeeklyStart(base, DateTime.utc(2026, 12, 3, 10)),
      DateTime.utc(2026, 12, 8, 20),
    );
    expect(
      nextWeeklyStart(base, DateTime.utc(2026, 12, 16, 10)),
      DateTime.utc(2026, 12, 22, 20),
    );
    expect(
      nextWeeklyStart(base, DateTime.utc(2026, 11, 30)),
      DateTime.utc(2026, 12, 8, 20),
    );
  });

  test('a weekly live, once ended, plans the next week once', () async {
    var now = DateTime(2026, 12, 15, 20);
    final db = FakeBackend(latency: Duration.zero, clock: () => now);
    addTearDown(db.dispose);
    db.items['s1-2'] = db.items['s1-2']!.copyWith(stock: 0);
    db.items['s1-3'] = db.items['s1-3']!.copyWith(status: ItemStatus.inactive);
    final repo = FakeLiveRepository(db);
    final created = await repo.createLive(
      sellerId: 's1',
      title: 'Fripe el thlethe',
      category: 'women',
      tags: const ['fripe'],
      scheduledAt: now.add(const Duration(hours: 1)),
      productIds: const ['s1-4', 's1-2', 's1-3', 's1-1'],
      repeatWeekly: true,
    );
    final live = (created as Ok<LiveSession>).value;

    now = now.add(const Duration(hours: 1));
    await repo.startLive(live.id);
    now = now.add(const Duration(hours: 2));
    await repo.endLive(live.id);
    await repo.endLive(live.id);

    final next = db.lives.values.where((l) => l.repeatOf == live.id).toList();
    expect(next, hasLength(1));
    expect(next.single.status, LiveStatus.scheduled);
    expect(next.single.repeatWeekly, isTrue);
    expect(next.single.title, 'Fripe el thlethe');
    expect(next.single.tags, ['fripe']);
    expect(next.single.scheduledAt, DateTime(2026, 12, 22, 21));
    expect(next.single.productIds, ['s1-4', 's1-1']);
  });

  test('a one-off live plans nothing', () async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    final repo = FakeLiveRepository(db);
    final live = (await repo.createLive(
      sellerId: 's1',
      title: 'Once',
      category: 'women',
    ) as Ok<LiveSession>).value;
    await repo.startLive(live.id);
    await repo.endLive(live.id);
    expect(db.lives.values.where((l) => l.repeatOf == live.id), isEmpty);
  });

  test('only the seller sees how many buyers are interested', () async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    final repo = FakeLiveRepository(db);
    db.bookmarks
      ..add(Bookmark(userId: 'b1', liveId: 'l3', createdAt: DateTime(2026)))
      ..add(Bookmark(userId: 'b2', liveId: 'l3', createdAt: DateTime(2026)))
      ..add(Bookmark(userId: 'b1', itemId: 's1-1', createdAt: DateTime(2026)));
    expect(
      await repo.watchInterestedCount(callerId: 's4', liveId: 'l3').first,
      2,
    );
    expect(
      await repo.watchInterestedCount(callerId: 'b1', liveId: 'l3').first,
      isNull,
    );
  });
}
