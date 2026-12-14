import 'dart:async';
import 'dart:math';

import 'package:uuid/uuid.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/fake/fake_seed.dart';
import 'package:souk_live/features/live_requests/data/request_repository.dart';
import 'package:souk_live/features/live_requests/domain/live_request.dart';

/// Mock mode only: fake buyers send "N7eb nechri" requests during the
/// seller's live, so the request queue can be tried without real buyers.
///
/// About one tick in four resends the previous request with the same id,
/// like a phone retrying on a bad network; the queue must show it once.
class FakeBuyerSimulator {
  FakeBuyerSimulator({
    required this._db,
    required this._requests,
    required this.liveId,
    Random? random,
    this.interval = const Duration(seconds: 5),
    this._uuid = const Uuid(),
  }) : _random = random ?? Random();

  final FakeBackend _db;
  final RequestRepository _requests;
  final Random _random;
  final Uuid _uuid;
  final String liveId;
  final Duration interval;

  Timer? _timer;
  LiveRequest? _last;

  void start() {
    _timer ??= Timer.periodic(interval, (_) => unawaited(tick()));
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Sends one request, or resends the last one. Public for tests.
  Future<void> tick() async {
    final last = _last;
    if (last != null && _random.nextInt(4) == 0) {
      await _requests.submit(last);
      return;
    }
    final itemId = _pickItem();
    if (itemId == null) return;
    final buyers = FakeIds.simulatedBuyers;
    final request = LiveRequest(
      id: _uuid.v4(),
      liveId: liveId,
      buyerId: buyers[_random.nextInt(buyers.length)],
      itemId: itemId,
      status: LiveRequestStatus.pending,
      createdAt: _db.clock(),
    );
    _last = request;
    await _requests.submit(request);
  }

  /// The pinned item most of the time, otherwise any fully checked item.
  String? _pickItem() {
    final pinned = _db.pinned[liveId];
    if (pinned != null && _random.nextInt(3) > 0) return pinned;
    final checked = (_db.checks[liveId]?.values ?? const [])
        .where((c) => c.isComplete)
        .map((c) => c.itemId)
        .toList();
    if (checked.isEmpty) return pinned;
    return checked[_random.nextInt(checked.length)];
  }
}
