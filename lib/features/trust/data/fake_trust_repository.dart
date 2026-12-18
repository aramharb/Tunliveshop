import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/trust/data/trust_repository.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/trust/domain/account_freeze.dart';
import 'package:souk_live/features/trust/domain/trust.dart';

/// `buyer_level()` over the fake backend.
TrustLevel fakeTrustLevel(FakeBackend db, String userId) {
  final orders = db.orders.values.where((o) => o.buyerId == userId).toList();
  final ids = {for (final o in orders) o.id};
  return trustLevel(
    buyerHistory(
      orders: orders,
      events: db.orderEvents.where((e) => ids.contains(e.orderId)),
      now: db.clock(),
      settings: db.trustSettings,
    ),
    restriction: db.restrictions[userId],
    now: db.clock(),
  );
}

int fakeOpenReservations(FakeBackend db, String userId) => openReservations(
  userId,
  purchases: db.purchases.values,
  orders: db.orders.values,
);

/// `is_frozen()`: the account was reported as hacked and the owner has not
/// checked it yet.
bool fakeIsFrozen(FakeBackend db, String userId) =>
    db.accountFreezes[userId]?.isFrozen ?? false;

/// The freeze triggers: refuses anything by, or on the orders of, a frozen
/// account.
RuleCode? fakeFrozenRefusal(FakeBackend db, Iterable<String> userIds) =>
    userIds.any((id) => fakeIsFrozen(db, id)) ? RuleCode.accountFrozen : null;

/// `check_reservation()`, run before every fake Buy now, bid and accepted
/// offer.
RuleCode? fakeReservationRefusal(FakeBackend db, String userId) =>
    fakeFrozenRefusal(db, [userId]) ??
    checkReservation(
      fakeTrustLevel(db, userId),
      fakeOpenReservations(db, userId),
      db.trustSettings,
    );

/// Mock-mode trust with the rules of `my_trust()` and the appeal trigger.
class FakeTrustRepository implements TrustRepository {
  FakeTrustRepository(this._db);

  final FakeBackend _db;

  @override
  Stream<MyTrust> watchMyTrust(String userId) => _db.watch(() {
    final level = fakeTrustLevel(_db, userId);
    final restriction = _db.restrictions[userId];
    final now = _db.clock();
    final mine = _db.appeals.where((a) => a.userId == userId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return MyTrust(
      level: level,
      openReservations: fakeOpenReservations(_db, userId),
      reservationLimit: reservationLimit(level, _db.trustSettings),
      restrictedUntil:
          restriction != null &&
              restriction.kind != RestrictionKind.none &&
              (restriction.until?.isAfter(now) ?? false)
          ? restriction.until
          : null,
      appealStatus: mine.isEmpty ? null : mine.first.status,
    );
  });

  @override
  Future<Result<RestrictionAppeal>> appeal({
    required String userId,
    required String message,
  }) async {
    await _db.delay();
    final level = fakeTrustLevel(_db, userId);
    if (level != TrustLevel.restricted && level != TrustLevel.blocked) {
      return const Err(RuleFailure(RuleCode.invalidAppeal));
    }
    if (_db.appeals.any(
      (a) => a.userId == userId && a.status == AppealStatus.open,
    )) {
      return const Err(RuleFailure(RuleCode.appealOpen));
    }
    if (!isValidAppeal(message)) {
      return const Err(RuleFailure(RuleCode.invalidAppeal));
    }
    final appeal = RestrictionAppeal(
      id: 'appeal-${_db.appeals.length + 1}',
      userId: userId,
      message: message.trim(),
      status: AppealStatus.open,
      createdAt: _db.clock(),
    );
    _db.appeals.add(appeal);
    _db.notify();
    return Ok(appeal);
  }

  @override
  Stream<AccountFreeze?> watchMyFreeze(String userId) =>
      _db.watch(() => _db.accountFreezes[userId]);

  @override
  Future<Result<AccountFreeze>> reportHacked({
    required String userId,
    String note = '',
  }) async {
    await _db.delay();
    if (!isValidHackNote(note)) {
      return const Err(RuleFailure(RuleCode.invalidRequest));
    }
    final existing = _db.accountFreezes[userId];
    if (existing != null && existing.isFrozen) return Ok(existing);
    final trimmed = note.trim();
    final freeze = AccountFreeze(
      userId: userId,
      status: FreezeStatus.frozen,
      note: trimmed.isEmpty ? null : trimmed,
      reportedAt: _db.clock(),
    );
    _db.accountFreezes[userId] = freeze;
    // Lives on air stop at once, so nobody keeps selling in this name.
    for (final live in _db.lives.values.toList()) {
      if (live.sellerId != userId || live.status != LiveStatus.live) continue;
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
    _db.notify();
    return Ok(freeze);
  }

  /// The owner's check, done by hand in SQL (`release_account_freeze()`);
  /// here for tests and the mock.
  void release(String userId) {
    final freeze = _db.accountFreezes[userId];
    if (freeze == null || !freeze.isFrozen) return;
    _db.accountFreezes[userId] = AccountFreeze(
      userId: userId,
      status: FreezeStatus.released,
      note: freeze.note,
      reportedAt: freeze.reportedAt,
      reviewedAt: _db.clock(),
    );
    _db.notify();
  }
}
