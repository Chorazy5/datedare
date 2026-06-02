// Skrypt pomocniczy: renderuje wszystkie zadania z assets/content/pl/
// z podstawionymi przykładowymi imionami i zapisuje do pliku .txt.
//
// Uruchom z katalogu projektu:  dart run tool/dump_tasks.dart
import 'dart:convert';
import 'dart:io';

import 'package:datedare/models/gender.dart';
import 'package:datedare/models/game_level.dart';
import 'package:datedare/models/task.dart';

// Przykładowe imię wykonawcy dobierane do ograniczeń płci zadania.
// Imię partnera nie jest już wstawiane do treści — zamiast niego używamy
// zaimków odmienianych wg płci partnera (patrz Task.render).
const _femaleActor = 'Ania';
const _maleActor = 'Marek';

String _actorName(GenderFilter f) =>
    f == GenderFilter.male ? _maleActor : _femaleActor;

// Do podglądu: wykonawca wg imienia (Ania = kobieta, Marek = mężczyzna).
Gender _actorGender(GenderFilter f) =>
    f == GenderFilter.male ? Gender.male : Gender.female;

// Do podglądu: dla filtra „any” pokazujemy wariant z partnerem-mężczyzną.
Gender _targetGender(GenderFilter f) =>
    f == GenderFilter.female ? Gender.female : Gender.male;

const _levelTitles = {
  Level.warmup: 'NA ROZGRZEWKĘ  🙂  (Świetne na pierwszą randkę)',
  Level.hot: 'ROBI SIĘ GORĄCO  🔥  (Gdy już się znacie)',
  Level.wild: 'BEZ ZAHAMOWAŃ  🌶️  (Dla odważnych par)',
};

void main() {
  final buffer = StringBuffer();
  buffer.writeln('DateDare — wszystkie zadania (przykładowe imiona)');
  buffer.writeln('Wykonawca: $_femaleActor / $_maleActor   •   '
      'Partner: zaimki wg płci (tu: wariant męski, dla filtra „kobieta” — żeński)');
  buffer.writeln('=' * 70);

  for (final level in Level.values) {
    final file = File('assets/content/pl/${level.assetName}.json');
    final decoded = json.decode(file.readAsStringSync()) as List<dynamic>;
    final tasks =
        decoded.map((e) => Task.fromJson(e as Map<String, dynamic>)).toList();

    buffer.writeln();
    buffer.writeln(_levelTitles[level]);
    buffer.writeln('-' * 70);

    var i = 1;
    for (final Task t in tasks) {
      final actor = _actorName(t.actorGender);
      final line = t.render(
        actor: actor,
        actorGender: _actorGender(t.actorGender),
        targetGender: _targetGender(t.targetGender),
      );
      buffer.writeln('${i.toString().padLeft(2)}. [${t.id}] $line');
      i++;
    }
  }

  final out = File('pytania_z_imionami.txt');
  out.writeAsStringSync(buffer.toString());
  stdout.writeln('Zapisano: ${out.absolute.path}');
}
