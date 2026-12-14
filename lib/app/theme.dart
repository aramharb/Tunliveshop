import 'package:material_ui/material_ui.dart';

/// App-wide theme. Brand colours live here only.
abstract final class AppTheme {
  static const Color _seed = Color(0xFFE53935); // a7mar

  static ThemeData light() => ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: _seed),
    useMaterial3: true,
  );

  static ThemeData dark() => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
    ),
    useMaterial3: true,
  );
}
