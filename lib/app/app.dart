import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/app_language.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme.dart';
import 'package:souk_live/app/web_dashboard.dart';
import 'package:souk_live/l10n/aeb_fallback_localizations.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Root widget: theme, router and the chosen language (Tounsi by default).
class SoukLiveApp extends ConsumerWidget {
  const SoukLiveApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final web = ref.watch(webDashboardProvider);
    final language = ref.watch(appLanguageChoiceProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      // Always black (owner, 16 Dec 2026), whatever the phone's setting.
      theme: AppTheme.dark(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      routerConfig: router,
      // Arabic turns the whole app right to left.
      locale: language.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: aebLocalizationsDelegates,
      debugShowCheckedModeBanner: false,
      // In a wide browser window, pages stay readable in the middle.
      builder: web
          ? (context, child) => ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: webMaxWidth),
                  child: child,
                ),
              ),
            )
          : null,
    );
  }
}
