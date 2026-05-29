import 'gender.dart';
import 'game_level.dart';

/// Pojedyncze zadanie (data-driven). Tekst zawiera placeholdery
/// `{actor}` i `{target}`, które są podstawiane przy wyświetlaniu.
class Task {
  final String id;
  final Level level;
  final String text;
  final GenderFilter actorGender;
  final GenderFilter targetGender;
  final Pairing pairing;
  final List<String> tags;

  const Task({
    required this.id,
    required this.level,
    required this.text,
    required this.actorGender,
    required this.targetGender,
    required this.pairing,
    required this.tags,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      level: Level.fromString(json['level'] as String),
      text: json['text'] as String,
      actorGender: GenderFilter.fromString(json['actorGender'] as String),
      targetGender: GenderFilter.fromString(json['targetGender'] as String),
      pairing: Pairing.fromString(json['pairing'] as String),
      tags: (json['tags'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
    );
  }

  /// Czy to zadanie pasuje do danej konfiguracji płci aktora i partnera.
  bool matches({required Gender actor, required Gender target}) {
    return actorGender.accepts(actor) &&
        targetGender.accepts(target) &&
        pairing.accepts(actor: actor, target: target);
  }

  /// Podstawia imiona aktora i partnera w miejsce placeholderów.
  String render({required String actor, required String target}) {
    return text.replaceAll('{actor}', actor).replaceAll('{target}', target);
  }

  @override
  String toString() => 'Task($id, $level)';
}
