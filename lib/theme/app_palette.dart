import 'package:flutter/material.dart';

import 'app_tokens.dart';

/// Kolory akcentowe motywu wystawione jako `ThemeExtension`, żeby ekrany
/// czytały je przez `Theme.of(context)` zamiast zaszywać `Colors.*`:
/// gradient tła, kolory poziomów gry oraz kolory semantyczne rozgrywki.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Gradient backgroundGradient;
  final Color levelWarmup;
  final Color levelHot;
  final Color levelWild;
  final Color success;
  final Color danger;

  const AppPalette({
    required this.backgroundGradient,
    required this.levelWarmup,
    required this.levelHot,
    required this.levelWild,
    required this.success,
    required this.danger,
  });

  /// Wartości z tokenów Dusk.
  static const AppPalette dusk = AppPalette(
    backgroundGradient: AppTokens.backgroundGradient,
    levelWarmup: AppTokens.levelWarmup,
    levelHot: AppTokens.levelHot,
    levelWild: AppTokens.levelWild,
    success: AppTokens.success,
    danger: AppTokens.danger,
  );

  /// Skrót: paleta z bieżącego motywu.
  static AppPalette of(BuildContext context) =>
      Theme.of(context).extension<AppPalette>()!;

  @override
  AppPalette copyWith({
    Gradient? backgroundGradient,
    Color? levelWarmup,
    Color? levelHot,
    Color? levelWild,
    Color? success,
    Color? danger,
  }) {
    return AppPalette(
      backgroundGradient: backgroundGradient ?? this.backgroundGradient,
      levelWarmup: levelWarmup ?? this.levelWarmup,
      levelHot: levelHot ?? this.levelHot,
      levelWild: levelWild ?? this.levelWild,
      success: success ?? this.success,
      danger: danger ?? this.danger,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      backgroundGradient:
          Gradient.lerp(backgroundGradient, other.backgroundGradient, t) ??
          backgroundGradient,
      levelWarmup: Color.lerp(levelWarmup, other.levelWarmup, t)!,
      levelHot: Color.lerp(levelHot, other.levelHot, t)!,
      levelWild: Color.lerp(levelWild, other.levelWild, t)!,
      success: Color.lerp(success, other.success, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}
