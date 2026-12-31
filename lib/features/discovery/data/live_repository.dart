import 'package:souk_live/core/page.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/discovery/domain/ranking.dart';
import 'package:souk_live/features/discovery/domain/text_match.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

/// Lives and pinning.
/// Real implementation: Supabase tables + Edge Functions (Milestone 4).
abstract interface class LiveRepository {
  /// Server-side filter and search, paginated (FE-22). [labels] says which
  /// categories and tags the typed words name. Server: `search_lives`.
  Future<Result<PageResult<LiveSession>>> search(
    LiveFilter filter, {
    WordLabels labels = const {},
  });

  /// Products on sale that match the same [filter] (its status and sort are
  /// for lives only), newest first, 20 per page, sellers
  /// before the items of buyers (ADR 0022). Drafts, hidden, sold-out
  /// and live-only products are left out. Server: `search_products`.
  Future<Result<PageResult<SellerItem>>> searchProducts(
    LiveFilter filter, {
    WordLabels labels = const {},
  });

  Stream<LiveSession?> watchLive(String liveId);

  Stream<List<LiveSession>> watchSellerLives(String sellerId);

  /// Creates a live. A null [scheduledAt] means "now" (immediate live); a
  /// date schedules it. Checked with `validateLivePlan`.
  Future<Result<LiveSession>> createLive({
    required String sellerId,
    required String title,
    required String category,
    String? description,
    List<String> tags = const [],
    String? coverUrl,
    DateTime? scheduledAt,
    List<String> productIds = const [],
    bool repeatWeekly = false,
  });

  /// Edits, reorders the products of, or reschedules a live that has not
  /// started. Refused with [RuleCode.liveNotEditable] once it started.
  Future<Result<LiveSession>> updateLive({
    required String callerId,
    required LiveSession live,
  });

  /// Cancels a live that has not started.
  Future<Result<void>> cancelLive({
    required String callerId,
    required String liveId,
  });

  Future<Result<void>> startLive(String liveId);

  Future<Result<void>> endLive(String liveId);

  /// Refused with [RuleCode.notPinnable] when the product has no code, price
  /// or quantity (scope 18.2, FE-31).
  Future<Result<void>> pinItem({
    required String liveId,
    required String itemId,
  });

  /// Stops showing a product; buyers can still buy from the live shop.
  Future<Result<void>> unpinItem({required String liveId});

  /// Adds existing products to a scheduled or running live, at the end of
  /// the presentation order (scope 2.7, import during the live).
  Future<Result<LiveSession>> addProductsToLive({
    required String callerId,
    required String liveId,
    required List<String> itemIds,
  });

  Stream<String?> watchPinnedItem(String liveId);

  /// How many buyers bookmarked the live (scope 2.4). Null unless
  /// [callerId] is its seller. Server: `interested_count`.
  Stream<int?> watchInterestedCount({
    required String callerId,
    required String liveId,
  });

  /// Lives picked for [userId], best first (P3-03). Server:
  /// `recommended_lives`.
  Future<Result<List<Recommendation>>> recommended({
    required String userId,
    int limit = 20,
  });
}
