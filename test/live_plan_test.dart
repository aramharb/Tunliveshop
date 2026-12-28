import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/data/fake_live_repository.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/live/domain/live_plan.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

import 'profile_test.dart' show failsWith;

void main() {
  final now = DateTime(2026, 12, 15, 10);
  late FakeBackend db;
  late FakeLiveRepository repo;
  setUp(() {
    db = FakeBackend(latency: Duration.zero, clock: () => now);
    repo = FakeLiveRepository(db);
  });
  tearDown(() => db.dispose());

  LiveSession created(Result<LiveSession> r) => (r as Ok<LiveSession>).value;

  test('schedules a live with ordered products, then reorders them', () async {
    final live = created(
      await repo.createLive(
        sellerId: 's1',
        title: ' Fripe el sebt ',
        category: Categories.clothes,
        tags: ['#Fripe', 'fripe', ' sbabet '],
        scheduledAt: now.add(const Duration(days: 1)),
        productIds: ['s1-2', 's1-1', 's1-2'],
      ),
    );
    expect(live.title, 'Fripe el sebt');
    expect(live.status, LiveStatus.scheduled);
    expect(live.productIds, ['s1-2', 's1-1']);
    expect(live.tags, ['fripe', 'sbabet']);

    final reordered = created(
      await repo.updateLive(
        callerId: 's1',
        live: live.copyWith(productIds: moveProduct(live.productIds, 1, 0)),
      ),
    );
    expect(reordered.productIds, ['s1-1', 's1-2']);
    expect(db.lives[live.id]!.productIds, ['s1-1', 's1-2']);
  });

  test('refuses a past date, a draft and another seller\'s product', () async {
    expect(
      await repo.createLive(
        sellerId: 's1',
        title: 'L',
        category: Categories.clothes,
        scheduledAt: now.subtract(const Duration(hours: 1)),
      ),
      failsWith(RuleCode.scheduleInPast),
    );
    db.items['s1-1'] = db.items['s1-1']!.copyWith(status: ItemStatus.draft);
    expect(
      await repo.createLive(
        sellerId: 's1',
        title: 'L',
        category: Categories.clothes,
        productIds: ['s1-1'],
      ),
      failsWith(RuleCode.invalidLive),
    );
    expect(
      await repo.createLive(
        sellerId: 's1',
        title: 'L',
        category: Categories.clothes,
        productIds: ['s2-1'],
      ),
      failsWith(RuleCode.notFound),
    );
  });

  test('reschedule and cancel only before the live starts', () async {
    final live = created(
      await repo.createLive(
        sellerId: 's1',
        title: 'L',
        category: Categories.clothes,
        scheduledAt: now.add(const Duration(hours: 2)),
      ),
    );
    final later = now.add(const Duration(days: 2));
    expect(
      created(
        await repo.updateLive(
          callerId: 's1',
          live: live.copyWith(scheduledAt: later),
        ),
      ).scheduledAt,
      later,
    );
    expect(
      await repo.cancelLive(callerId: 's2', liveId: live.id),
      failsWith(RuleCode.notOwner),
    );
    expect(
      await repo.cancelLive(callerId: 's1', liveId: live.id),
      isA<Ok<void>>(),
    );
    expect(db.lives[live.id]!.status, LiveStatus.cancelled);
    // Cancelled lives disappear from discovery and cannot start.
    final found = await repo.search(const LiveFilter(sellerId: 's1'));
    expect((found as Ok).value.items, isEmpty);
    expect(await repo.startLive(live.id), failsWith(RuleCode.liveNotEditable));
  });

  test('a live that started cannot be edited', () async {
    expect(
      await repo.updateLive(
        callerId: 's2',
        live: db.lives['l1']!.copyWith(title: 'X'),
      ),
      failsWith(RuleCode.liveNotEditable),
    );
  });
}
