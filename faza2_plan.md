# Faza 2 (Hardening) — compliance, reklamy produkcyjne, podpisywanie, build release

## Kontekst

**DateDare** (Flutter, Android, gra dla par „prawda/wyzwanie", pass-and-play, offline) ma za sobą **ukończoną Fazę 1**: pełny silnik gry (`GameController`), 6 ekranów (Home → Setup → LevelSelect → GamePlay → GameEnd + Settings), modele (`Player`, `Task`, enumy), no-repeat per osoba (`task_selector.dart`), i18n PL/EN, persystencja (`SettingsService`), baner AdMob na **testowym ID** oraz 7 plików testów.

Faza 2 doprowadza grę do stanu **gotowego do złożenia w Google Play**. To faza mieszana: część **kodowa/buildowa** (którą wdrażam) + część **ręczna w Play Console** (checklist do wykonania przez Ciebie). Cel nadrzędny z `plan.md` to **nauka pełnego procesu publikacji** — dlatego plan prowadzi krok po kroku, z wyraźnym podziałem „ja robię w kodzie" / „Ty robisz w konsoli".

Aktualne luki względem `plan.md` §Faza 2:
- Brak **pełnego gate 18+** (jest tylko lekka flaga `adultAccepted` w `SettingsService`, niereaktywna, nigdzie nie egzekwowana).
- Brak **UMP consent** (zgody reklamowe EOG/RODO).
- Reklamy na **testowym ID**, brak **interstitial**.
- Brak **polityki prywatności** i linku do niej.
- Brak **grafik** (ikona/splash to domyślne Fluttera).
- Release build podpisany **debug keystore** (`android/app/build.gradle.kts` linie 30–32, komentarz TODO); brak `key.properties`.

## Decyzje (potwierdzone w tej sesji)
- **Reklamy ID:** *config switch* — testowe ID w debug, placeholder produkcyjny w release; podmiana na prawdziwe ID gdy założysz konto AdMob. Minimalizuje ryzyko klikania własnych reklam.
- **Polityka prywatności:** hosting na **GitHub Pages** (przygotuję plik HTML PL+EN, Ty włączysz Pages).
- **Interstitial:** na **koniec partii** (przejście GameEnd → Home). Baner zostaje na Home + GamePlay.
- **Zakres:** pełny — kod + checklist Play Console.

---

## CZĘŚĆ A — Kod i build (implementuję ja)

### A1. Gate 18+ (egzekwowany na starcie)
- **`SettingsService` — uczynić flagę reaktywną:** przechowywać `bool _adultAccepted` jako pole (czytane z prefs w konstruktorze), a `setAdultAccepted` ma zapisywać do prefs **i** wołać `notifyListeners()` (obecnie zapisuje, ale nie powiadamia — `lib/services/settings_service.dart:41-44`).
- **Nowy ekran** `lib/screens/age_gate_screen.dart`: pełnoekranowy komunikat „Treści dla dorosłych (18+)", krótka informacja o charakterze gry, przyciski **„Mam ukończone 18 lat — wejdź"** (→ `setAdultAccepted(true)`) i **„Wyjdź"** (`SystemNavigator.pop()`). Link do polityki prywatności (patrz A3).
- **Routing w `main.dart`:** zamiast `home: const HomeScreen()` użyć `home:` zależnego od `settings.adultAccepted` → `AgeGateScreen` gdy `false`, w przeciwnym razie `HomeScreen`. Dzięki reaktywności `SettingsService` (Consumer już owija `MaterialApp`, `lib/main.dart:29`) po akceptacji nastąpi automatyczne przejście.
- **i18n:** nowe stringi w `lib/l10n/app_pl.arb` + `app_en.arb` (tytuł gate, treść ostrzeżenia, etykiety przycisków, link polityki).

### A2. UMP consent + reklamy (config switch + interstitial)
- **Nowy plik `lib/ad_config.dart`** — centralna konfiguracja ID:
  ```dart
  const bool kUseTestAds = !kReleaseMode; // foundation.dart
  // Banner / Interstitial / App ID: test gdy kUseTestAds, w innym razie placeholder 'ca-app-pub-XXXXXXXX/...'
  ```
  Eksponuje gettery `bannerAdUnitId`, `interstitialAdUnitId`. Test ID: banner `.../6300978111`, interstitial `.../1033173712`.
- **`banner_ad_widget.dart`:** zastąpić stałą `testBannerAdUnitId` odwołaniem do `AdConfig.bannerAdUnitId` (`lib/widgets/banner_ad_widget.dart:10,25`).
- **Nowy serwis `lib/services/consent_service.dart`** — UMP przez `google_mobile_ads` (`ConsentInformation`, `ConsentForm`): `requestConsentInfoUpdate` → jeśli wymagane, `loadAndShowConsentFormIfRequired`. Wywoływany w `main()` **przed** `MobileAds.instance.initialize()` (`lib/main.dart:11-12`). Tester debug: dodać `ConsentDebugSettings` z test device ID (komentarz jak ustawić).
- **Nowy serwis `lib/services/interstitial_ad_service.dart`** — `loadAd()` (preload `InterstitialAd` z `AdConfig.interstitialAdUnitId`), `showThenNavigate(VoidCallback onDone)` z `FullScreenContentCallback` (po zamknięciu/niepowodzeniu wykonaj `onDone`, potem preload kolejnej). Bezpieczny fallback: gdy reklama niezaładowana, od razu `onDone()`.
- **Wpięcie interstitial:** w `lib/screens/game_end_screen.dart` przycisk powrotu do Home wywołuje `interstitial.showThenNavigate(() => Navigator...popUntil(home))`. Preload przy wejściu na GameEnd lub starcie partii. Baner bez zmian.
- **AndroidManifest:** `APPLICATION_ID` (`AndroidManifest.xml:29-30`) zostaje testowy do czasu konta; dodać komentarz „swap na prod App ID razem z unit IDs w `ad_config.dart`".

### A3. Polityka prywatności (treść + link)
- **Nowy plik `docs/privacy-policy.html`** (PL + EN w jednym dokumencie): jakie dane zbiera AdMob (identyfikatory reklamowe), zgody UMP, brak kont/serwera, kontakt e-mail, data. Treść dopasowana do gry offline z reklamami.
- **GitHub Pages:** plik w `docs/` → URL `https://<user>.github.io/<repo>/privacy-policy.html` (kroki w checklist B).
- **Link w aplikacji:** dodać `url_launcher` do `pubspec.yaml`; w `lib/screens/settings_screen.dart` i na `AgeGateScreen` pozycja „Polityka prywatności" otwierająca URL. URL trzymany jako stała (np. w `ad_config.dart` lub nowej `app_links.dart`).

### A4. Grafiki (przez tooling)
- **`flutter_launcher_icons`** (dev dep) + sekcja konfiguracji w `pubspec.yaml`; źródłowa ikona `assets/icon/icon.png` (1024×1024 — przygotuję placeholder/prosty motyw, Ty możesz podmienić). Generacja: `dart run flutter_launcher_icons`.
- **`flutter_native_splash`** (dev dep) + konfiguracja (kolor tła + logo). Generacja: `dart run flutter_native_splash:create`.
- **`android:label`** w `AndroidManifest.xml:3` zmienić z `datedare` na `DateDare`.
- **Zrzuty ekranu + opis sklepu** = część ręczna (checklist B) — bez słów-zapalników („porn/explicit/sex").

### A5. Podpisywanie + build release
- **Wygenerować keystore** (`keytool`, komenda w checklist — Ty uruchamiasz, bo wymaga hasła interaktywnie).
- **`android/key.properties`** (NIE commitować — dopisać do `.gitignore`): `storeFile`, `storePassword`, `keyAlias`, `keyPassword`.
- **`android/app/build.gradle.kts`:** wczytać `key.properties`, dodać `signingConfigs { create("release") {...} }`, ustawić `buildTypes.release.signingConfig = signingConfigs.getByName("release")` (zastępując debug, `build.gradle.kts:28-34`).
- **minSdk:** AdMob 8.x / UMP wymaga `minSdk ≥ 23` — jeśli `flutter.minSdkVersion` < 23, ustawić jawnie `minSdk = 23` (`build.gradle.kts:22`).
- **Play App Signing:** wyjaśnione w checklist (Google przejmuje klucz upload).

### A6. Testy + analiza (wg `plan.md` §5)
- Uzupełnić luki w `test/`:
  - **„brak głodu zadań"** — dla K+K, M+M, K+M pula po filtrze ma **≥10 zadań/osobę** bez powtórek (rozszerzyć `content_pool_test.dart` o realne JSON-y wszystkich poziomów).
  - **fallback PL** — przy braku tłumaczenia treść wraca do PL (`task_repository_test.dart`).
  - **gate 18+ (widget)** — przy `adultAccepted=false` startuje `AgeGateScreen`; po akceptacji → `HomeScreen`.
  - **interstitial fallback** — gdy reklama niezaładowana, `onDone` wykonuje się natychmiast (logika serwisu, bez realnej reklamy).
  - Zaktualizować istniejące widget-testy o nowy routing przez gate.
- **`flutter analyze`** czysty; **`flutter test`** zielony.

---

## CZĘŚĆ B — Play Console & konto (wykonujesz Ty, checklist)

> Te kroki wykonujesz w przeglądarce/CLI — w planie są jako lista kontrolna. Podpowiem komendy i wartości formularzy.

1. **Konto AdMob (produkcja):** załóż aplikację w AdMob, utwórz jednostki **banner** + **interstitial**, skopiuj App ID i unit IDs → wkleję do `ad_config.dart` (release) + `AndroidManifest.xml`.
2. **GitHub repo + Pages:** `git init` (repo jeszcze nie jest gitem!), commit, push na GitHub, włącz Pages ze źródłem `/docs` → zanotuj URL polityki → wkleję do aplikacji.
3. **Keystore:** uruchom `keytool` (komenda w sekcji weryfikacji), zapisz `key.properties` bezpiecznie (kopia poza repo!).
4. **Play Console — utwórz aplikację:** nazwa, język domyślny PL, kategoria, deklaracja 18+.
5. **IARC content rating:** wypełnij ankietę uczciwie (treść sugestywna dla dorosłych, brak nagości w grafikach).
6. **Data Safety form:** zadeklaruj zbieranie identyfikatorów reklamowych przez AdMob; podaj URL polityki.
7. **Store listing:** opis (bez słów-zapalników), ikona (z A4), min. zrzuty ekranu, grafika promocyjna.
8. **Play App Signing:** zaakceptuj przy pierwszym uploadzie aab.
9. **Internal testing:** wgraj `aab`, dodaj siebie jako testera, sprawdź instalację.
10. **Testerzy 12×14 dni:** zwerbuj ≥12 testerów (wymóg nowych kont przed produkcją) — zacznij wcześnie (Faza 3).

---

## Pliki do utworzenia / zmiany

**Nowe (kod):**
- `lib/ad_config.dart` — config switch ID reklam + URL polityki.
- `lib/screens/age_gate_screen.dart` — gate 18+.
- `lib/services/consent_service.dart` — UMP consent.
- `lib/services/interstitial_ad_service.dart` — interstitial na koniec partii.

**Nowe (zasoby/docs):**
- `docs/privacy-policy.html` — polityka PL+EN (GitHub Pages).
- `assets/icon/icon.png` — źródło ikony.

**Zmiana:**
- `lib/main.dart` — UMP przed init reklam; routing gate ↔ home; provider interstitial.
- `lib/services/settings_service.dart` — reaktywna flaga `adultAccepted`.
- `lib/widgets/banner_ad_widget.dart` — ID z `AdConfig`.
- `lib/screens/game_end_screen.dart` — interstitial przy powrocie do Home.
- `lib/screens/settings_screen.dart` — link do polityki.
- `lib/l10n/app_pl.arb`, `app_en.arb` — nowe stringi (gate, polityka).
- `pubspec.yaml` — `url_launcher`; dev: `flutter_launcher_icons`, `flutter_native_splash`; sekcja ikony/splash; asset `assets/icon/`.
- `android/app/build.gradle.kts` — signingConfigs release + key.properties + minSdk≥23.
- `android/app/src/main/AndroidManifest.xml` — `android:label="DateDare"`, komentarz o swapie App ID.
- `.gitignore` — `key.properties`, `*.jks`/`*.keystore`.
- Testy w `test/` (sekcja A6).

---

## Weryfikacja (end-to-end)

1. `flutter pub get` → `dart run flutter_launcher_icons` → `dart run flutter_native_splash:create`.
2. `flutter gen-l10n` (lub `flutter run` regeneruje lokalizacje).
3. `flutter analyze` — **bez błędów/ostrzeżeń**.
4. `flutter test` — **wszystkie zielone** (gate, głód zadań, fallback PL, interstitial fallback).
5. `flutter run` na fizycznym Androidzie (debug):
   - Pierwsze uruchomienie → **gate 18+**; „Wyjdź" zamyka, „Wejdź" → Home; po restarcie aplikacji gate się **nie** pokazuje (flaga zapisana).
   - **UMP**: w EOG/test-geografii pojawia się formularz zgody przed reklamami.
   - Baner testowy na Home i GamePlay; po zakończeniu partii **interstitial** (testowy) → powrót do Home.
   - Link „Polityka prywatności" otwiera URL w przeglądarce.
6. **Keystore + release build** (Ty uruchamiasz keytool):
   ```
   keytool -genkey -v -keystore datedare-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
   → utwórz `android/key.properties` → `flutter build appbundle --release` przechodzi i tworzy `build/app/outputs/bundle/release/app-release.aab`.
7. Sanity: zainstaluj release na telefonie (`flutter install --release` lub z aab) — gate, reklamy (testowe), interstitial działają.
8. Po stronie konta (część B): polityka pod publicznym URL, IARC i Data Safety wypełnione, `aab` wgrany do **Internal testing**.

**Done (zgodnie z `plan.md`):** `flutter build appbundle` przechodzi; testy zielone; `flutter analyze` czysty; gate 18+ i polityka gotowe; reklamy z config switch + UMP; formularze Play wypełnione (checklist B). Podmiana ID test→prod = jedna edycja `ad_config.dart` + manifest, gdy konto AdMob gotowe.
