import 'package:souk_live/core/page.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/seller_items/domain/item_check.dart';

/// Lives, the pre-live item check and pinning.
/// Real implementation: Supabase tables + Edge Functions (Milestone 4).
abstract interface class LiveRepository {
  /// Server-side filter and search, paginated (FE-22).
  Future<Result<PageResult<LiveSession>>> search(LiveFilter filter);

  Stream<LiveSession?> watchLive(String liveId);

  Stream<List<LiveSession>> watchSellerLives(String sellerId);

  Future<Result<LiveSession>> createLive({
    required String sellerId,
    required String title,
    required String category,
  });

  Stream<List<ItemCheck>> watchChecks(String liveId);

  Future<Result<void>> saveCheck(ItemCheck check);

  /// Refused with [RuleCode.noCheckedItem] unless one item is fully checked.
  Future<Result<void>> startLive(String liveId);

  Future<Result<void>> endLive(String liveId);

  /// Refused with [RuleCode.itemNotChecked] for an unchecked item (FE-20).
  Future<Result<void>> pinItem({
    required String liveId,
    required String itemId,
  });

  Stream<String?> watchPinnedItem(String liveId);
}
