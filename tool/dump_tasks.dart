// Skrypt pomocniczy: renderuje wszystkie zadania z assets/content/pl/
// z podstawionymi przykładowymi imionami i zapisuje do pliku .txt.
//
// Uruchom z katalogu projektu:  dart run tool/dump_tasks.dart
import 'dart:convert';
import 'dart:io';

import 'package:datedare/models/gender.dart';
import 'package:datedare/models/game_level.dart';
import 'package:datedare/models/task.dart';

// Przykładowe imiona dobierane do ograniczeń płci zadania.
const _femaleActor = 'Ania';
const _maleActor = 'Marek';
const _femaleTarget = 'Kasia';
const _maleTarget = 'Tomek';

String _actorName(GenderFilter f) =>
    f == GenderFilter.male ? _maleActor : _femaleActor;

String _targetName(GenderFilter f) =>
    f == GenderFilter.female ? _femaleTarget : _maleTarget;

const _levelTitles = {
  Level.warmup: 'NA ROZGRZEWKĘ  🙂  (Świetne na pierwszą randkę)',
  Level.hot: 'ROBI SIĘ GORĄCO  🔥  (Gdy już się znacie)',
  Level.wild: 'BEZ ZAHAMOWAŃ  🌶️  (Dla odważnych par)',
};

void main() {
  final buffer = StringBuffer();
  buffer.writeln('DateDare — wszystkie zadania (przykładowe imiona)');
  buffer.writeln('Wykonawca: $_femaleActor / $_maleActor   •   '
      'Partner: $_femaleTarget / $_maleTarget');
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
      final target = _targetName(t.targetGender);
      final line = t.render(actor: actor, target: target);
      buffer.writeln('${i.toString().padLeft(2)}. [${t.id}] $line');
      i++;
    }
  }

  final out = File('pytania_z_imionami.txt');
  out.writeAsStringSync(buffer.toString());
  stdout.writeln('Zapisano: ${out.absolute.path}');
}
