import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/fake/fake_seed.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/data/fake_live_repository.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live_requests/data/fake_buyer_simulator.dart';
import 'package:souk_live/features/live_requests/data/fake_request_repository.dart';
import 'package:souk_live/features/live_requests/domain/live_request.dart';
import 'package:souk_live/features/seller_items/domain/item_check.dart';

void main() {
  late FakeBackend db;
  late FakeLiveRepository lives;
  late FakeRequestRepository requests;

  setUp(() {
    db = FakeBackend(
      clock: () => DateTime.utc(2026, 12, 14, 12),
      latency: Duration.zero,
    );
    lives = FakeLiveRepository(db);
    requests = FakeRequestRepository(db);
  });

  tearDown(() => db.dispose());

  test('seed has 5 sellers, 20 articles and 3 lives', () {
    expect(db.users.values.where((u) => u.isSeller), hasLength(5));
    expect(db.items, hasLength(20));
    expect(db.lives, hasLength(3));
  });

  group('requests', () {
    LiveRequest request(String id) => LiveRequest(
      id: id,
      liveId: 'l1',
      buyerId: FakeIds.devBuyer,
      itemId: 's2-1',
      status: LiveRequestStatus.pending,
      createdAt: db.clock(),
    );

    test('sending the same request twice stores it once', () async {
      expect(await requests.submit(request('r1')), isA<Ok<void>>());
      expect(await requests.submit(request('r1')), isA<Ok<void>>());
      expect(db.requests, hasLength(1));
    });

    test(
      'held requests wait for the seller; accepting makes an order',
      () async {
        await requests.submit(request('r1'));
        await requests.decide(
          requestId: 'r1',
          sellerId: 's2',
          status: LiveRequestStatus.held,
        );
        expect(await requests.watchHeldForSeller('s2').first, [
          isA<LiveRequest>().having((r) => r.id, 'id', 'r1'),
        ]);
        await requests.decide(
          requestId: 'r1',
          sellerId: 's2',
          status: LiveRequestStatus.accepted,
        );
        expect(db.orders.single.priceMillimes, 120000);
        expect(await requests.watchHeldForSeller('s2').first, isEmpty);
      },
    );

    test('only the live seller can decide', () async {
      await requests.submit(request('r1'));
      final result = await requests.decide(
        requestId: 'r1',
        sellerId: 's1',
        status: LiveRequestStatus.accepted,
      );
      expect(
        result,
        isA<Err<void>>().having(
          (e) => (e.failure as RuleFailure).code,
          'code',
          RuleCode.notOwner,
        ),
      );
    });

    test('fake buyers resend ids but the queue never duplicates', () async {
      final simulator = FakeBuyerSimulator(
        db: db,
        requests: requests,
        liveId: 'l1',
        random: Random(7),
      );
      for (var i = 0; i < 40; i++) {
        await simulator.tick();
      }
      final queue = await requests.watchForLive('l1').first;
      expect(queue.map((r) => r.id).toSet(), hasLength(queue.length));
      // Some ticks were resends, so fewer requests than ticks.
      expect(queue.length, lessThan(40));
      expect(queue, isNotEmpty);
    });
  });

  group('going live', () {
    test('refused until one item is fully checked', () async {
      final created = await lives.createLive(
        sellerId: FakeIds.devSeller,
        title: 'Test',
        category: Categories.clothes,
      );
      final live = (created as Ok<LiveSession>).value;

      final refused = await lives.startLive(live.id);
      expect(
        (refused as Err<void>).failure,
        isA<RuleFailure>().having(
          (f) => f.code,
          'code',
          RuleCode.noCheckedItem,
        ),
      );

      await lives.saveCheck(
        ItemCheck(itemId: 's1-1', liveId: live.id, photoOk: true),
      );
      expect(await lives.startLive(live.id), isA<Err<void>>());

      await lives.saveCheck(
        ItemCheck(
          itemId: 's1-1',
          liveId: live.id,
          photoOk: true,
          priceOk: true,
          sizeOk: true,
          conditionOk: true,
          stockOk: true,
        ),
      );
      expect(await lives.startLive(live.id), isA<Ok<void>>());
      expect(db.lives[live.id]!.status, LiveStatus.live);

      // An unchecked item cannot be pinned.
      final pin = await lives.pinItem(liveId: live.id, itemId: 's1-2');
      expect(
        (pin as Err<void>).failure,
        isA<RuleFailure>().having(
          (f) => f.code,
          'code',
          RuleCode.itemNotChecked,
        ),
      );
      expect(
        await lives.pinItem(liveId: live.id, itemId: 's1-1'),
        isA<Ok<void>>(),
      );
    });
  });

  group('search', () {
    test('matches Arabizi spelling variants', () async {
      final result = await lives.search(const LiveFilter(query: 'sbadri'));
      expect((result as Ok).value.items.single.id, 'l1');

      final byItem = await lives.search(
        const LiveFilter(query: 'rouge a levre'),
      );
      expect((byItem as Ok).value.items.single.id, 'l2');
    });

    test('filters by category and puts lives on air first', () async {
      final all = await lives.search(const LiveFilter());
      final ids = (all as Ok).value.items.map((l) => l.id).toList();
      expect(ids, ['l1', 'l2', 'l3']);

      final tech = await lives.search(
        const LiveFilter(category: Categories.tech),
      );
      expect((tech as Ok).value.items.single.id, 'l3');
    });
  });
}
