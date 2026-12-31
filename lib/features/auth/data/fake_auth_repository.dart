import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/fake/fake_seed.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/auth/data/auth_repository.dart';
import 'package:souk_live/features/auth/domain/app_user.dart';

/// Mock-mode accounts: the dev login picks the seeded buyer or seller.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this._db);

  final FakeBackend _db;

  @override
  AppUser? get currentUser => _db.users[_db.currentUserId];

  @override
  Stream<AppUser?> watchUser() => _db.watch(() => currentUser);

  @override
  Future<Result<AppUser>> signInDev({required bool asSeller}) =>
      _signIn(asSeller ? FakeIds.devSeller : FakeIds.devBuyer);

  @override
  Future<Result<AppUser>> signInDevAdmin() => _signIn(FakeIds.devAdmin);

  Future<Result<AppUser>> _signIn(String id) async {
    await _db.delay();
    final user = _db.users[id];
    if (user == null) return const Err(RuleFailure(RuleCode.notFound));
    _db
      ..currentUserId = id
      ..notify();
    return Ok(user);
  }

  @override
  Future<Result<void>> signOutOtherDevices() async {
    await _db.delay();
    final id = _db.currentUserId;
    if (id == null) return const Err(RuleFailure(RuleCode.notFound));
    _db
      ..otherDevicesSignedOutAt[id] = _db.clock()
      ..notify();
    return const Ok(null);
  }

  @override
  Future<void> signOut() async {
    _db
      ..currentUserId = null
      ..notify();
  }
}
