import 'package:freezed_annotation/freezed_annotation.dart';

part 'live_request.freezed.dart';
part 'live_request.g.dart';

/// pending: just arrived. held: seller confirms it after the live.
enum LiveRequestStatus { pending, held, accepted, rejected }

/// A buyer's request for an item during a live.
/// [id] is a client-generated UUID so retries never duplicate it (FE-15).
@freezed
abstract class LiveRequest with _$LiveRequest {
  const factory LiveRequest({
    required String id,
    required String liveId,
    required String buyerId,
    required String itemId,
    required LiveRequestStatus status,
    required DateTime createdAt,
    String? note,
  }) = _LiveRequest;

  factory LiveRequest.fromJson(Map<String, dynamic> json) =>
      _$LiveRequestFromJson(json);
}
