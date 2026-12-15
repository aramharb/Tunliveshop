import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/seller_application/data/seller_application_repository.dart';
import 'package:souk_live/features/seller_application/domain/seller_application.dart';
import 'package:souk_live/features/shop/domain/shop.dart';

class FakeSellerApplicationRepository implements SellerApplicationRepository {
  FakeSellerApplicationRepository(this._db);

  final FakeBackend _db;

  @override
  Stream<SellerApplication?> watchLatest(String userId) => _db.watch(() {
    final mine =
        _db.sellerApplications.values.where((a) => a.userId == userId).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return mine.firstOrNull;
  });

  @override
  Future<Result<SellerApplication>> submit({
    required String applicationId,
    required String userId,
    required ApplicationDraft draft,
  }) async {
    await _db.delay();
    final existing = _db.sellerApplications[applicationId];
    if (existing != null) {
      return existing.userId == userId
          ? Ok(existing)
          : const Err(RuleFailure(RuleCode.notFound));
    }
    if (_db.users[userId]?.isSeller ?? false) {
      return const Err(RuleFailure(RuleCode.alreadySeller));
    }
    if (_db.sellerApplications.values.any(
      (a) => a.userId == userId && a.status == ApplicationStatus.pending,
    )) {
      return const Err(RuleFailure(RuleCode.applicationOpen));
    }
    final clean = checkApplication(draft);
    if (clean == null) return const Err(RuleFailure(RuleCode.invalidRequest));
    final app = SellerApplication(
      id: applicationId,
      userId: userId,
      shopName: clean.shopName,
      phone: clean.phone,
      governorate: clean.governorate,
      idFrontPath: clean.idFrontPath,
      idBackPath: clean.idBackPath,
      selfiePath: clean.selfiePath,
      businessKind: clean.businessKind,
      businessName: clean.businessName,
      registrationNumber: clean.registrationNumber,
      createdAt: _db.clock(),
    );
    _db.sellerApplications[app.id] = app;
    _db.notify();
    return Ok(app);
  }

  /// What the owner does by hand in the dashboard (review_seller_application),
  /// for tests and the mock app.
  Result<SellerApplication> review(
    String applicationId, {
    required bool approve,
    String? note,
  }) {
    final app = _db.sellerApplications[applicationId];
    if (app == null) return const Err(RuleFailure(RuleCode.notFound));
    final reason = note?.trim() ?? '';
    if (app.status != ApplicationStatus.pending ||
        (!approve && reason.isEmpty)) {
      return const Err(RuleFailure(RuleCode.invalidRequest));
    }
    final done = app.copyWith(
      status: approve ? ApplicationStatus.approved : ApplicationStatus.refused,
      ownerNote: reason.isEmpty ? null : reason,
      reviewedAt: _db.clock(),
    );
    _db
      ..sellerApplications[app.id] = done
      ..notifyUser(app.userId, NotificationKind.applicationReviewed, {
        'application_id': app.id,
        'status': done.status.name,
      });
    if (approve) {
      final user = _db.users[app.userId];
      if (user != null) _db.users[app.userId] = user.copyWith(isSeller: true);
      _db.shops.putIfAbsent(
        app.userId,
        () => Shop(
          sellerId: app.userId,
          name: app.shopName,
          contactPhone: app.phone,
          governorate: app.governorate,
        ),
      );
    }
    _db.notify();
    return Ok(done);
  }
}
