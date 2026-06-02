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

  /// Podstawia imię aktora oraz zaimki odnoszące się do partnera.
  ///
  /// Imię partnera nie jest wstawiane w przypadkach zależnych (po polsku
  /// wymagałoby to odmiany dowolnego imienia). Zamiast tego treść używa
  /// tokenów-zaimków, a właściwą formę dobieramy wg płci partnera
  /// ([targetGender]) — dzięki temu zdania są poprawne gramatycznie
  /// niezależnie od wpisanych imion:
  ///   {mu}    → mu / jej        (celownik)
  ///   {go}    → go / ją         (biernik bez przyimka)
  ///   {jego}  → jego / jej      (dzierżawczy / dopełniacz)
  ///   {nim}   → nim / niej      (miejscownik, np. „w nim”, „przy nim”)
  ///   {nim_n} → nim / nią       (narzędnik, np. „z nim”)
  ///   {niego} → niego / niej    (dopełniacz po przyimku, np. „dla niego”)
  ///
  /// Formy zależne od płci podmiotu zapisujemy jako `{a|męska|żeńska}`
  /// (zgodność z wykonawcą — „ty") albo `{t|męska|żeńska}` (zgodność
  /// z partnerem), np. `{a|chciałbyś|chciałabyś}`, `{t|zrobił|zrobiła}`.
  ///
  /// [target] (imię partnera) jest opcjonalne i podstawiane tylko gdy treść
  /// nadal zawiera placeholder `{target}` (zgodność wsteczna / testy).
  String render({
    required String actor,
    String? target,
    Gender? actorGender,
    Gender? targetGender,
  }) {
    var out = text.replaceAll('{actor}', actor);
    if (target != null) {
      out = out.replaceAll('{target}', target);
    }
    if (targetGender != null) {
      final f = targetGender == Gender.female;
      out = out
          .replaceAll('{mu}', f ? 'jej' : 'mu')
          .replaceAll('{go}', f ? 'ją' : 'go')
          .replaceAll('{jego}', f ? 'jej' : 'jego')
          .replaceAll('{nim_n}', f ? 'nią' : 'nim')
          .replaceAll('{nim}', f ? 'niej' : 'nim')
          .replaceAll('{niego}', f ? 'niej' : 'niego');
      out = _applyGenderChoice(out, 't', f);
    }
    if (actorGender != null) {
      out = _applyGenderChoice(out, 'a', actorGender == Gender.female);
    }
    return out;
  }

  /// Wybiera formę z tokenów `{<marker>|męska|żeńska}` wg płci podmiotu.
  static String _applyGenderChoice(String s, String marker, bool female) {
    final re = RegExp('\\{$marker\\|([^|}]*)\\|([^|}]*)\\}');
    return s.replaceAllMapped(re, (m) => female ? m[2]! : m[1]!);
  }

  @override
  String toString() => 'Task($id, $level)';
}
