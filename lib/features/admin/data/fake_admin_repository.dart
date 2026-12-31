import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/admin/data/admin_repository.dart';
import 'package:souk_live/features/admin/domain/admin.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/auth/domain/app_user.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/score/data/fake_score_repository.dart';
import 'package:souk_live/features/score/domain/score.dart';

/// Mock-mode admin (scope 18.7). Reads give nothing to anyone but an admin.
class FakeAdminRepository implements AdminRepository {
  FakeAdminRepository(this._db);

  final FakeBackend _db;

  bool _isAdmin(String id) => _db.users[id]?.isAdmin ?? false;

  /// The buyer or seller [id]; admins are not managed here.
  AppUser? _person(String id) => _isAdmin(id) ? null : _db.users[id];

  int _openReports(String sellerId) => _db.sellerReports.values
      .where((r) => r.sellerId == sellerId && r.status == ReportStatus.open)
      .length;

  @override
  Stream<List<AdminUserRow>> watchUsers({required String adminId}) =>
      _db.watch(() {
        if (!_isAdmin(adminId)) return const [];
        return [
          for (final user in _db.users.values)
            if (!user.isAdmin)
              AdminUserRow(
                user: user,
                score: fakeProfileScore(_db, user.id),
                openReports: _openReports(user.id),
              ),
        ];
      });

  @override
  Stream<AdminUserDetail?> watchUser({
    required String adminId,
    required String userId,
  }) => _db.watch(() {
    final user = _person(userId);
    if (!_isAdmin(adminId) || user == null) return null;
    syncFakeOrders(_db);
    Map<OrderStatus, int> byStatus(bool Function(Order) mine) {
      final counts = <OrderStatus, int>{};
      for (final o in _db.orders.values.where(mine)) {
        counts[o.status] = (counts[o.status] ?? 0) + 1;
      }
      return counts;
    }

    final reports =
        _db.sellerReports.values.where((r) => r.sellerId == userId).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return AdminUserDetail(
      user: user,
      score: fakeProfileScore(_db, userId),
      ordersAsBuyer: byStatus((o) => o.buyerId == userId),
      ordersAsSeller: byStatus((o) => o.sellerId == userId),
      openReports: _openReports(userId),
      totalReports: reports.length,
      reports: reports,
      ledger: fakeFullLedger(_db, userId),
    );
  });

  @override
  Future<Result<ScoreEntry>> assignPoints({
    required String adminId,
    required String userId,
    required int points,
    required String reason,
  }) async {
    await _db.delay();
    if (!_isAdmin(adminId)) return const Err(RuleFailure(RuleCode.notAdmin));
    if (_person(userId) == null) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    final why = validCancelReason(reason);
    if (why == null || points == 0 || points.abs() > maxAdminPoints) {
      return const Err(RuleFailure(RuleCode.invalidReason));
    }
    final entry = ScoreEntry(
      userId: userId,
      kind: ScoreKind.adminAdjustment,
      points: points,
      createdAt: _db.clock(),
      reason: why,
    );
    _db
      ..scoreAdjustments.add(entry)
      ..notify();
    return Ok(entry);
  }

  /// Null when [adminId] may close or reopen [sellerId].
  RuleCode? _sellerRefusal(String adminId, String sellerId) {
    if (!_isAdmin(adminId)) return RuleCode.notAdmin;
    return (_person(sellerId)?.isSeller ?? false) ? null : RuleCode.notFound;
  }

  @override
  Future<Result<void>> closeSeller({
    required String adminId,
    required String sellerId,
    required String reason,
  }) async {
    await _db.delay();
    if (_sellerRefusal(adminId, sellerId) case final code?) {
      return Err(RuleFailure(code));
    }
    final why = validCancelReason(reason);
    if (why == null) return const Err(RuleFailure(RuleCode.invalidReason));
    _db.closedSellers[sellerId] = why;
    // What is on air stops at once: no more buying, no auction to win.
    for (final live in _db.lives.values.toList()) {
      if (live.sellerId != sellerId || live.status != LiveStatus.live) continue;
      _db.pinned.remove(live.id);
      _db.addLive(
        live.copyWith(
          status: LiveStatus.ended,
          viewerCount: 0,
          endedAt: _db.clock(),
        ),
        notifyListeners: false,
      );
    }
    for (final a in _db.auctions.values.toList()) {
      if (a.sellerId == sellerId && a.status == AuctionStatus.running) {
        _db.auctions[a.id] = a.copyWith(status: AuctionStatus.unsold);
      }
    }
    _db.notify();
    return const Ok(null);
  }

  @override
  Future<Result<void>> reopenSeller({
    required String adminId,
    required String sellerId,
  }) async {
    await _db.delay();
    if (_sellerRefusal(adminId, sellerId) case final code?) {
      return Err(RuleFailure(code));
    }
    _db
      ..closedSellers.remove(sellerId)
      ..notify();
    return const Ok(null);
  }

  @override
  Future<Result<void>> closeReport({
    required String adminId,
    required String reportId,
  }) async {
    await _db.delay();
    if (!_isAdmin(adminId)) return const Err(RuleFailure(RuleCode.notAdmin));
    final report = _db.sellerReports[reportId];
    if (report == null) return const Err(RuleFailure(RuleCode.notFound));
    _db
      ..sellerReports[reportId] = report.copyWith(status: ReportStatus.closed)
      ..notify();
    return const Ok(null);
  }
}
