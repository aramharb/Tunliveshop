import 'package:freezed_annotation/freezed_annotation.dart';

part 'live_session.freezed.dart';
part 'live_session.g.dart';

/// Cancelled lives are kept for the seller's history and hidden elsewhere.
enum LiveStatus { scheduled, live, ended, cancelled }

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

    /// The highest [viewerCount] reached, kept by the server (P2-09).
    @Default(0) int peakViewerCount,
    String? thumbnailUrl,
    DateTime? scheduledAt,

    /// When the live went on air; drives the elapsed time (scope 2.6).
    DateTime? startedAt,

    /// When the seller ended it; starts the buyers' confirmation window.
    DateTime? endedAt,
    String? description,
    @Default(<String>[]) List<String> tags,

    /// Products to present, in presentation order (scope 2.4).
    @Default(<String>[]) List<String> productIds,

    /// Only buyers who already received an order may buy or bid (P3-10).
    @Default(false) bool verifiedBuyersOnly,

    /// When it ends, the next live is planned a week later (P4-07).
    @Default(false) bool repeatWeekly,

    /// The weekly live this one follows, if any.
    String? repeatOf,
  }) = _LiveSession;

  factory LiveSession.fromJson(Map<String, dynamic> json) =>
      _$LiveSessionFromJson(json);
}
