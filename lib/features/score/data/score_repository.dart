import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/score/domain/score.dart';

/// Public points and money figures, and the buyer's report of a seller
/// (scope 18.7). Real implementation: Supabase, with the backend decision.
abstract interface class ScoreRepository {
  /// The figures shown on [userId]'s profile, to anyone.
  Stream<ProfileScore> watchProfileScore(String userId);

  /// Whether [reporterId] already has an open report on [sellerId].
  Stream<bool> watchHasOpenReport({
    required String reporterId,
    required String sellerId,
  });

  /// A buyer reports a seller. Refused with [RuleCode.alreadyReported] while
  /// an earlier report of theirs on that seller is open, and with
  /// [RuleCode.notOwner] when the reporter is the seller. [id] is made on the
  /// phone so a retry never reports twice.
  Future<Result<SellerReport>> reportSeller({
    required String id,
    required String reporterId,
    required String sellerId,
    required ReportReason reason,
    String? note,
  });
}
