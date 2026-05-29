import 'gender.dart';

/// Gracz w jednej partii. `usedTaskIds` to nośnik funkcji no-repeat
/// per osoba — zbiór ID zadań, które już trafiły do tego gracza.
class Player {
  final String name;
  final Gender gender;
  final String fantasy;
  int score;
  int doneCount;
  final Set<String> usedTaskIds;

  Player({
    required this.name,
    required this.gender,
    required this.fantasy,
    this.score = 0,
    this.doneCount = 0,
    Set<String>? usedTaskIds,
  }) : usedTaskIds = usedTaskIds ?? <String>{};

  @override
  String toString() => 'Player($name, $gender, score=$score, done=$doneCount)';
}
