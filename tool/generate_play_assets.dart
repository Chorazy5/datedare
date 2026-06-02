// Generator assetów Google Play (uruchamiany raz, lokalnie):
//
//   flutter test tool/generate_play_assets.dart
//
// Wypisuje do katalogu `play/` (nieśledzony, assety wysyłkowe — nie część buildu):
//   - play/icon_512.png         — ikona sklepu 512×512 (downscale z assets/icon/icon.png)
//   - play/feature_1024x500.png — grafika promocyjna w identyfikacji Dusk
//
// Render robimy na poziomie `dart:ui` (PictureRecorder + Canvas + ParagraphBuilder),
// w zwykłym `test()` — NIE w `testWidgets`. `testWidgets` uruchamia kod w strefie
// fake-async, w której realne operacje silnika (dekodowanie/kodowanie obrazu) nigdy
// się nie kończą i test wisi do timeoutu. Zwykły `test()` działa w normalnej strefie,
// więc `instantiateImageCodec` / `Image.toByteData` kończą się prawidłowo.
//
// Kolory pochodzą wprost z tokenów motywu Dusk (`lib/theme/app_tokens.dart`), a
// wordmark renderujemy bundlowanym fontem Outfit (ładowanym przez FontLoader) —
// dzięki temu grafika jest 1:1 z tożsamością aplikacji.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:datedare/theme/app_tokens.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const String _outDir = 'play';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Załaduj bundlowany font Outfit do silnika, by ParagraphBuilder renderował
    // wordmark prawdziwym krojem marki (inaczej tekst byłby zastępczy/Ahem).
    final fontData = await rootBundle.load('assets/fonts/Outfit-Variable.ttf');
    final loader = FontLoader('Outfit')..addFont(Future.value(fontData));
    await loader.load();
    await Directory(_outDir).create(recursive: true);
  });

  test('ikona sklepu 512×512', () async {
    // Wysokiej jakości downscale źródłowej ikony 1024² do 512².
    final data = await rootBundle.load('assets/icon/icon.png');
    final codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
      targetWidth: 512,
      targetHeight: 512,
    );
    final frame = await codec.getNextFrame();
    await _writePng(frame.image, '$_outDir/icon_512.png');
  });

  test('grafika promocyjna 1024×500', () async {
    const double w = 1024;
    const double h = 500;

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(
      recorder,
      const ui.Rect.fromLTWH(0, 0, w, h),
    );

    // 1) Gradient tła Dusk (granat→fiolet→magenta po przekątnej).
    final bg = ui.Paint()
      ..shader = ui.Gradient.linear(
        const ui.Offset(0, 0),
        const ui.Offset(w, h),
        const [Color(0xFF16133A), Color(0xFF3A1D6E), Color(0xFFB5198A)],
        const [0.0, 0.55, 1.0],
      );
    canvas.drawRect(const ui.Rect.fromLTWH(0, 0, w, h), bg);

    // 2) Miękka poświata magenta za ikoną (głębia, akcent marki).
    const glowCenter = ui.Offset(230, 200);
    final glow = ui.Paint()
      ..shader = ui.Gradient.radial(
        glowCenter,
        320,
        const [Color(0x66E0399B), Color(0x00E0399B)],
      );
    canvas.drawCircle(glowCenter, 320, glow);

    // 3) Ikona „DD" (foreground monogram) po lewej, wyśrodkowana w pionie.
    const iconSize = 300.0;
    final iconData = await rootBundle.load('assets/icon/icon_foreground.png');
    final iconCodec = await ui.instantiateImageCodec(
      iconData.buffer.asUint8List(),
      targetWidth: iconSize.toInt(),
      targetHeight: iconSize.toInt(),
    );
    final iconFrame = await iconCodec.getNextFrame();
    canvas.drawImage(
      iconFrame.image,
      const ui.Offset(80, (h - iconSize) / 2),
      ui.Paint()..filterQuality = ui.FilterQuality.high,
    );

    // 4) Wordmark + hasło po prawej (font Outfit).
    const double textLeft = 80 + iconSize + 56; // 436
    const double textWidth = w - textLeft - 80; // bezpieczny margines z prawej

    final wordmark = (ui.ParagraphBuilder(
      ui.ParagraphStyle(
        textDirection: ui.TextDirection.ltr,
        fontFamily: AppTokens.displayFontFamily,
        fontWeight: FontWeight.w700,
        fontSize: 104,
        height: 1.0,
      ),
    )
          ..pushStyle(
            ui.TextStyle(
              color: AppTokens.onBackground,
              letterSpacing: -1,
              shadows: const [
                ui.Shadow(color: Color(0x99E0399B), blurRadius: 28),
              ],
            ),
          )
          ..addText('DateDare'))
        .build()
      ..layout(const ui.ParagraphConstraints(width: textWidth));

    final tagline = (ui.ParagraphBuilder(
      ui.ParagraphStyle(
        textDirection: ui.TextDirection.ltr,
        fontFamily: AppTokens.bodyFontFamily,
        fontWeight: FontWeight.w500,
        fontSize: 40,
      ),
    )
          ..pushStyle(
            ui.TextStyle(color: AppTokens.onSurface, letterSpacing: 0.5),
          )
          ..addText('Gra dla par'))
        .build()
      ..layout(const ui.ParagraphConstraints(width: textWidth));

    // Wyśrodkuj blok tekstu (wordmark + odstęp + hasło) w pionie.
    const double gap = 18;
    final blockHeight = wordmark.height + gap + tagline.height;
    final double top = (h - blockHeight) / 2;
    canvas.drawParagraph(wordmark, ui.Offset(textLeft, top));
    canvas.drawParagraph(
      tagline,
      ui.Offset(textLeft, top + wordmark.height + gap),
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(w.toInt(), h.toInt());
    await _writePng(image, '$_outDir/feature_1024x500.png');
  });
}

Future<void> _writePng(ui.Image image, String path) async {
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  await File(path).writeAsBytes(bytes!.buffer.asUint8List());
  // ignore: avoid_print
  print('Zapisano $path (${image.width}×${image.height})');
}
