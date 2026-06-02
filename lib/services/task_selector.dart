import 'dart:math';

import '../models/gender.dart';
import '../models/task.dart';

/// Czysta logika wyboru zadania — łatwa do testów jednostkowych.
///
/// Filtruje pulę po płci aktora i partnera, wybiera losowo zadanie,
/// które nie zostało jeszcze użyte przez danego gracza. Gdy wszystkie
/// pasujące zadania są już zużyte — stosuje **łagodny reset** (czyści
/// oznaczenia użytych z bieżącej puli i losuje ponownie), więc gra nigdy
/// się nie zacina.
///
/// `usedByActor` jest modyfikowane w miejscu przy łagodnym resecie.
/// Zwraca `null` tylko gdy dla danej konfiguracji płci nie istnieje
/// ŻADNE pasujące zadanie.
Task? selectTask({
  required List<Task> pool,
  required Gender actor,
  required Gender target,
  required Set<String> usedByActor,
  Random? random,
}) {
  final eligible = pool
      .where((t) => t.matches(actor: actor, target: target))
      .toList();
  if (eligible.isEmpty) return null;

  var candidates = eligible.where((t) => !usedByActor.contains(t.id)).toList();

  if (candidates.isEmpty) {
    // Łagodny reset: czyścimy z użytych tylko ID należące do bieżącej puli
    // (po filtrze), zachowując ślady z innych poziomów/konfiguracji.
    final eligibleIds = eligible.map((t) => t.id).toSet();
    usedByActor.removeWhere(eligibleIds.contains);
    candidates = eligible;
  }

  final rng = random ?? Random();
  return candidates[rng.nextInt(candidates.length)];
}
