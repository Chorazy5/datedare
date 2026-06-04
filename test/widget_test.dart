import 'package:flutter/material.dart';
import 'package:datedare/main.dart';
import 'package:datedare/services/settings_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<DateDareApp> _buildApp() async {
  // Wymuszamy PL (zapisany wybór ma priorytet nad wykrywaniem systemu), by
  // asercje na polskich tekstach były deterministyczne niezależnie od hosta.
  SharedPreferences.setMockInitialValues({'language_code': 'pl'});
  final settings = await SettingsService.create();
  return DateDareApp(settings: settings);
}

/// Buduje aplikację i przechodzi przez bramę 18+ (pokazuje się przy każdym
/// starcie — nie jest utrwalana). Większość testów dotyczy ekranów za gate'em.
Future<void> _pumpHome(WidgetTester tester) async {
  await tester.pumpWidget(await _buildApp());
  await tester.pumpAndSettle();
  await tester.tap(find.text('Mam ukończone 18 lat — wejdź'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Gate 18+ startuje, gdy brak akceptacji; po wejściu → Home', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'language_code': 'pl'});
    final settings = await SettingsService.create();
    await tester.pumpWidget(DateDareApp(settings: settings));
    await tester.pumpAndSettle();

    // Najpierw gate, bez Home.
    expect(find.text('Treści dla dorosłych (18+)'), findsOneWidget);
    expect(find.text('Nowa gra'), findsNothing);

    // Potwierdzenie pełnoletności → przejście na Home.
    await tester.tap(find.text('Mam ukończone 18 lat — wejdź'));
    await tester.pumpAndSettle();

    expect(find.text('Nowa gra'), findsOneWidget);
    expect(find.text('Treści dla dorosłych (18+)'), findsNothing);
  });

  testWidgets('Home pokazuje tytuł i przycisk Nowa gra', (tester) async {
    await _pumpHome(tester);

    expect(find.text('DateDare'), findsWidgets);
    expect(find.text('Nowa gra'), findsOneWidget);
  });

  testWidgets('Setup jest sekwencyjny: najpierw Gracz 1, potem przekazanie', (
    tester,
  ) async {
    await _pumpHome(tester);

    await tester.tap(find.text('Nowa gra'));
    await tester.pumpAndSettle();

    // Krok 1: tylko Gracz 1, bez Gracza 2 (prywatność życzeń).
    expect(find.text('Gracz 1'), findsOneWidget);
    expect(find.text('Gracz 2'), findsNothing);

    // Wypełnij dane Gracza 1.
    await tester.enterText(find.byType(TextField).first, 'Ala');
    await tester.tap(find.text('Kobieta'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'moje życzenie');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dalej'));
    await tester.pumpAndSettle();

    // Krok 2: ekran przekazania telefonu.
    expect(find.text('Przekaż telefon'), findsOneWidget);

    await tester.tap(find.text('Przekazuję telefon'));
    await tester.pumpAndSettle();

    // Krok 3: formularz Gracza 2.
    expect(find.text('Gracz 2'), findsOneWidget);
    expect(find.text('Zaczynamy'), findsOneWidget);
  });

  testWidgets('Przełącznik języka zmienia UI na angielski', (tester) async {
    await _pumpHome(tester);

    // Domyślnie polski.
    expect(find.text('Nowa gra'), findsOneWidget);

    // Wejdź w Ustawienia.
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();

    // Przełącz na angielski.
    await tester.tap(find.text('Angielski'));
    await tester.pumpAndSettle();

    // Wróć na Home — teksty po angielsku.
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('New game'), findsOneWidget);
    expect(find.text('Nowa gra'), findsNothing);
  });
}
