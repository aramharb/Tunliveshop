import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/seller_application/domain/seller_application.dart';

/// Applying to sell (P2-08). The real one uploads the ID photos to the
/// private seller-documents bucket, then calls the seller-application
/// function.
abstract interface class SellerApplicationRepository {
  /// The user's latest application, or null when they never applied.
  Stream<SellerApplication?> watchLatest(String userId);

  /// Fails with [RuleCode.alreadySeller], [RuleCode.applicationOpen] or
  /// [RuleCode.invalidRequest]. Retrying with the same [applicationId]
  /// returns the same application.
  Future<Result<SellerApplication>> submit({
    required String applicationId,
    required String userId,
    required ApplicationDraft draft,
  });
}
