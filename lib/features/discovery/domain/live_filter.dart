import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

part 'live_filter.freezed.dart';
part 'live_filter.g.dart';

enum LiveSort { viewers, newest }

/// Star thresholds offered in the filter sheet.
const List<double> ratingSteps = [3, 4, 4.5];

/// How many of the sheet's filters are set, for the badge on its button.
int activeSheetFilters(LiveFilter f) =>
    f.tags.length +
    [
      f.governorate,
      f.minRating,
      f.format,
      f.minPriceMillimes,
      f.maxPriceMillimes,
    ].where((v) => v != null).length;

/// Whether something is searched or filtered: matching products show above
/// the lives, and the search can be saved.
bool hasSearch(LiveFilter f) =>
    f.query.trim().isNotEmpty ||
    f.category != null ||
    activeSheetFilters(f) > 0;

/// Buyer's discovery filter, sent to the server as query params (FE-22).
@freezed
abstract class LiveFilter with _$LiveFilter {
  const factory LiveFilter({
    @Default('') String query,
    String? category,

    /// Ticked tags: one of each tag group is enough (`tagFilterGroups`).
    @Default(<String>[]) List<String> tags,
    int? minPriceMillimes,
    int? maxPriceMillimes,
    LiveStatus? status,
    String? sellerId,

    /// The seller's shop is in this governorate (P3-02).
    Governorate? governorate,

    /// The seller's average stars are at least this (P3-02).
    double? minRating,

    /// The live shows at least one product sold this way: Buy Now or
    /// auction (P3-02).
    SellingMethod? format,
    @Default(LiveSort.viewers) LiveSort sort,
    @Default(1) int page,
  }) = _LiveFilter;

  factory LiveFilter.fromJson(Map<String, dynamic> json) =>
      _$LiveFilterFromJson(json);
}
