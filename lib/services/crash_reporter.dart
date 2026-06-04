import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

/// Lekki, lokalny rejestrator błędów.
///
/// Zapisuje ostatnie wyjątki do SharedPreferences i pozwala wysłać je e-mailem
/// (mailto) lub skopiować do schowka. Świadomie bez zależności sieciowych/SDK —
/// dzięki temu sam nie może wywalić aplikacji. UWAGA: łapie błędy Dart
/// (przez `runZonedGuarded` / `FlutterError.onError`), NIE czysto natywne
/// crashe GMS Ads. Mechanizm raportowania opisany w planie naprawy crashu.
class CrashReporter {
  CrashReporter._();

  static const _kKey = 'diag_reports';
  static const _maxReports = 5;
  static const _supportEmail = 'chorazewicz.mateusz@gmail.com';

  /// Wersja aplikacji (zsynchronizuj z `pubspec.yaml` przy wydaniu).
  static const _appVersion = '1.0.2+5';

  /// Zapisuje wpis o błędzie. Best-effort — NIGDY nie rzuca wyjątku.
  static Future<void> record(
    Object error,
    StackTrace? stack, {
    String? context,
  }) async {
    // Zawsze pokaż w konsoli (widoczne np. w `flutter run`).
    debugPrint('CrashReporter [$context]: $error');
    try {
      final entry = _format(error, stack, context);
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_kKey) ?? <String>[];
      list.add(entry);
      while (list.length > _maxReports) {
        list.removeAt(0);
      }
      await prefs.setStringList(_kKey, list);
    } catch (_) {
      // Rejestrator nie może sam wywalić aplikacji.
    }
  }

  static String _format(Object error, StackTrace? stack, String? context) {
    final buf = StringBuffer()
      ..writeln('--- DateDare: błąd ---')
      ..writeln('Czas: ${DateTime.now().toIso8601String()}')
      ..writeln('Wersja: $_appVersion')
      ..writeln(
        'System: ${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
      );
    if (context != null) buf.writeln('Kontekst: $context');
    buf.writeln('Błąd: $error');
    if (stack != null) {
      // Skracamy stack do rozsądnej liczby linii.
      final lines = stack.toString().split('\n').take(30).join('\n');
      buf
        ..writeln('Stos wywołań:')
        ..writeln(lines);
    }
    return buf.toString();
  }

  /// Czy są zapisane jakieś raporty (do sygnalizacji po starcie).
  static Future<bool> hasReport() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_kKey);
    return list != null && list.isNotEmpty;
  }

  /// Pełna treść raportów (najnowsze na górze).
  static Future<String> read() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_kKey) ?? <String>[];
    if (list.isEmpty) return '';
    return list.reversed.join('\n\n');
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kKey);
  }

  /// Otwiera klienta poczty z logiem w treści. `mailto` ma limit długości,
  /// więc treść jest przycinana — pełny log dostępny przez [copyToClipboard].
  static Future<bool> sendByEmail() async {
    final full = await read();
    final body = full.length > 1500 ? full.substring(0, 1500) : full;
    final uri = Uri(
      scheme: 'mailto',
      path: _supportEmail,
      query: _encodeQuery({
        'subject': 'DateDare — raport błędu',
        'body': body.isEmpty ? '(brak zapisanych błędów)' : body,
      }),
    );
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  /// Kopiuje pełny log do schowka.
  static Future<void> copyToClipboard() async {
    await Clipboard.setData(ClipboardData(text: await read()));
  }

  // Uri(queryParameters: ...) koduje spacje jako '+', co część klientów
  // poczty interpretuje dosłownie — kodujemy ręcznie przez %20.
  static String _encodeQuery(Map<String, String> params) {
    return params.entries
        .map(
          (e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
        )
        .join('&');
  }
}
