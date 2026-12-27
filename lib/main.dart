import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:souk_live/app/app.dart';
import 'package:souk_live/app/app_language.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The saved language is applied before the first screen is drawn.
  final language = await readSavedLanguage();
  runApp(
    ProviderScope(
      overrides: [savedLanguageProvider.overrideWithValue(language)],
      child: const SoukLiveApp(),
    ),
  );
}
