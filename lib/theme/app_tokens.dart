import 'package:flutter/material.dart';

/// Design tokens motywu Dusk Gradient (jedyny, zaszyty wariant po wyborze
/// w Fazie 1). Ciemne tło z gradientem granat→fiolet→magenta, akcent magenta/
/// fiolet, font Outfit. Z tokenów `AppTheme.build` montuje `ThemeData`, a
/// kolory akcentowe (poziomy/semantyczne) wystawia `AppPalette`.
abstract final class AppTokens {
  // Skala odstępów (px).
  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space24 = 24;

  // Promienie zaokrągleń (px) — zaokrąglona, „2026" tożsamość Dusk.
  static const double radiusSmall = 14;
  static const double radiusMedium = 20;
  static const double radiusLarge = 28;

  // Paleta bazowa (ciemna).
  static const Color background = Color(0xFF0E0A1F);
  static const Color surface = Color(0xFF1A1330);
  static const Color surfaceVariant = Color(0xFF251B45);
  static const Color primary = Color(0xFFE0399B); // magenta
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color secondary = Color(0xFF7C4DFF); // fiolet
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFF2E2150); // głęboki fiolet
  static const Color onSecondaryContainer = Color(0xFFE6DDFF);
  static const Color onBackground = Color(0xFFF2ECFF);
  static const Color onSurface = Color(0xFFE6DDFF);
  static const Color outline = Color(0xFF463A6B);
  // Jaśniejsza obwódka dla elementów na gradiencie (np. przyciski outlined),
  // gdzie ciemny `outline` zlewa się z tłem.
  static const Color outlineStrong = Color(0xFF9B8AD6);
  static const Color error = Color(0xFFFF5C8A);

  // Kolory poziomów gry (warmup/hot/wild) — niesione przez AppPalette.
  static const Color levelWarmup = Color(0xFF5AC8FA); // cyan glow
  static const Color levelHot = Color(0xFFFF4FA3); // róż-neon
  static const Color levelWild = Color(0xFFC026D3); // magenta-fiolet

  // Kolory semantyczne rozgrywki.
  static const Color success = Color(0xFF34D399); // mięta (pozytyw)
  static const Color danger = error; // czerwień/róż (odmowa/ryzyko)

  // Gradient tła (granat→fiolet→magenta).
  static const Gradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF16133A), // granat
      Color(0xFF3A1D6E), // fiolet
      Color(0xFFB5198A), // magenta
    ],
    stops: [0.0, 0.55, 1.0],
  );

  // Typografia (bundlowane fonty zmienne, oś wght).
  static const String displayFontFamily = 'Outfit';
  static const String bodyFontFamily = 'Outfit';
}
