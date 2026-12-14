import 'package:souk_live/features/live_requests/domain/live_request.dart';

/// Merges incoming requests into the queue by id (idempotent, rule FE-15).
/// A request that comes back from a re-sync replaces the local copy, so the
/// server stays the source of truth after a reconnect.
List<LiveRequest> mergeRequests(
  List<LiveRequest> current,
  Iterable<LiveRequest> incoming,
) {
  final byId = {for (final r in current) r.id: r};
  for (final r in incoming) {
    byId[r.id] = r;
  }
  final merged = byId.values.toList()
    ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  return merged;
}

/// Requests the seller still has to confirm after the live (rule FE-21).
List<LiveRequest> heldRequests(List<LiveRequest> queue) =>
    queue.where((r) => r.status == LiveRequestStatus.held).toList();
