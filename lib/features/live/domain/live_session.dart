import 'package:freezed_annotation/freezed_annotation.dart';

part 'live_session.freezed.dart';
part 'live_session.g.dart';

enum LiveStatus { scheduled, live, ended }

/// A seller's live stream as listed in discovery.
@freezed
abstract class LiveSession with _$LiveSession {
  const factory LiveSession({
    required String id,
    required String sellerId,
    required String title,
    required String category,
    required LiveStatus status,
    @Default(0) int viewerCount,
    String? thumbnailUrl,
    DateTime? scheduledAt,
  }) = _LiveSession;

  factory LiveSession.fromJson(Map<String, dynamic> json) =>
      _$LiveSessionFromJson(json);
}
