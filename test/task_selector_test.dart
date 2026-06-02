import 'dart:math';

import 'package:datedare/models/gender.dart';
import 'package:datedare/models/game_level.dart';
import 'package:datedare/models/task.dart';
import 'package:datedare/services/task_selector.dart';
import 'package:flutter_test/flutter_test.dart';

Task _task(
  String id, {
  GenderFilter actor = GenderFilter.any,
  GenderFilter target = GenderFilter.any,
  Pairing pairing = Pairing.any,
}) {
  return Task(
    id: id,
    level: Level.warmup,
    text: '$id: {actor} -> {target}',
    actorGender: actor,
    targetGender: target,
    pairing: pairing,
    tags: const [],
  );
}

void main() {
  group('selectTask — no-repeat per osoba', () {
    test('zadanie nie powtarza się dla gracza, dopóki pula niewyczerpana', () {
      final pool = [_task('a'), _task('b'), _task('c')];
      final used = <String>{};
      final rng = Random(1);

      final seen = <String>{};
      for (var i = 0; i < 3; i++) {
        final t = selectTask(
          pool: pool,
          actor: Gender.female,
          target: Gender.male,
          usedByActor: used,
          random: rng,
        );
        expect(t, isNotNull);
        // Symulacja kontrolera: po wyborze oznaczamy jako użyte.
        used.add(t!.id);
        expect(
          seen.contains(t.id),
          isFalse,
          reason: 'ID ${t.id} powtórzone przed wyczerpaniem puli',
        );
        seen.add(t.id);
      }
      expect(seen, {'a', 'b', 'c'});
    });

    test('zadanie użyte przez gracza A nadal może paść u gracza B', () {
      final pool = [_task('a')];
      final usedA = <String>{'a'};
      final usedB = <String>{};

      // Dla A jedyne zadanie jest użyte → łagodny reset i ponowny zwrot.
      final forA = selectTask(
        pool: pool,
        actor: Gender.female,
        target: Gender.male,
        usedByActor: usedA,
        random: Random(0),
      );
      expect(forA!.id, 'a');

      // Dla B zbiór jest własny i pusty → zadanie dostępne od razu.
      final forB = selectTask(
        pool: pool,
        actor: Gender.female,
        target: Gender.male,
        usedByActor: usedB,
        random: Random(0),
      );
      expect(forB!.id, 'a');
    });

    test('łagodny reset: po wyczerpaniu pula wraca w komplecie, brak null', () {
      final pool = [_task('a'), _task('b')];
      final used = <String>{'a', 'b'};

      final t = selectTask(
        pool: pool,
        actor: Gender.female,
        target: Gender.male,
        usedByActor: used,
        random: Random(0),
      );
      expect(t, isNotNull);
      // Po resecie usunięto z used ID należące do puli.
      expect(used.contains(t!.id), isFalse);
    });

    test('reset czyści tylko ID z bieżącej puli (po filtrze)', () {
      final pool = [_task('a')];
      // 'x' nie należy do puli po filtrze — nie powinno zniknąć.
      final used = <String>{'a', 'x'};

      selectTask(
        pool: pool,
        actor: Gender.female,
        target: Gender.male,
        usedByActor: used,
        random: Random(0),
      );
      expect(used.contains('x'), isTrue);
    });

    test('zwraca null gdy żadne zadanie nie pasuje do konfiguracji', () {
      final pool = [_task('m', target: GenderFilter.male)];
      final t = selectTask(
        pool: pool,
        actor: Gender.female,
        target: Gender.female, // target female, a zadanie wymaga male
        usedByActor: <String>{},
        random: Random(0),
      );
      expect(t, isNull);
    });
  });

  group('selectTask — filtr płci', () {
    final pool = [
      _task('any'),
      _task('toFemale', target: GenderFilter.female),
      _task('toMale', target: GenderFilter.male),
      _task('byFemale', actor: GenderFilter.female),
      _task('byMale', actor: GenderFilter.male),
      _task('same', pairing: Pairing.same),
      _task('different', pairing: Pairing.different),
    ];

    Set<String> eligibleIdsFor(Gender actor, Gender target) {
      final ids = <String>{};
      final used = <String>{};
      // Wielokrotne losowanie zbiera całą dozwoloną pulę (z resetami).
      for (var i = 0; i < 200; i++) {
        final t = selectTask(
          pool: pool,
          actor: actor,
          target: target,
          usedByActor: used,
          random: Random(i),
        );
        if (t == null) break;
        ids.add(t.id);
        used.add(t.id);
      }
      return ids;
    }

    test('K+M (różne płcie)', () {
      final ids = eligibleIdsFor(Gender.female, Gender.male);
      expect(ids, {'any', 'toMale', 'byFemale', 'different'});
    });

    test('M+K (różne płcie)', () {
      final ids = eligibleIdsFor(Gender.male, Gender.female);
      expect(ids, {'any', 'toFemale', 'byMale', 'different'});
    });

    test('K+K (ta sama płeć)', () {
      final ids = eligibleIdsFor(Gender.female, Gender.female);
      expect(ids, {'any', 'toFemale', 'byFemale', 'same'});
    });

    test('M+M (ta sama płeć)', () {
      final ids = eligibleIdsFor(Gender.male, Gender.male);
      expect(ids, {'any', 'toMale', 'byMale', 'same'});
    });
  });
}
