import 'dart:math';

import 'package:datedare/models/gender.dart';
import 'package:datedare/models/game_level.dart';
import 'package:datedare/models/player.dart';
import 'package:datedare/models/task.dart';
import 'package:datedare/state/game_controller.dart';
import 'package:flutter_test/flutter_test.dart';

List<Task> _pool(int n) => [
      for (var i = 0; i < n; i++)
        Task(
          id: 't$i',
          level: Level.warmup,
          text: 'zadanie $i: {actor} {target}',
          actorGender: GenderFilter.any,
          targetGender: GenderFilter.any,
          pairing: Pairing.any,
          tags: const [],
        ),
    ];

List<Player> _players() => [
      Player(name: 'Ala', gender: Gender.female, fantasy: 'f1'),
      Player(name: 'Bob', gender: Gender.male, fantasy: 'f2'),
    ];

GameController _started({int tasksPerPlayer = 10, int poolSize = 30}) {
  final c = GameController(random: Random(0));
  c.startGame(
    players: _players(),
    level: Level.warmup,
    pool: _pool(poolSize),
    tasksPerPlayer: tasksPerPlayer,
  );
  return c;
}

void main() {
  group('punktacja', () {
    test('success → +1 aktorowi', () {
      final c = _started();
      final actor = c.actor;
      c.recordResult(TaskResult.success);
      expect(actor.score, 1);
    });

    test('fail → +1 przeciwnikowi', () {
      final c = _started();
      final target = c.target;
      c.recordResult(TaskResult.fail);
      expect(target.score, 1);
    });

    test('refuse → +2 przeciwnikowi', () {
      final c = _started();
      final target = c.target;
      c.recordResult(TaskResult.refuse);
      expect(target.score, 2);
    });
  });

  group('przebieg tury i koniec gry', () {
    test('tury naprzemienne, licznik doneCount rośnie', () {
      final c = _started();
      expect(c.currentPlayerIndex, 0);
      c.recordResult(TaskResult.success);
      expect(c.currentPlayerIndex, 1);
      c.recordResult(TaskResult.success);
      expect(c.currentPlayerIndex, 0);
      expect(c.players[0].doneCount, 1);
      expect(c.players[1].doneCount, 1);
    });

    test('gra kończy się gdy oboje wykonali N=tasksPerPlayer', () {
      final c = _started(tasksPerPlayer: 3);
      for (var i = 0; i < 6; i++) {
        expect(c.isGameOver, isFalse);
        c.recordResult(TaskResult.success);
      }
      expect(c.isGameOver, isTrue);
      expect(c.players[0].doneCount, 3);
      expect(c.players[1].doneCount, 3);
    });

    test('zwycięzca = wyższy wynik', () {
      final c = _started(tasksPerPlayer: 2);
      // Ala (idx0) success x2, Bob (idx1) fail x2 (punkty idą do Ali? nie —
      // fail przy aktorze Bob daje punkt przeciwnikowi = Ala).
      c.recordResult(TaskResult.success); // Ala +1
      c.recordResult(TaskResult.fail); // Bob niewykonane → Ala +1
      c.recordResult(TaskResult.success); // Ala +1
      c.recordResult(TaskResult.fail); // Bob niewykonane → Ala +1
      expect(c.isGameOver, isTrue);
      expect(c.winner, isNotNull);
      expect(c.winner!.name, 'Ala');
      expect(c.loser!.name, 'Bob');
    });

    test('remis → winner == null', () {
      final c = _started(tasksPerPlayer: 1);
      c.recordResult(TaskResult.success); // Ala +1
      c.recordResult(TaskResult.success); // Bob +1
      expect(c.isGameOver, isTrue);
      expect(c.winner, isNull);
      expect(c.loser, isNull);
    });
  });

  test('gdy jeden gracz osiągnął N, tury idą do drugiego', () {
    // Pula tylko dla pewności duża; tasksPerPlayer asymetrycznie testujemy
    // przez ręczne sterowanie nie jest możliwe, więc sprawdzamy że po
    // dojściu jednego do N, drugi nadal dograł swoje.
    final c = _started(tasksPerPlayer: 2);
    c.recordResult(TaskResult.success); // idx0 done=1 → tura idx1
    c.recordResult(TaskResult.success); // idx1 done=1 → tura idx0
    c.recordResult(TaskResult.success); // idx0 done=2 → idx1 (<2) tura idx1
    expect(c.currentPlayerIndex, 1);
    c.recordResult(TaskResult.success); // idx1 done=2 → game over
    expect(c.isGameOver, isTrue);
  });
}
