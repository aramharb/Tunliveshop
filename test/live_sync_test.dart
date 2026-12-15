import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/chat/domain/chat_message.dart';
import 'package:souk_live/features/live/data/fake_live_stream_service.dart';
import 'package:souk_live/features/live/data/fake_live_sync.dart';
import 'package:souk_live/features/live/data/live_sync_engine.dart';
import 'package:souk_live/features/live/domain/live_connection_state.dart';
import 'package:souk_live/features/live/domain/live_sync.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 15, 22);
  DateTime at(int s) => t0.add(Duration(seconds: s));
  LiveState base() => LiveState(liveId: 'l1', asOf: t0);

  group('applying events', () {
    test('a newer value wins; an old or repeated event changes nothing', () {
      var s = base();
      s = applyLiveEvent(s, LiveEvent.viewers(at: at(2), count: 10));
      s = applyLiveEvent(s, LiveEvent.viewers(at: at(1), count: 3));
      expect(s.viewerCount, 10);
      s = applyLiveEvent(s, LiveEvent.viewers(at: at(2), count: 10));
      expect(s.viewerCount, 10);
      // Older than the snapshot itself: ignored.
      final old = applyLiveEvent(
        base(),
        LiveEvent.pinned(
          at: t0.subtract(const Duration(seconds: 1)),
          itemId: 'x',
        ),
      );
      expect(old.pinnedItemId, isNull);
    });

    test('each product keeps its own time', () {
      var s = base();
      s = applyLiveEvent(
        s,
        LiveEvent.item(at: at(5), itemId: 'a', priceMillimes: 1000, stock: 2),
      );
      s = applyLiveEvent(
        s,
        LiveEvent.item(at: at(3), itemId: 'b', priceMillimes: 500, stock: 1),
      );
      s = applyLiveEvent(
        s,
        LiveEvent.item(at: at(4), itemId: 'a', priceMillimes: 1, stock: 9),
      );
      expect(s.items['a'], const ItemTick(priceMillimes: 1000, stock: 2));
      expect(s.items['b'], const ItemTick(priceMillimes: 500, stock: 1));
    });

    test('chat lines merge by id; a late event about an older auction is '
        'ignored', () {
      final line = ChatMessage(
        id: 'm1',
        liveId: 'l1',
        authorId: 'b1',
        authorName: 'Yassine',
        kind: ChatKind.comment,
        body: 'salem',
        createdAt: at(1),
      );
      var s = base();
      s = applyLiveEvent(s, LiveEvent.chat(at: at(1), message: line));
      s = applyLiveEvent(s, LiveEvent.chat(at: at(1), message: line));
      expect(s.chat, hasLength(1));

      Auction auction(String id, int start) => Auction(
        id: id,
        liveId: 'l1',
        itemId: 'i',
        sellerId: 's',
        startPriceMillimes: 1000,
        minIncrementMillimes: 100,
        mode: AuctionMode.standard,
        startedAt: at(start),
        endsAt: at(start + 30),
      );
      s = applyLiveEvent(
        s,
        LiveEvent.auction(at: at(50), auction: auction('new', 40)),
      );
      s = applyLiveEvent(
        s,
        LiveEvent.auction(at: at(60), auction: auction('old', 10)),
      );
      expect(s.auction?.id, 'new');
    });
  });

  test('every event goes through the data channel codec unchanged', () {
    final events = [
      LiveEvent.pinned(at: at(1), itemId: 's2-1'),
      LiveEvent.pinned(at: at(1)),
      LiveEvent.item(at: at(2), itemId: 'i', priceMillimes: 1500, stock: 3),
      LiveEvent.auction(
        at: at(3),
        auction: Auction(
          id: 'a',
          liveId: 'l1',
          itemId: 'i',
          sellerId: 's',
          startPriceMillimes: 1000,
          minIncrementMillimes: 100,
          mode: AuctionMode.suddenDeath,
          startedAt: at(0),
          endsAt: at(30),
          highestBidMillimes: 1200,
          highestBidderId: 'b1',
          bidderCount: 2,
        ),
      ),
      LiveEvent.viewers(at: at(4), count: 77),
      LiveEvent.chat(
        at: at(5),
        message: ChatMessage(
          id: 'm',
          liveId: 'l1',
          authorId: 'b1',
          authorName: 'Yassine',
          kind: ChatKind.purchase,
          itemId: 'i',
          itemCode: 24,
          createdAt: at(5),
        ),
      ),
      LiveEvent.reaction(at: at(6), reaction: Reaction.fire),
    ];
    for (final e in events) {
      final back = LiveEventCodec.decode(
        LiveEventCodec.topicOf(e),
        LiveEventCodec.encode(e),
      );
      expect(back, e);
    }
    expect(LiveEventCodec.decode('unknown', '{}'.codeUnits), isNull);
    expect(
      LiveEventCodec.decode(LiveEventCodec.viewers, 'nope'.codeUnits),
      isNull,
    );
  });

  test('reads the snapshot the SQL function returns', () {
    final json = jsonDecode(
      File('test/fixtures/live_snapshot.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final s = LiveEventCodec.snapshotFromJson(json);
    expect(s.viewerCount, 42);
    expect(s.items['00000000-0000-0000-0000-00000000caa1']!.stock, 1);
    expect(s.auction!.mode, AuctionMode.suddenDeath);
    expect(s.auction!.status, AuctionStatus.running);
    expect(s.pinnedItemId, s.auction!.itemId);
    expect(s.purchases.values.single.status, PurchaseStatus.reserved);
    expect(s.chat.single.kind, ChatKind.purchase);
    expect(s.chat.single.authorName, 'Mariem');
  });

  group('resync', () {
    late DateTime now;
    late FakeBackend db;
    late FakeLiveStreamService service;
    late LiveSync sync;
    late FakeLiveEventFeed feed;

    setUp(() async {
      now = DateTime(2026, 12, 15, 22);
      db = FakeBackend(latency: Duration.zero, clock: () => now);
      service = FakeLiveStreamService(
        connectDelay: Duration.zero,
        useCamera: false,
      );
      sync = LiveSync(liveId: 'l1', source: FakeLiveSnapshotSource(db));
      service
        ..events.listen(sync.onEvent)
        ..states.listen(sync.onConnection);
      feed = FakeLiveEventFeed(db: db, liveId: 'l1', service: service)..start();
      await service.join(url: 'mock', token: 'mock', asSeller: false);
      await sync.resync();
      // Let the feed take its first look.
      db.notify();
      await pumpEventQueue();
    });
    tearDown(() async {
      await feed.stop();
      await sync.dispose();
      await service.dispose();
      await db.dispose();
    });

    void tick() => now = now.add(const Duration(seconds: 1));

    test('events keep the state in step while connected', () async {
      tick();
      db.addLive(db.lives['l1']!.copyWith(viewerCount: 150));
      await pumpEventQueue();
      expect(sync.current!.viewerCount, 150);
    });

    test(
      'after a dropped connection the resync restores what was missed',
      () async {
        service.simulate(state: const LiveReconnecting());
        await pumpEventQueue();
        expect(sync.current!.stale, isTrue);

        // While offline: viewers change, the seller pins another product and
        // someone buys it. None of these events reach the phone.
        tick();
        db
          ..pinned['l1'] = 's2-2'
          ..addLive(db.lives['l1']!.copyWith(viewerCount: 300));
        await FakePurchaseRepository(
          db,
        ).buyNow(purchaseId: 'p1', liveId: 'l1', itemId: 's2-2', buyerId: 'b3');
        await pumpEventQueue();
        expect(sync.current!.viewerCount, 128);
        expect(sync.current!.pinnedItemId, 's2-1');

        service.simulate(state: const LiveOnAir());
        await pumpEventQueue();
        final s = sync.current!;
        expect(s.stale, isFalse);
        expect(s.viewerCount, 300);
        expect(s.pinnedItemId, 's2-2');
        expect(s.purchases.keys, contains('p1'));
        expect(s.items['s2-2']!.stock, db.items['s2-2']!.stock);
        expect(s.chat.map((m) => m.kind), contains(ChatKind.purchase));
        // The phone now matches the server.
        final server = await FakeLiveSnapshotSource(db).fetch('l1');
        expect(diffLiveState(s, server), isEmpty);
      },
    );

    test('events that arrive during the snapshot are applied on top', () async {
      final slow = _SlowSource(FakeLiveSnapshotSource(db));
      final s2 = LiveSync(liveId: 'l1', source: slow);
      addTearDown(s2.dispose);
      final pending = s2.resync();
      tick();
      s2.onEvent(LiveEvent.viewers(at: now, count: 999));
      slow.release();
      await pending;
      expect(s2.current!.viewerCount, 999);
    });
  });
}

class _SlowSource implements LiveSnapshotSource {
  _SlowSource(this._inner);

  final LiveSnapshotSource _inner;
  final _gate = Completer<void>();

  void release() => _gate.complete();

  @override
  Future<LiveState> fetch(String liveId) async {
    final s = await _inner.fetch(liveId);
    await _gate.future;
    return s;
  }
}
