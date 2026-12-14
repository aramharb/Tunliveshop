import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/features/live/domain/live_session.dart';

part 'live_filter.freezed.dart';
part 'live_filter.g.dart';

enum LiveSort { viewers, newest }

/// Buyer's discovery filter, sent to the server as query params (FE-22).
@freezed
abstract class LiveFilter with _$LiveFilter {
  const factory LiveFilter({
    @Default('') String query,
    String? category,
    int? minPriceMillimes,
    int? maxPriceMillimes,
    LiveStatus? status,
    String? sellerId,
    @Default(LiveSort.viewers) LiveSort sort,
    @Default(1) int page,
  }) = _LiveFilter;

  factory LiveFilter.fromJson(Map<String, dynamic> json) =>
      _$LiveFilterFromJson(json);
}
