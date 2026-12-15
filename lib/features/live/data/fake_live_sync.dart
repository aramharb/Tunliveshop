import 'dart:async';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/chat/data/fake_chat_repository.dart';
import 'package:souk_live/features/live/data/fake_live_stream_service.dart';
import 'package:souk_live/features/live/data/live_sync_engine.dart';
import 'package:souk_live/features/live/domain/live_sync.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

/// Mock mode: the snapshot the SQL function `live_snapshot()` returns.
class FakeLiveSnapshotSource implements LiveSnapshotSource {
  FakeLiveSnapshotSource(this._db);

  final FakeBackend _db;

  @override
  Future<LiveState> fetch(String liveId) async {
    await _db.delay();
    return read(liveId);
  }

  /// The snapshot, without the network delay.
  LiveState read(String liveId) {
    final live = _db.lives[liveId];
    final chat = FakeChatRepository(_db).read(liveId);
    final auctions =
        _db.auctions.values.where((a) => a.liveId == liveId).toList()
          ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
    final running = auctions.where((a) => a.status == AuctionStatus.running);
    return LiveState(
      liveId: liveId,
      asOf: _db.clock(),
      pinnedItemId: _db.pinned[liveId],
      items: {
        for (final i in _db.items.values)
          if (i.sellerId == live?.sellerId && i.status == ItemStatus.active)
            i.id: ItemTick(priceMillimes: i.priceMillimes, stock: i.stock),
      },
      auction: running.firstOrNull ?? auctions.lastOrNull,
      purchases: {
        for (final p in _db.purchases.values)
          if (p.liveId == liveId) p.id: p,
      },
      viewerCount: live?.viewerCount ?? 0,
      chat: chat.messages,
    );
  }
}

/// Mock mode plays the server: every change in the fake backend becomes
/// data channel events. Events sent while the phone is offline are lost, as
/// on a real network, which is what a resync must repair.
class FakeLiveEventFeed {
  FakeLiveEventFeed({
    required FakeBackend db,
    required this.liveId,
    required this._service,
  }) : _db = db,
       _source = FakeLiveSnapshotSource(db);

  final FakeBackend _db;
  final FakeLiveSnapshotSource _source;
  final FakeLiveStreamService _service;
  final String liveId;

  StreamSubscription<void>? _sub;
  LiveState? _last;
  Future<void> _queue = Future<void>.value();

  void start() {
    _sub ??= _db.watch(() => null).listen((_) {
      _queue = _queue.then((_) => _step());
    });
  }

  Future<void> _step() async {
    final next = _source.read(liveId);
    final last = _last;
    _last = next;
    if (last == null) return;
    diffLiveState(last, next).forEach(_service.deliver);
  }

  Future<void> stop() async => _sub?.cancel();
}
