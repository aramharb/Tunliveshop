import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/theme/live_room_style.dart';

/// App-wide look (owner, 16 Dec 2026): black like TikTok, with white for text
/// and the main buttons; simple and easy to read. Colours live here only.
abstract final class AppTheme {
  /// The one colour besides black and white: the "live" badge and alerts.
  static const Color live = Color(0xFFFE2C55);

  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);

  /// Raised surfaces: cards, sheets, fields.
  static const Color surface1 = Color(0xFF121212);
  static const Color surface2 = Color(0xFF1C1C1E);
  static const Color surface3 = Color(0xFF2C2C2E);
  static const Color line = Color(0xFF2A2A2A);
  static const Color muted = Color(0xFF8A8A8E);

  static const ColorScheme _scheme = ColorScheme(
    brightness: Brightness.dark,
    primary: white,
    onPrimary: black,
    primaryContainer: surface3,
    onPrimaryContainer: white,
    secondary: Color(0xFFD9D9D9),
    onSecondary: black,
    secondaryContainer: surface2,
    onSecondaryContainer: white,
    tertiary: Color(0xFFBDBDBD),
    onTertiary: black,
    tertiaryContainer: surface2,
    onTertiaryContainer: white,
    error: live,
    onError: white,
    errorContainer: Color(0xFF3A0A14),
    onErrorContainer: Color(0xFFFFD9DF),
    surface: black,
    onSurface: white,
    onSurfaceVariant: Color(0xFFB3B3B3),
    surfaceDim: black,
    surfaceBright: surface3,
    surfaceContainerLowest: black,
    surfaceContainerLow: Color(0xFF0A0A0A),
    surfaceContainer: surface1,
    surfaceContainerHigh: surface2,
    surfaceContainerHighest: surface3,
    outline: Color(0xFF5A5A5E),
    outlineVariant: line,
    shadow: black,
    scrim: black,
    inverseSurface: white,
    onInverseSurface: black,
    inversePrimary: black,
  );

  static final StadiumBorder _pill = const StadiumBorder();
  static final RoundedRectangleBorder _rounded = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  );

  static ThemeData dark() {
    final base = ThemeData(
      colorScheme: _scheme,
      useMaterial3: true,
      scaffoldBackgroundColor: black,
      canvasColor: black,
      splashFactory: InkRipple.splashFactory,
      extensions: const [LiveRoomStyle.dark],
    );
    final text = base.textTheme.apply(bodyColor: white, displayColor: white);
    return base.copyWith(
      textTheme: text.copyWith(
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: black,
        foregroundColor: white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: text.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          fontSize: 17,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: black,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        elevation: 0,
        height: 60,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? white : muted,
            size: 26,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected) ? white : muted,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: black,
        indicatorColor: surface3,
        selectedIconTheme: const IconThemeData(color: white),
        unselectedIconTheme: const IconThemeData(color: muted),
        selectedLabelTextStyle: text.labelMedium?.copyWith(
          color: white,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: text.labelMedium?.copyWith(color: muted),
      ),
      cardTheme: CardThemeData(
        color: surface1,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: _rounded,
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: white,
        textColor: white,
      ),
      dividerTheme: const DividerThemeData(color: line, thickness: 0.6),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: white,
          foregroundColor: black,
          disabledBackgroundColor: surface3,
          disabledForegroundColor: muted,
          shape: _pill,
          minimumSize: const Size(48, 46),
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: white,
          side: const BorderSide(color: Color(0xFF4A4A4E)),
          shape: _pill,
          minimumSize: const Size(48, 46),
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: white,
          shape: _pill,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: surface2,
          foregroundColor: white,
          elevation: 0,
          shape: _pill,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: white),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: white,
        foregroundColor: black,
        elevation: 0,
        shape: _pill,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface2,
        selectedColor: white,
        disabledColor: surface1,
        labelStyle: text.labelLarge?.copyWith(color: white, fontSize: 13),
        secondaryLabelStyle: text.labelLarge?.copyWith(
          color: black,
          fontSize: 13,
        ),
        side: BorderSide.none,
        shape: _pill,
        checkmarkColor: black,
        showCheckmark: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface2,
        hintStyle: const TextStyle(color: muted),
        labelStyle: const TextStyle(color: Color(0xFFB3B3B3)),
        floatingLabelStyle: const TextStyle(color: white),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: white),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: live),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surface1,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: Color(0xFF4A4A4E),
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface2,
        surfaceTintColor: Colors.transparent,
        shape: _rounded,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: white,
        contentTextStyle: text.bodyMedium?.copyWith(color: black),
        actionTextColor: black,
        behavior: SnackBarBehavior.fixed,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: white,
        unselectedLabelColor: muted,
        indicatorColor: white,
        dividerColor: Colors.transparent,
        labelStyle: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: surface2,
          foregroundColor: white,
          selectedBackgroundColor: white,
          selectedForegroundColor: black,
          side: BorderSide.none,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? black : muted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? white : surface3,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: white),
      badgeTheme: const BadgeThemeData(backgroundColor: live, textColor: white),
      popupMenuTheme: PopupMenuThemeData(
        color: surface2,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
