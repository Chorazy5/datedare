import 'package:datedare/models/gender.dart';
import 'package:datedare/models/game_level.dart';
import 'package:datedare/models/task.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Task task(String text) => Task(
        id: 't',
        level: Level.warmup,
        text: text,
        actorGender: GenderFilter.any,
        targetGender: GenderFilter.any,
        pairing: Pairing.any,
        tags: const [],
      );

  test('podstawia {actor} i {target}', () {
    final t = task('{actor}, pocałuj {target}.');
    expect(t.render(actor: 'Ala', target: 'Bob'), 'Ala, pocałuj Bob.');
  });

  test('podstawia wiele wystąpień tego samego placeholdera', () {
    final t = task('{actor} i jeszcze raz {actor} dla {target}');
    expect(t.render(actor: 'Ala', target: 'Bob'),
        'Ala i jeszcze raz Ala dla Bob');
  });

  test('matches respektuje pairing same/different', () {
    final same = Task(
      id: 's',
      level: Level.warmup,
      text: '',
      actorGender: GenderFilter.any,
      targetGender: GenderFilter.any,
      pairing: Pairing.same,
      tags: const [],
    );
    expect(same.matches(actor: Gender.female, target: Gender.female), isTrue);
    expect(same.matches(actor: Gender.female, target: Gender.male), isFalse);
  });
}
