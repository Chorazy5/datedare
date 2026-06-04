import 'package:datedare/models/gender.dart';
import 'package:datedare/models/game_level.dart';
import 'package:datedare/services/task_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Atrapa AssetBundle: zwraca treść tylko dla zarejestrowanych ścieżek.
class _FakeBundle extends AssetBundle {
  _FakeBundle(this.assets);
  final Map<String, String> assets;

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final value = assets[key];
    if (value == null) throw Exception('Brak assetu: $key');
    return value;
  }

  @override
  Future<ByteData> load(String key) => throw UnimplementedError();
}

void main() {
  const oneTaskJson = '''
  [
    {
      "id": "w_001",
      "level": "warmup",
      "text": "{actor} -> {target}",
      "actorGender": "any",
      "targetGender": "any",
      "pairing": "any"
    }
  ]
  ''';

  test(
    'loadLevel wraca do EN, gdy treść w wybranym języku nie istnieje',
    () async {
      // Tylko angielska treść jest dostępna; żądamy polskiej.
      final bundle = _FakeBundle({
        'assets/content/en/warmup.json': oneTaskJson,
      });
      final repo = TaskRepository(bundle: bundle, language: 'pl');

      final tasks = await repo.loadLevel(Level.warmup);

      expect(tasks, hasLength(1));
      expect(tasks.single.id, 'w_001');
    },
  );

  test('loadLevel rzuca, gdy brak treści w żadnym języku', () async {
    final repo = TaskRepository(bundle: _FakeBundle({}), language: 'pl');
    expect(() => repo.loadLevel(Level.warmup), throwsA(isA<Exception>()));
  });

  test('parseTasks parsuje poprawny JSON listy zadań', () {
    const raw = '''
    [
      {
        "id": "w_001",
        "level": "warmup",
        "text": "{actor} -> {target}",
        "actorGender": "any",
        "targetGender": "female",
        "pairing": "different",
        "tags": ["a", "b"]
      }
    ]
    ''';
    final tasks = TaskRepository.parseTasks(raw);
    expect(tasks, hasLength(1));
    final t = tasks.first;
    expect(t.id, 'w_001');
    expect(t.level, Level.warmup);
    expect(t.actorGender, GenderFilter.any);
    expect(t.targetGender, GenderFilter.female);
    expect(t.pairing, Pairing.different);
    expect(t.tags, ['a', 'b']);
  });

  test('parseTasks obsługuje brak tags (pusta lista)', () {
    const raw = '''
    [
      {
        "id": "x",
        "level": "hot",
        "text": "t",
        "actorGender": "male",
        "targetGender": "any",
        "pairing": "any"
      }
    ]
    ''';
    final tasks = TaskRepository.parseTasks(raw);
    expect(tasks.single.tags, isEmpty);
    expect(tasks.single.level, Level.hot);
  });
}
