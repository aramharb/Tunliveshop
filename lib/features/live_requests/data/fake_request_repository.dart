import 'package:uuid/uuid.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live_requests/data/request_repository.dart';
import 'package:souk_live/features/live_requests/domain/live_request.dart';
import 'package:souk_live/features/orders/domain/cod_order.dart';

/// Mock-mode requests, with the same rules as the `live-request` and
/// `request-decide` Edge Functions.
class FakeRequestRepository implements RequestRepository {
  FakeRequestRepository(this._db, {this._uuid = const Uuid()});

  final FakeBackend _db;
  final Uuid _uuid;

  @override
  Future<Result<void>> submit(LiveRequest request) async {
    await _db.delay();
    // Idempotent: a retry with the same id is accepted and changes nothing.
    if (_db.requests.containsKey(request.id)) return const Ok(null);
    final live = _db.lives[request.liveId];
    if (live == null) return const Err(RuleFailure(RuleCode.notFound));
    if (live.status != LiveStatus.live) {
      return const Err(RuleFailure(RuleCode.liveNotOn));
    }
    final item = _db.items[request.itemId];
    if (item == null || item.sellerId != live.sellerId) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    _db
      ..requests[request.id] = request.copyWith(
        status: LiveRequestStatus.pending,
      )
      ..notify();
    return const Ok(null);
  }

  @override
  Future<Result<void>> decide({
    required String requestId,
    required String sellerId,
    required LiveRequestStatus status,
  }) async {
    await _db.delay();
    final request = _db.requests[requestId];
    if (request == null) return const Err(RuleFailure(RuleCode.notFound));
    final live = _db.lives[request.liveId];
    if (live == null || live.sellerId != sellerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    final closed =
        request.status == LiveRequestStatus.accepted ||
        request.status == LiveRequestStatus.rejected;
    // Deciding twice is a no-op, like the request itself.
    if (closed || request.status == status) return const Ok(null);

    _db.requests[requestId] = request.copyWith(status: status);
    if (status == LiveRequestStatus.accepted) {
      final item = _db.items[request.itemId];
      _db.orders.add(
        CodOrder(
          id: _uuid.v4(),
          requestId: requestId,
          liveId: request.liveId,
          buyerId: request.buyerId,
          sellerId: sellerId,
          itemId: request.itemId,
          priceMillimes: item?.priceMillimes ?? 0,
          createdAt: _db.clock(),
        ),
      );
    }
    _db.notify();
    return const Ok(null);
  }

  @override
  Stream<List<LiveRequest>> watchForLive(String liveId) => _db.watch(
    () =>
        _db.requests.values.where((r) => r.liveId == liveId).toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
  );

  @override
  Stream<List<LiveRequest>> watchHeldForSeller(String sellerId) => _db.watch(
    () =>
        _db.requests.values
            .where(
              (r) =>
                  r.status == LiveRequestStatus.held &&
                  _db.lives[r.liveId]?.sellerId == sellerId,
            )
            .toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
  );
}
