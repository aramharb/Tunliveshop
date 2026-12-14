/// Which backend the app talks to.
///
/// `mock` runs fully offline on fake data and needs no keys (the default).
/// `dev` and `prod` use real services once their keys exist.
enum AppMode { mock, dev, prod }

/// Build-time configuration, passed with `--dart-define`.
///
/// Example once keys exist:
/// `flutter run --dart-define=APP_MODE=dev --dart-define=SUPABASE_URL=...`
/// Values here are placeholders; real values never go into the repo.
class AppEnv {
  const AppEnv({
    required this.mode,
    this.supabaseUrl = '',
    this.supabaseAnonKey = '',
    this.liveKitUrl = '',
  });

  /// Reads the values given with `--dart-define`.
  factory AppEnv.fromDefines() {
    const rawMode = String.fromEnvironment('APP_MODE', defaultValue: 'mock');
    return AppEnv(
      mode: AppMode.values.firstWhere(
        (m) => m.name == rawMode,
        orElse: () => AppMode.mock,
      ),
      supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
      supabaseAnonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
      liveKitUrl: const String.fromEnvironment('LIVEKIT_URL'),
    );
  }

  final AppMode mode;
  final String supabaseUrl;
  final String supabaseAnonKey;
  final String liveKitUrl;

  bool get usesFakeData => mode == AppMode.mock;

  /// The dev login (pick buyer or seller) never exists in store builds.
  bool get devLoginEnabled => mode != AppMode.prod;

  /// True when the real services have all the keys they need.
  bool get hasRealKeys =>
      supabaseUrl.isNotEmpty &&
      supabaseAnonKey.isNotEmpty &&
      liveKitUrl.isNotEmpty;
}
