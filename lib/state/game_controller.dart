import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/game_level.dart';
import '../models/player.dart';
import '../models/task.dart';
import '../services/task_selector.dart';

/// Wynik wykonania zadania przez aktora.
enum TaskResult {
  /// Wykonane → +1 dla aktora.
  success,

  /// Niewykonane → +1 dla przeciwnika.
  fail,

  /// Odmowa → +2 dla przeciwnika.
  refuse,
}

/// Sterowanie jedną partią. Trzyma stan, tury, punktację i użyte zadania.
class GameController extends ChangeNotifier {
  // ignore: prefer_initializing_formals — pole prywatne, parametr nazwany publicznie.
  GameController({Random? random}) : _random = random;

  final Random? _random;

  List<Player> _players = [];
  Level _level = Level.warmup;
  List<Task> _pool = [];
  Task? _currentTask;
  int _currentPlayerIndex = 0;
  int _tasksPerPlayer = 10;

  List<Player> get players => List.unmodifiable(_players);
  Level get level => _level;
  Task? get currentTask => _currentTask;
  int get currentPlayerIndex => _currentPlayerIndex;
  int get tasksPerPlayer => _tasksPerPlayer;

  /// Gracz wykonujący bieżące zadanie.
  Player get actor => _players[_currentPlayerIndex];

  /// Partner aktora.
  Player get target => _players[1 - _currentPlayerIndex];

  /// Numer zadania bieżącego aktora w skali 1..N (do licznika "x/10").
  int get actorTaskNumber => actor.doneCount + 1;

  /// Rozpoczyna nową partię: reset stanu, wybór pierwszego zadania.
  void startGame({
    required List<Player> players,
    required Level level,
    required List<Task> pool,
    int tasksPerPlayer = 10,
  }) {
    assert(players.length == 2, 'Gra jest dla dokładnie 2 graczy');
    _players = players;
    _level = level;
    _pool = pool;
    _tasksPerPlayer = tasksPerPlayer;
    _currentPlayerIndex = 0;
    for (final p in _players) {
      p.score = 0;
      p.doneCount = 0;
      p.usedTaskIds.clear();
    }
    _drawNextTask();
    notifyListeners();
  }

  /// Losuje kolejne zadanie dla bieżącego aktora i oznacza je jako użyte.
  void _drawNextTask() {
    final task = selectTask(
      pool: _pool,
      actor: actor.gender,
      target: target.gender,
      usedByActor: actor.usedTaskIds,
      random: _random,
    );
    if (task != null) {
      actor.usedTaskIds.add(task.id);
    }
    _currentTask = task;
  }

  /// Zapisuje wynik bieżącego zadania, przelicza punkty i przechodzi dalej.
  void recordResult(TaskResult result) {
    switch (result) {
      case TaskResult.success:
        actor.score += 1;
        break;
      case TaskResult.fail:
        target.score += 1;
        break;
      case TaskResult.refuse:
        target.score += 2;
        break;
    }
    actor.doneCount += 1;
    _advanceTurn();
    notifyListeners();
  }

  /// Przełącza turę na gracza, który nie osiągnął jeszcze N zadań.
  void _advanceTurn() {
    if (isGameOver) {
      _currentTask = null;
      return;
    }
    final otherIndex = 1 - _currentPlayerIndex;
    // Naprzemiennie, chyba że partner skończył już swoje N — wtedy
    // kolejne tury idą do bieżącego gracza (który ma jeszcze < N).
    if (_players[otherIndex].doneCount < _tasksPerPlayer) {
      _currentPlayerIndex = otherIndex;
    }
    _drawNextTask();
  }

  /// Gra kończy się, gdy oboje wykonali po N zadań.
  bool get isGameOver =>
      _players.isNotEmpty &&
      _players.every((p) => p.doneCount >= _tasksPerPlayer);

  /// Zwycięzca (wyższy wynik) lub `null` przy remisie.
  Player? get winner {
    if (_players.length != 2) return null;
    if (_players[0].score == _players[1].score) return null;
    return _players[0].score > _players[1].score
        ? _players[0]
        : _players[1];
  }

  /// Przegrany (niższy wynik) lub `null` przy remisie — do przypomnienia fantazji.
  Player? get loser {
    final w = winner;
    if (w == null) return null;
    return _players.firstWhere((p) => p != w);
  }
}
