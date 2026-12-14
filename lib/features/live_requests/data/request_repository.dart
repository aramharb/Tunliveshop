import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/live_requests/domain/live_request.dart';

/// Buyer requests during a live. Real implementation: Edge Functions
/// `live-request` and `request-decide` + Postgres (Milestone 4).
abstract interface class RequestRepository {
  /// Idempotent: sending the same request id twice stores it once (FE-15).
  Future<Result<void>> submit(LiveRequest request);

  /// Only the live's seller may decide (checked by the backend).
  Future<Result<void>> decide({
    required String requestId,
    required String sellerId,
    required LiveRequestStatus status,
  });

  Stream<List<LiveRequest>> watchForLive(String liveId);

  /// Held requests across all of a seller's lives, to confirm after the live.
  Stream<List<LiveRequest>> watchHeldForSeller(String sellerId);
}
