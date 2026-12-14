import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme.dart';
import 'package:souk_live/l10n/aeb_fallback_localizations.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Root widget: theme, router and Arabizi localization.
class SoukLiveApp extends ConsumerWidget {
  const SoukLiveApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: router,
      locale: const Locale('aeb'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: aebLocalizationsDelegates,
      debugShowCheckedModeBanner: false,
    );
  }
}
