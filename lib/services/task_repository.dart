import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle, AssetBundle;

import '../models/game_level.dart';
import '../models/task.dart';

/// Ładuje i parsuje zadania z plików JSON w `assets/content/<lang>/`.
class TaskRepository {
  final AssetBundle bundle;
  final String language;

  TaskRepository({AssetBundle? bundle, this.language = 'pl'})
      : bundle = bundle ?? rootBundle;

  /// Język awaryjny, gdy treść w [language] nie istnieje.
  static const String fallbackLanguage = 'pl';

  String _assetPath(String lang, Level level) =>
      'assets/content/$lang/${level.assetName}.json';

  /// Ładuje wszystkie zadania danego poziomu. Gdy treść w wybranym języku
  /// nie istnieje, wraca do [fallbackLanguage] (PL) — dzięki czemu UI w EN
  /// nadal działa, mimo że tłumaczenia treści jeszcze nie ma.
  Future<List<Task>> loadLevel(Level level) async {
    try {
      return parseTasks(await bundle.loadString(_assetPath(language, level)));
    } catch (_) {
      if (language == fallbackLanguage) rethrow;
      return parseTasks(
        await bundle.loadString(_assetPath(fallbackLanguage, level)),
      );
    }
  }

  /// Parsuje listę zadań z surowego tekstu JSON. Wydzielone, by dało się
  /// testować bez AssetBundle.
  static List<Task> parseTasks(String rawJson) {
    final decoded = json.decode(rawJson) as List<dynamic>;
    return decoded
        .map((e) => Task.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
