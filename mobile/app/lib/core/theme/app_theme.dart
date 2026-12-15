import 'package:material_ui/material_ui.dart';

import 'gaarsi_colors.dart';

/// Material 3 light theme built from the GAARSI brand colours.
/// Full design tokens (typography scale, spacing, dark theme) arrive with the design-system tasks.
abstract final class AppTheme {
  static ThemeData get light {
    const scheme = ColorScheme.light(
      primary: GaarsiColors.navy,
      onPrimary: GaarsiColors.white,
      secondary: GaarsiColors.orange,
      onSecondary: GaarsiColors.navy,
      surface: GaarsiColors.white,
      onSurface: GaarsiColors.slate900,
      error: GaarsiColors.error,
      onError: GaarsiColors.white,
      outline: GaarsiColors.slate200,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: GaarsiColors.slate50,
      appBarTheme: const AppBarTheme(
        backgroundColor: GaarsiColors.navy,
        foregroundColor: GaarsiColors.white,
        elevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: GaarsiColors.orange,
          foregroundColor: GaarsiColors.navy, // never white on orange
          minimumSize: const Size(48, 48),
        ),
      ),
      cardTheme: const CardThemeData(
        color: GaarsiColors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          side: BorderSide(color: GaarsiColors.slate200),
        ),
      ),
    );
  }
}
