import 'package:flutter/material.dart';

import 'app_palette.dart';
import 'app_tokens.dart';

/// Montuje `ThemeData` motywu Dusk na ciemnej bazie z tokenów.
/// Logika gry i układ ekranów bez zmian — to wyłącznie skóra.
class AppTheme {
  const AppTheme._();

  /// Buduje motyw aplikacji (jedyny wariant: Dusk).
  static ThemeData build() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppTokens.primary,
      onPrimary: AppTokens.onPrimary,
      secondary: AppTokens.secondary,
      onSecondary: AppTokens.onSecondary,
      secondaryContainer: AppTokens.secondaryContainer,
      onSecondaryContainer: AppTokens.onSecondaryContainer,
      error: AppTokens.error,
      onError: Colors.white,
      surface: AppTokens.surface,
      onSurface: AppTokens.onSurface,
      surfaceContainerHighest: AppTokens.surfaceVariant,
      outline: AppTokens.outline,
    );

    final textTheme = _buildTextTheme(
      ThemeData(brightness: Brightness.dark, useMaterial3: true).textTheme,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppTokens.background,
      textTheme: textTheme,
      fontFamily: AppTokens.bodyFontFamily,
      extensions: const [AppPalette.dusk],
      appBarTheme: AppBarTheme(
        backgroundColor: AppTokens.surface,
        foregroundColor: AppTokens.onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: AppTokens.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppTokens.surfaceVariant,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMedium),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusMedium),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTokens.onSurface,
          side: const BorderSide(color: AppTokens.outlineStrong, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusMedium),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppTokens.surfaceVariant,
        side: const BorderSide(color: AppTokens.outline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSmall),
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppTokens.outline),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppTokens.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMedium),
          borderSide: const BorderSide(color: AppTokens.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMedium),
          borderSide: const BorderSide(color: AppTokens.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMedium),
          borderSide: const BorderSide(color: AppTokens.primary, width: 2),
        ),
      ),
    );
  }

  /// Display/headline/title-large dostają rodzinę „display"; reszta — „body".
  static TextTheme _buildTextTheme(TextTheme base) {
    TextStyle? display(TextStyle? s) =>
        s?.copyWith(fontFamily: AppTokens.displayFontFamily);
    TextStyle? body(TextStyle? s) =>
        s?.copyWith(fontFamily: AppTokens.bodyFontFamily);
    return base.copyWith(
      displayLarge: display(base.displayLarge),
      displayMedium: display(base.displayMedium),
      displaySmall: display(base.displaySmall),
      headlineLarge: display(base.headlineLarge),
      headlineMedium: display(base.headlineMedium),
      headlineSmall: display(base.headlineSmall),
      titleLarge: display(base.titleLarge),
      titleMedium: body(base.titleMedium),
      titleSmall: body(base.titleSmall),
      bodyLarge: body(base.bodyLarge),
      bodyMedium: body(base.bodyMedium),
      bodySmall: body(base.bodySmall),
      labelLarge: body(base.labelLarge),
      labelMedium: body(base.labelMedium),
      labelSmall: body(base.labelSmall),
    );
  }
}
