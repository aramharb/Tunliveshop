import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Tunisian Arabizi (`aeb`) has no Material/Cupertino translations, so the
/// framework widgets (date pickers, tooltips, back buttons) fall back to
/// French, which Tunisian users read and which is also written left to right.
/// App strings still come from `app_aeb.arb`.
const List<LocalizationsDelegate<dynamic>> aebLocalizationsDelegates = [
  AppLocalizations.delegate,
  _AebFallbackDelegate<MaterialLocalizations>(
    GlobalMaterialLocalizations.delegate,
  ),
  _AebFallbackDelegate<CupertinoLocalizations>(
    GlobalCupertinoLocalizations.delegate,
  ),
  _AebFallbackDelegate<WidgetsLocalizations>(
    GlobalWidgetsLocalizations.delegate,
  ),
];

class _AebFallbackDelegate<T> extends LocalizationsDelegate<T> {
  const _AebFallbackDelegate(this._inner);

  final LocalizationsDelegate<T> _inner;

  static const Locale _fallback = Locale('fr');

  Locale _resolve(Locale locale) =>
      locale.languageCode == 'aeb' ? _fallback : locale;

  @override
  bool isSupported(Locale locale) => _inner.isSupported(_resolve(locale));

  @override
  Future<T> load(Locale locale) => _inner.load(_resolve(locale));

  @override
  bool shouldReload(covariant LocalizationsDelegate<T> old) => false;
}
