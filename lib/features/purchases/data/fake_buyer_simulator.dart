import 'dart:async';
import 'dart:math';

import 'package:uuid/uuid.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/fake/fake_seed.dart';
import 'package:souk_live/features/chat/domain/chat_message.dart';
import 'package:souk_live/features/purchases/data/purchase_repository.dart';

/// Mock mode only: fake buyers press Buy on the pinned product during the
/// seller's live, so Buy Now and the line of 3 can be tried without real
/// buyers.
///
/// About one tick in four resends the previous press with the same id, like a
/// phone retrying on a bad network; it must be stored once. Each tick also
/// moves the viewer count a little, and fake buyers sometimes comment or
/// react, so the chat can be tried too.
class FakeBuyerSimulator {
  FakeBuyerSimulator({
    required this._db,
    required this._purchases,
    required this.liveId,
    Random? random,
    this.interval = const Duration(seconds: 5),
    this._uuid = const Uuid(),
  }) : _random = random ?? Random();

  final FakeBackend _db;
  final PurchaseRepository _purchases;
  final Random _random;
  final Uuid _uuid;
  final String liveId;
  final Duration interval;

  Timer? _timer;
  ({String id, String itemId, String buyerId})? _last;

  void start() {
    _timer ??= Timer.periodic(interval, (_) => unawaited(tick()));
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Presses Buy once, or resends the last press. Public for tests.
  Future<void> tick() async {
    _driftViewers();
    _chatter();
    final last = _last;
    if (last != null && _random.nextInt(4) == 0) {
      await _buy(last);
      return;
    }
    final itemId = _db.pinned[liveId];
    if (itemId == null) return;
    final buyers = FakeIds.simulatedBuyers;
    final press = (
      id: _uuid.v4(),
      itemId: itemId,
      buyerId: buyers[_random.nextInt(buyers.length)],
    );
    _last = press;
    await _buy(press);
  }

  /// Viewers come and go: mostly more, sometimes fewer, never below 0.
  void _driftViewers() {
    final live = _db.lives[liveId];
    if (live == null) return;
    final viewers = max(0, live.viewerCount + _random.nextInt(5) - 1);
    _db.addLive(
      live.copyWith(
        viewerCount: viewers,
        peakViewerCount: max(live.peakViewerCount, viewers),
      ),
    );
  }

  static const List<String> _comments = [
    'fama taille M?',
    'prix svp',
    '9adech?',
    'warina eli ba3dou',
    'jaw 🔥',
    'ahla bik',
  ];

  /// One time in three a fake buyer comments, one time in two they react.
  void _chatter() {
    final live = _db.lives[liveId];
    if (live == null) return;
    final buyers = FakeIds.simulatedBuyers;
    if (_random.nextInt(3) == 0) {
      final id = _uuid.v4();
      final author = buyers[_random.nextInt(buyers.length)];
      _db.chat[id] = ChatMessage(
        id: id,
        liveId: liveId,
        authorId: author,
        authorName: _db.users[author]?.displayName ?? '',
        kind: ChatKind.comment,
        body: _comments[_random.nextInt(_comments.length)],
        createdAt: _db.clock(),
      );
    }
    if (_random.nextInt(2) == 0) {
      final total = (_db.reactions[liveId] ?? 0) + 1;
      final recent = [
        ...?_db.recentReactions[liveId],
        ReactionEvent(
          seq: total,
          reaction: Reaction.values[_random.nextInt(Reaction.values.length)],
        ),
      ];
      _db
        ..reactions[liveId] = total
        ..recentReactions[liveId] = recent.length <= recentReactionWindow
            ? recent
            : recent.sublist(recent.length - recentReactionWindow);
    }
    _db.notify();
  }

  Future<void> _buy(({String id, String itemId, String buyerId}) press) =>
      _purchases.buyNow(
        purchaseId: press.id,
        liveId: liveId,
        itemId: press.itemId,
        buyerId: press.buyerId,
      );
}
