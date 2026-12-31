import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/admin/domain/admin.dart';
import 'package:souk_live/features/score/domain/score.dart';

/// The admin screen's data (scope 18.7). Every write refuses with
/// [RuleCode.notAdmin] unless [adminId] is an admin. Real implementation:
/// Supabase, with the backend decision (`docs/architecture/09-open-decisions.md`).
abstract interface class AdminRepository {
  /// Every buyer and seller, with their figures.
  Stream<List<AdminUserRow>> watchUsers({required String adminId});

  /// One person's statistics and ledger; null when unknown or not an admin.
  Stream<AdminUserDetail?> watchUser({
    required String adminId,
    required String userId,
  });

  /// Gives or takes [points] (not zero, at most [maxAdminPoints] either way)
  /// with a [reason] of 3 to 300 characters ([RuleCode.invalidReason]).
  Future<Result<ScoreEntry>> assignPoints({
    required String adminId,
    required String userId,
    required int points,
    required String reason,
  });

  /// Closes a seller's profile with a reason. Sellers only.
  Future<Result<void>> closeSeller({
    required String adminId,
    required String sellerId,
    required String reason,
  });

  Future<Result<void>> reopenSeller({
    required String adminId,
    required String sellerId,
  });

  /// Marks a report as looked at.
  Future<Result<void>> closeReport({
    required String adminId,
    required String reportId,
  });
}
