// Jednorazowy generator ikony aplikacji (monogram „DD" w stylu Dusk).
//
// Uruchom:  flutter test tool/generate_icon.dart
// (plik jest poza domyslnym zestawem test/**_test.dart, wiec nie wchodzi
//  do zwyklego `flutter test`).
//
// Tworzy w assets/icon/:
//   icon.png            — pelna ikona: gradient Dusk + glyf „DD" (do sklepu + image_path)
//   icon_foreground.png — samo „DD" w strefie bezpiecznej, tlo przezroczyste (adaptive fg + splash)
//   icon_background.png — sam gradient Dusk (adaptive bg)

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const double _size = 1024;

// Gradient Dusk (zgodny z lib/theme/app_tokens.dart backgroundGradient).
const _gradientColors = [
  Color(0xFF16133A), // granat
  Color(0xFF3A1D6E), // fiolet
  Color(0xFFB5198A), // magenta
];
const _gradientStops = [0.0, 0.55, 1.0];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('generuje assety ikony DateDare (monogram DD, Dusk)', () async {
    // Bundlowany Outfit — ta sama rodzina co w motywie.
    try {
      final fontData = await rootBundle.load('assets/fonts/Outfit-Variable.ttf');
      await (FontLoader('Outfit')..addFont(Future.value(fontData))).load();
    } catch (_) {
      // Fallback: brak fontu w buncie testowym — render pojdzie domyslna rodzina.
    }

    await _writePng(
      'assets/icon/icon.png',
      await _render(background: true, glyph: true, safeZone: false),
    );
    await _writePng(
      'assets/icon/icon_foreground.png',
      await _render(background: false, glyph: true, safeZone: true),
    );
    await _writePng(
      'assets/icon/icon_background.png',
      await _render(background: true, glyph: false, safeZone: false),
    );
  });
}

Future<ui.Image> _render({
  required bool background,
  required bool glyph,
  required bool safeZone,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(
    recorder,
    const Rect.fromLTWH(0, 0, _size, _size),
  );

  if (background) {
    final paint = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        const Offset(_size, _size),
        _gradientColors,
        _gradientStops,
      );
    canvas.drawRect(const Rect.fromLTWH(0, 0, _size, _size), paint);
  }

  if (glyph) {
    _drawMonogram(canvas, safeZone: safeZone);
  }

  final picture = recorder.endRecording();
  return picture.toImage(_size.toInt(), _size.toInt());
}

void _drawMonogram(Canvas canvas, {required bool safeZone}) {
  // Mniejszy w wariancie adaptive (strefa bezpieczna ~66% centrum).
  final fontSize = safeZone ? 430.0 : 560.0;
  final spacing = -fontSize * 0.08; // lekkie zachodzenie liter dla efektu monogramu

  // Poswiata (glow) magenta pod glyfem.
  final glow = _painter(
    fontSize: fontSize,
    spacing: spacing,
    style: TextStyle(
      foreground: Paint()
        ..color = const Color(0xFFE0399B)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 32),
    ),
  );
  // Glyf glowny — jasny.
  final main = _painter(
    fontSize: fontSize,
    spacing: spacing,
    style: const TextStyle(color: Color(0xFFF6F0FF)),
  );

  final offset = Offset(
    (_size - main.width) / 2,
    (_size - main.height) / 2,
  );
  glow.paint(canvas, offset);
  main.paint(canvas, offset);
}

TextPainter _painter({
  required double fontSize,
  required double spacing,
  required TextStyle style,
}) {
  return TextPainter(
    text: TextSpan(
      text: 'DD',
      style: style.copyWith(
        fontFamily: 'Outfit',
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        letterSpacing: spacing,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
}

Future<void> _writePng(String path, ui.Image image) async {
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  await File(path).writeAsBytes(bytes!.buffer.asUint8List());
}
