import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The seller's last face mask choice, kept on the phone (scope 18.4).
abstract interface class FaceMaskStore {
  /// False the first time.
  Future<bool> read();

  Future<void> write({required bool on});
}

class FaceMaskStoreImpl implements FaceMaskStore {
  const FaceMaskStoreImpl([this._storage = const FlutterSecureStorage()]);

  static const _key = 'face_mask_on';

  final FlutterSecureStorage _storage;

  @override
  Future<bool> read() async => await _storage.read(key: _key) == 'true';

  @override
  Future<void> write({required bool on}) =>
      _storage.write(key: _key, value: '$on');
}
