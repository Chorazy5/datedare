import 'package:datedare/theme/app_palette.dart';
import 'package:datedare/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppTheme.build', () {
    test('buduje ciemny ThemeData (Dusk)', () {
      final theme = AppTheme.build();

      expect(theme.brightness, Brightness.dark);
      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.brightness, Brightness.dark);
    });

    test('rejestruje AppPalette z gradientem i kompletem kolorów', () {
      final palette = AppTheme.build().extension<AppPalette>();

      expect(palette, isNotNull);
      expect(palette!.backgroundGradient, isNotNull);
      // Kolory poziomów i semantyczne są ustawione (różne od domyślnego).
      expect(palette.levelWarmup, isNot(palette.levelHot));
      expect(palette.levelHot, isNot(palette.levelWild));
      expect(palette.success, isNot(palette.danger));
    });
  });
}
