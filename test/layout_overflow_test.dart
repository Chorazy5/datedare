import 'package:datedare/l10n/app_localizations.dart';
import 'package:datedare/models/game_level.dart';
import 'package:datedare/models/gender.dart';
import 'package:datedare/models/player.dart';
import 'package:datedare/models/task.dart';
import 'package:datedare/screens/age_gate_screen.dart';
import 'package:datedare/screens/game_end_screen.dart';
import 'package:datedare/screens/game_play_screen.dart';
import 'package:datedare/screens/home_screen.dart';
import 'package:datedare/screens/setup_screen.dart';
import 'package:datedare/services/interstitial_ad_service.dart';
import 'package:datedare/services/settings_service.dart';
import 'package:datedare/state/game_controller.dart';
import 'package:datedare/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Hardening: kluczowe ekrany nie mogą rzucać overflow przy dużej czcionce
/// systemowej i małym ekranie. Pompujemy je przy `textScaler` 2.0 na ekranie
/// 320×480 i sprawdzamy brak wyjątku (RenderFlex overflow → takeException).

List<Task> _pool(int n) => [
  for (var i = 0; i < n; i++)
    Task(
      id: 't$i',
      level: Level.warmup,
      text:
          'Bardzo dlugie zadanie numer $i, ktore zajmuje sporo miejsca '
          'na ekranie i sprawdza zawijanie tekstu {actor} oraz {target}.',
      actorGender: GenderFilter.any,
      targetGender: GenderFilter.any,
      pairing: Pairing.any,
      tags: const [],
    ),
];

List<Player> _players() => [
  Player(name: 'Aleksandra', gender: Gender.female, fantasy: 'f1'),
  Player(name: 'Bartlomiej', gender: Gender.male, fantasy: 'f2'),
];

GameController _startedGame() =>
    GameController()
      ..startGame(players: _players(), level: Level.warmup, pool: _pool(30));

GameController _finishedGame() {
  final c = GameController()
    ..startGame(
      players: _players(),
      level: Level.warmup,
      pool: _pool(30),
      tasksPerPlayer: 1,
    );
  c.recordResult(TaskResult.success);
  c.recordResult(TaskResult.fail);
  assert(c.isGameOver);
  return c;
}

Future<void> _pumpScreen(
  WidgetTester tester,
  Widget screen, {
  GameController? controller,
}) async {
  tester.view.physicalSize = const Size(320, 480);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  SharedPreferences.setMockInitialValues({'adult_accepted': true});
  final settings = await SettingsService.create();

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsService>.value(value: settings),
        ChangeNotifierProvider<GameController>.value(
          value: controller ?? GameController(),
        ),
        Provider<InterstitialAdService>(create: (_) => InterstitialAdService()),
      ],
      child: MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.build(),
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2.0)),
            child: screen,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Home — brak overflow (duza czcionka, maly ekran)', (
    tester,
  ) async {
    await _pumpScreen(tester, const HomeScreen());
    expect(tester.takeException(), isNull);
  });

  testWidgets('AgeGate — brak overflow', (tester) async {
    await _pumpScreen(tester, const AgeGateScreen());
    expect(tester.takeException(), isNull);
  });

  testWidgets('Setup (Gracz 1 + nota) — brak overflow', (tester) async {
    await _pumpScreen(tester, const SetupScreen());
    expect(tester.takeException(), isNull);
  });

  testWidgets('GamePlay — brak overflow', (tester) async {
    await _pumpScreen(
      tester,
      const GamePlayScreen(),
      controller: _startedGame(),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('GameEnd — brak overflow', (tester) async {
    await _pumpScreen(
      tester,
      const GameEndScreen(),
      controller: _finishedGame(),
    );
    expect(tester.takeException(), isNull);
  });
}
