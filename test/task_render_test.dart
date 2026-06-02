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
    expect(
      t.render(actor: 'Ala', target: 'Bob'),
      'Ala i jeszcze raz Ala dla Bob',
    );
  });

  test('podstawia zaimki partnera wg płci — męski', () {
    final t = task(
      '{actor}, pocałuj {go}, spójrz {mu} w {jego} oczy, zatańcz z {nim_n} '
      'i zrób to dla {niego} — myśląc o {nim}.',
    );
    expect(
      t.render(actor: 'Ala', targetGender: Gender.male),
      'Ala, pocałuj go, spójrz mu w jego oczy, zatańcz z nim '
      'i zrób to dla niego — myśląc o nim.',
    );
  });

  test('podstawia zaimki partnera wg płci — żeński', () {
    final t = task(
      '{actor}, pocałuj {go}, spójrz {mu} w {jego} oczy, zatańcz z {nim_n} '
      'i zrób to dla {niego} — myśląc o {nim}.',
    );
    expect(
      t.render(actor: 'Ala', targetGender: Gender.female),
      'Ala, pocałuj ją, spójrz jej w jej oczy, zatańcz z nią '
      'i zrób to dla niej — myśląc o niej.',
    );
  });

  test('odmienia formę czasownika wg płci wykonawcy {a|...}', () {
    final t = task('{actor}, powiedz, co {a|chciałbyś|chciałabyś} zrobić.');
    expect(
      t.render(actor: 'Ala', actorGender: Gender.male),
      'Ala, powiedz, co chciałbyś zrobić.',
    );
    expect(
      t.render(actor: 'Ala', actorGender: Gender.female),
      'Ala, powiedz, co chciałabyś zrobić.',
    );
  });

  test('odmienia formę czasownika wg płci partnera {t|...}', () {
    final t = task(
      '{actor}, wspomnij chwilę, gdy {t|zrobił|zrobiła} wrażenie.',
    );
    expect(
      t.render(actor: 'Ala', targetGender: Gender.male),
      'Ala, wspomnij chwilę, gdy zrobił wrażenie.',
    );
    expect(
      t.render(actor: 'Ala', targetGender: Gender.female),
      'Ala, wspomnij chwilę, gdy zrobiła wrażenie.',
    );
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
