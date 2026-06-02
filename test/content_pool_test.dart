import 'dart:io';

import 'package:datedare/models/gender.dart';
import 'package:datedare/models/game_level.dart';
import 'package:datedare/models/task.dart';
import 'package:datedare/services/task_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// Waliduje rzeczywiste pliki treści z `assets/content/pl/`:
/// poprawny JSON, unikalne ID oraz brak "głodu zadań" — dla każdej
/// konfiguracji płci pula po filtrze ma >= tasksPerPlayer (10).
void main() {
  const tasksPerPlayer = 10;

  List<Task> loadFromDisk(Level level) {
    final file = File('assets/content/pl/${level.assetName}.json');
    expect(file.existsSync(), isTrue, reason: 'Brak pliku ${file.path}');
    return TaskRepository.parseTasks(file.readAsStringSync());
  }

  int eligibleCount(List<Task> pool, Gender actor, Gender target) {
    return pool.where((t) => t.matches(actor: actor, target: target)).length;
  }

  for (final level in Level.values) {
    group('pula "${level.name}"', () {
      late List<Task> pool;

      setUp(() => pool = loadFromDisk(level));

      test('ma co najmniej 30 zadań', () {
        expect(pool.length, greaterThanOrEqualTo(30));
      });

      test('wszystkie ID są unikalne', () {
        final ids = pool.map((t) => t.id).toList();
        expect(
          ids.toSet().length,
          ids.length,
          reason: 'Zduplikowane ID w ${level.name}',
        );
      });

      test('każda konfiguracja płci ma >= 10 zadań/osobę', () {
        final configs = <String, (Gender, Gender)>{
          'K→M': (Gender.female, Gender.male),
          'M→K': (Gender.male, Gender.female),
          'K→K': (Gender.female, Gender.female),
          'M→M': (Gender.male, Gender.male),
        };
        configs.forEach((name, cfg) {
          final n = eligibleCount(pool, cfg.$1, cfg.$2);
          expect(
            n,
            greaterThanOrEqualTo(tasksPerPlayer),
            reason: '$name w ${level.name} ma tylko $n zadań',
          );
        });
      });
    });
  }
}
