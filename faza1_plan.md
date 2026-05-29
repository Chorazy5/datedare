# Faza 1 (MVP) — silnik gry + funkcja „brak powtórzeń zadań per osoba"

## Kontekst

Aplikacja **DateDare** (Flutter, Android, gra dla par „prawda/wyzwanie", pass-and-play, offline) ma za sobą Fazę 0: działa szkielet z `HomePage` i banerem AdMob (testowy ID), i18n (`flutter_localizations` + `intl`) jest skonfigurowane, a w `pubspec.yaml` są już zależności `provider` i `shared_preferences` (dodane, lecz **nieużyte**). Treść to 6 przykładowych zadań w `assets/content/pl/{warmup,hot,wild}.json`. **Logika gry, modele danych i ekrany nie istnieją.**

Faza 1 buduje pełny rdzeń rozgrywki (Setup → Wybór poziomu → Rozgrywka → Koniec). Sercem tego planu jest jedna kluczowa cecha: **w trakcie jednej rozgrywki to samo zadanie nie może trafić do tego samego gracza dwa razy**. Zadania są oznaczane jako „użyte" **per gracz** — to samo zadanie może wystąpić u drugiej osoby, ale nie powtórzy się tej samej. Przy wyczerpaniu puli po filtrze stosujemy **łagodny reset** (gra nigdy się nie zacina). Treść na razie zostaje minimalna (silnik najpierw); pełną pulę 90+ zadań piszemy w osobnym kroku.

`plan.md` przewidywał pole `usedTaskIds` w `GameState` — niniejszy plan rozwija to do śledzenia **per gracz** (`Player.usedTaskIds`).

## Decyzje (potwierdzone)
- **Zakres no-repeat:** per osoba — każdy gracz ma własny zbiór `usedTaskIds`.
- **Wyczerpanie puli:** łagodny reset — gdy brak nieużytych zadań pasujących do filtra, czyścimy oznaczenia użytych dla tej puli danego gracza i losujemy ponownie.
- **Treść:** silnik najpierw — implementacja na obecnych przykładach + kilkunastu dosypanych zadań do grania/testów; pełna ekspansja później.
- **Reset użytych:** zbiory żyją tylko w obrębie jednej partii (nowa gra = czyste zbiory). Nie persystujemy ich w `shared_preferences`.

---

## Architektura (nowe pliki w `lib/`)

```
lib/
  models/
    gender.dart          # enum Gender {female, male} + GenderFilter {any, male, female} + Pairing {any, same, different}
    task.dart            # Task + fromJson + dopasowanie do filtra + podstawianie {actor}/{target}
    player.dart          # Player {name, gender, fantasy, score, doneCount, usedTaskIds}
    game_level.dart      # enum Level {warmup, hot, wild} + nazwa pliku/etykieta
  services/
    task_repository.dart # ładowanie + parsowanie JSON z assets (rootBundle)
    task_selector.dart   # CZYSTA logika: filtr płci + wybór losowy bez powtórek + łagodny reset
  state/
    game_controller.dart # ChangeNotifier: stan partii, tury, punktacja, użyte zadania
  screens/
    home_screen.dart     # ekran startowy (z banerem AdMob) → "Nowa gra"
    setup_screen.dart    # imiona + płeć K/M + fantazje obojga; walidacja kompletu danych
    level_select_screen.dart # 3 karty intensywności
    game_play_screen.dart    # zadanie z podstawionymi imionami + przyciski wyniku + licznik x/10 + pasek wyniku
    game_end_screen.dart     # zwycięzca/remis + przypomnienie fantazji przegranego
  widgets/
    banner_ad_widget.dart    # wydzielony baner AdMob (z obecnego main.dart) do reużycia
```

### Model danych
- **`Player`**: `String name`, `Gender gender`, `String fantasy`, `int score = 0`, `int doneCount = 0`, **`Set<String> usedTaskIds = {}`** — to jest nośnik funkcji no-repeat per osoba.
- **`Task`**: `id`, `level`, `text`, `GenderFilter actorGender`, `GenderFilter targetGender`, `Pairing pairing`, `List<String> tags`. Metody:
  - `bool matches({required Gender actor, required Gender target})` — sprawdza `actorGender`/`targetGender`/`pairing` (`same`/`different` liczone z płci obojga).
  - `String render({required String actor, required String target})` — podstawia `{actor}`/`{target}`.
- Enumy w `gender.dart` z parsowaniem `fromString` dla wartości JSON (`any|male|female`, `any|same|different`).

### Funkcja no-repeat (rdzeń) — `task_selector.dart`
Czysta funkcja, łatwa do testów jednostkowych:
```
Task? selectTask({
  required List<Task> pool,         // wszystkie zadania danego poziomu
  required Gender actor,
  required Gender target,
  required Set<String> usedByActor, // = currentPlayer.usedTaskIds
  Random? random,
}) {
  final eligible = pool.where((t) => t.matches(actor: actor, target: target));
  var candidates = eligible.where((t) => !usedByActor.contains(t.id)).toList();
  if (candidates.isEmpty) {           // łagodny reset puli
    usedByActor.removeWhere((id) => eligible.any((t) => t.id == id));
    candidates = eligible.toList();
  }
  if (candidates.isEmpty) return null; // brak jakichkolwiek zadań dla tej konfiguracji
  return candidates[(random ?? Random()).nextInt(candidates.length)];
}
```
- **Per osoba**: filtrujemy względem `usedByActor` = `usedTaskIds` aktualnego gracza. Drugi gracz ma własny zbiór, więc to samo zadanie może u niego wystąpić.
- **Łagodny reset**: czyścimy z użytych tylko ID należące do bieżącej puli (po filtrze), zachowując spójność, gdyby poziom się zmienił.
- `Random` wstrzykiwalny → deterministyczne testy.

### Sterowanie partią — `game_controller.dart` (ChangeNotifier)
- Pola: `List<Player> players` (2), `Level level`, `List<Task> pool`, `Task? currentTask`, `int currentPlayerIndex`, `int tasksPerPlayer = 10`.
- `startGame(players, level, pool)` → reset, `currentPlayerIndex = 0`, wybór pierwszego zadania.
- `Player get actor` / `Player get target`.
- `void drawNextTask()` → woła `selectTask(...)` z `actor.usedTaskIds`; po wyborze **dodaje `task.id` do `actor.usedTaskIds`** i ustawia `currentTask`; `notifyListeners()`.
- `void recordResult(TaskResult r)`:
  - `success` → `actor.score += 1`
  - `fail` → `target.score += 1`
  - `refuse` → `target.score += 2`
  - następnie `actor.doneCount += 1`, przełącz turę na gracza, który nie osiągnął jeszcze 10 (jeśli oboje <10 → naprzemiennie; jeśli jeden ma 10 → kolejne tury idą do drugiego), `drawNextTask()`.
- `bool get isGameOver` → oboje `doneCount >= tasksPerPlayer`.
- `Player? get winner` → wyższy `score`; równe = remis (`null`).

### Ekrany i nawigacja
- `main.dart`: owinięcie `MaterialApp` w `ChangeNotifierProvider(create: GameController())`; `home: HomeScreen`. Lokalizacje już podpięte — dodać `localizationsDelegates`/`supportedLocales` z wygenerowanego `AppLocalizations`.
- Przepływ przez `Navigator.push`: Home → Setup → LevelSelect → GamePlay → GameEnd (po grze powrót do Home / „zagraj ponownie").
- **GamePlay**: `Consumer<GameController>` — tekst zadania przez `currentTask.render(actor, target)`, licznik „Zadanie {actor.doneCount+1}/10", pasek wyników obu graczy, 3 przyciski (✓ wykonane / ✗ niewykonane / odmowa) wołające `recordResult`. Gdy `isGameOver` → przejście do GameEnd.
- **Setup**: blokada „Dalej" dopóki oba imiona niepuste i obie płcie wybrane (fantazja domyślnie wymagana wg plan.md).
- Zachować baner AdMob (`banner_ad_widget.dart`) na Home (i opcjonalnie GamePlay).

### i18n
- Rozszerzyć `lib/l10n/app_pl.arb` i `app_en.arb` o stringi UI (tytuły ekranów, etykiety przycisków wyniku, „Zadanie x/10", nazwy poziomów, komunikaty końca gry). Na start aktywne PL; EN może być częściowo uzupełnione/fallback do PL.
- Treść zadań pozostaje w JSON (osobno od stringów UI).

### Persystencja (minimalna, `shared_preferences`)
- Zapis wybranego języka oraz flagi akceptacji 18+. Pełny gate 18+ i polityka prywatności → Faza 2. Tu tylko lekki zapis/odczyt, by uruchomić warstwę `shared_preferences`.

### Treść (silnik najpierw)
- Dosypać do `assets/content/pl/{warmup,hot,wild}.json` po kilkanaście (~12–15) zadań neutralnych/łagodnych z wariantami płci (`any` + przykłady `male`/`female`/`same`/`different`), tak by dało się rozegrać pełną partię 10/osobę bez natychmiastowego resetu i przetestować filtr płci. **Pełna pikantna pula 30+/poziom — osobny krok po zaakceptowaniu silnika.**

---

## Pliki do utworzenia / zmiany
- **Nowe:** wszystkie pliki z drzewa `lib/models|services|state|screens|widgets` powyżej.
- **Zmiana:** `lib/main.dart` (provider + nawigacja + delegaty lokalizacji; wydzielenie banera).
- **Zmiana:** `lib/l10n/app_pl.arb`, `lib/l10n/app_en.arb` (stringi UI).
- **Zmiana:** `assets/content/pl/warmup.json`, `hot.json`, `wild.json` (dosypanie zadań testowych).
- **Nowe testy:** `test/` (poniżej).

## Testy (wg plan.md §5, akcent na no-repeat)
W `test/`:
- **`task_selector_test.dart`** — kluczowe dla funkcji:
  - dla danego gracza zadanie nie powtarza się, dopóki pula nie zostanie wyczerpana (kolejne losowania z wstrzykniętym `Random` dają unikalne ID);
  - **per osoba**: zadanie użyte przez gracza A nadal może paść u gracza B;
  - **łagodny reset**: po wyczerpaniu nieużytych pula wraca w komplecie, brak zwrotu `null` gdy istnieją zadania;
  - filtr płci: dla K+K / M+M / K+M zwraca **tylko** zadania zgodne z `actorGender`/`targetGender`/`pairing`.
- **`game_controller_test.dart`** — punktacja (✓ +1 aktor, ✗ +1 przeciwnik, odmowa +2 przeciwnik); koniec gry gdy oboje `doneCount==10`; poprawny zwycięzca i remis; licznik rośnie.
- **`task_render_test.dart`** — `{actor}`/`{target}` poprawnie podstawiane.
- **`task_repository_test.dart`** — ładowanie/parsowanie JSON per poziom.
- Zaktualizować `test/widget_test.dart` (obecny sprawdza tekst „DateDare", który zniknie z Home).

## Weryfikacja (end-to-end)
1. `flutter pub get` (po ewentualnych zmianach), `flutter gen-l10n` (lub `flutter run` regeneruje lokalizacje).
2. `flutter analyze` — bez błędów.
3. `flutter test` — wszystkie testy zielone (szczególnie `task_selector_test`).
4. `flutter run` na fizycznym Androidzie: pełna partia Home → Setup (imiona, płcie, fantazje) → wybór poziomu → 10 tur/osobę → ekran końca ze zwycięzcą i fantazją przegranego.
5. **Ręczny test no-repeat:** zagrać partię i zaobserwować, że temu samemu graczowi nie powtarza się zadanie (przy małej puli sprawdzić, że łagodny reset pozwala dograć do 10/osobę). Powtórzyć dla konfiguracji K+M, K+K, M+M.
6. Baner AdMob (testowy ID) nadal się wyświetla.
