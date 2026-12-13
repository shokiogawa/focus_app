import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const background = Color(0xff0b1728);
  static const panel = Color(0xff14263a);
  static const outline = Color(0xff29455a);
  static const accent = Color(0xff72c9e8);
  static const sunrise = Color(0xffffc68e);
  static const text = Color(0xffecf6fc);
  static const muted = Color(0xffa6bdce);
  static const selection = Color(0xff224355);

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: background,
    colorScheme: const ColorScheme.dark(
      primary: accent,
      onPrimary: background,
      primaryContainer: selection,
      onPrimaryContainer: text,
      secondary: accent,
      onSecondary: background,
      secondaryContainer: selection,
      onSecondaryContainer: accent,
      tertiary: sunrise,
      surface: panel,
      onSurface: text,
      onSurfaceVariant: muted,
      outline: Color(0xff617f92),
      outlineVariant: outline,
      surfaceTint: Colors.transparent,
    ),
    cardTheme: const CardThemeData(
      color: panel,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
        side: BorderSide(color: outline),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
      indicatorColor: selection,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(48, 44)),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? selection : panel,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? accent : muted,
        ),
        side: const WidgetStatePropertyAll(BorderSide(color: outline)),
      ),
    ),
  );
}
