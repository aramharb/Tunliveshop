/// Which backend the app talks to.
///
/// `mock` runs fully offline on fake data and needs no keys (the default).
/// `dev` and `prod` use real services once their keys exist.
enum AppMode { mock, dev, prod }

/// True only in the build made for the voice recognition test (P4-10):
/// `--dart-define=VOICE_TEST=true`. It is a constant, so every other build is
/// compiled without that screen. `android/app/build.gradle.kts` reads the
/// same value and leaves the speech engine out of normal APKs.
const bool voiceTestBuild = bool.fromEnvironment('VOICE_TEST');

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
    this.shareBaseUrl = defaultShareBaseUrl,
  });

  /// Placeholder until the owner picks the app's web address (P3-01).
  static const String defaultShareBaseUrl = 'https://fripilive.app';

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
      shareBaseUrl: const String.fromEnvironment(
        'SHARE_BASE_URL',
        defaultValue: defaultShareBaseUrl,
      ),
    );
  }

  final AppMode mode;
  final String supabaseUrl;
  final String supabaseAnonKey;
  final String liveKitUrl;

  /// The web address that shared shop and live links start with.
  final String shareBaseUrl;

  bool get usesFakeData => mode == AppMode.mock;

  /// The dev login (pick buyer or seller) never exists in store builds.
  bool get devLoginEnabled => mode != AppMode.prod;

  /// The admin screen (scope 18.7) never exists in store builds either.
  bool get adminEnabled => mode != AppMode.prod;

  /// True when the real services have all the keys they need.
  bool get hasRealKeys =>
      supabaseUrl.isNotEmpty &&
      supabaseAnonKey.isNotEmpty &&
      liveKitUrl.isNotEmpty;
}
