import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/core/app_logger.dart';

part 'app_language.g.dart';

/// The languages the app can show (scope 1 and 18.1). Tounsi is written in
/// Arabizi and is the first-launch default; Arabic shows right to left.
enum AppLanguage {
  tounsi('aeb', 'Tounsi'),
  arabic('ar', 'العربية'),
  french('fr', 'Français'),
  english('en', 'English');

  const AppLanguage(this.code, this.nativeName);

  /// The locale code of its `lib/l10n/app_<code>.arb` file.
  final String code;

  /// Its name written in that language, so anyone can find their own.
  final String nativeName;

  Locale get locale => Locale(code);

  /// The language saved as [code], or Tounsi when it is unknown.
  static AppLanguage fromCode(String? code) => values.firstWhere(
    (l) => l.code == code,
    orElse: () => AppLanguage.tounsi,
  );
}

/// Keeps the language choice on the phone. It is not tied to the account,
/// so it survives sign-out.
abstract interface class LanguageStore {
  Future<AppLanguage?> read();
  Future<void> write(AppLanguage language);
}

class LanguageStoreImpl implements LanguageStore {
  const LanguageStoreImpl([this._storage = const FlutterSecureStorage()]);

  static const _key = 'app_language';
  final FlutterSecureStorage _storage;

  @override
  Future<AppLanguage?> read() async {
    final code = await _storage.read(key: _key);
    return code == null ? null : AppLanguage.fromCode(code);
  }

  @override
  Future<void> write(AppLanguage language) =>
      _storage.write(key: _key, value: language.code);
}

/// Reads the saved language before the first screen; Tounsi when none was
/// saved or the phone could not read it.
Future<AppLanguage> readSavedLanguage([
  LanguageStore store = const LanguageStoreImpl(),
]) async {
  try {
    return await store.read() ?? AppLanguage.tounsi;
  } on Object catch (error) {
    appLogger.w('Language choice not read, Tounsi used', error: error);
    return AppLanguage.tounsi;
  }
}

@Riverpod(keepAlive: true)
LanguageStore languageStore(Ref ref) => const LanguageStoreImpl();

/// The language read at start-up; `main` overrides it with the saved one.
@Riverpod(keepAlive: true)
AppLanguage savedLanguage(Ref ref) => AppLanguage.tounsi;

/// The language the app shows now. Changing it redraws the app at once,
/// without a restart, and saves the choice for the next launch.
@Riverpod(keepAlive: true)
class AppLanguageChoice extends _$AppLanguageChoice {
  @override
  AppLanguage build() => ref.watch(savedLanguageProvider);

  Future<void> choose(AppLanguage language) async {
    if (language == state) return;
    state = language;
    try {
      await ref.read(languageStoreProvider).write(language);
    } on Object catch (error) {
      appLogger.w('Language choice not saved', error: error);
    }
  }
}
