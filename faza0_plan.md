# Faza 0 — Przygotowanie (tooling + scaffolding projektu)

## Kontekst
Realizujemy **Fazę 0** z `plan.md`: postawienie środowiska Flutter na Androida i pusty,
uruchamialny szkielet aplikacji z działającą **testową** reklamą AdMob. Cel nadrzędny projektu
to nauka pełnego procesu publikacji na Google Play — nie sama treść gry.

Stan maszyny (sprawdzony 2026-05-27): katalog projektu jest pusty (tylko `plan.md`,
`instrukcje.txt`, `.claude/`). Zainstalowany jest **tylko Git**. Brakuje: Flutter, Dart, JDK,
Android Studio, Android SDK. Dostępny `winget` v1.28, ~45 GB wolnego miejsca.

**Decyzje (zatwierdzone):**
- Instalacja: **ja prowadzę komendami, Ty zatwierdzasz**; kroki GUI (kreator SDK, AVD, licencje) robisz sam wg instrukcji.
- Nazwa robocza: **DateDare**; applicationId: **`com.mchapps.datedare`** (org `com.mchapps`, project name `datedare`).
- Zarządzanie stanem: **Provider**.
- Test w Fazie 0: **emulator (AVD)**.

**Done dla Fazy 0:** szkielet uruchamia się na emulatorze; testowy baner AdMob widoczny;
`flutter doctor` zielony (poza Chrome/VS, które są opcjonalne); konto Play w trakcie weryfikacji.

---

## Część A — Toolchain (instalacja, ja prowadzę / Ty zatwierdzasz)

Kroki wymagające GUI lub nowego terminala oznaczone **[Ty]**.

1. **Flutter SDK** — klon stabilnej gałęzi (Git już jest):
   `git clone https://github.com/flutter/flutter.git -b stable C:\src\flutter`
2. **PATH** — dodanie `C:\src\flutter\bin` do PATH użytkownika
   (`[Environment]::SetEnvironmentVariable('Path', ... , 'User')`). **[Ty]** otwierasz NOWY terminal, by PATH zadziałał.
3. **Android Studio** — `winget install --id Google.AndroidStudio -e`.
4. **[Ty] Kreator SDK** — pierwsze uruchomienie Android Studio → SDK Manager pobiera:
   Android SDK Platform (najnowsze), Platform-Tools, Build-Tools, **Android Emulator**, system image.
   (Android Studio dostarcza też JBR/JDK — osobny JDK zwykle zbędny.)
5. **Licencje SDK** — `flutter doctor --android-licenses` (akceptacja).
6. **[Ty] AVD** — w Device Manager utwórz emulator (np. Pixel 7, API 34) i uruchom go raz.
7. **Weryfikacja** — `flutter doctor -v` aż sekcje Flutter + Android toolchain + emulator są zielone.
   (Chrome/Visual Studio dla web/desktop można pominąć.)

## Część B — Scaffolding projektu Flutter (ja, po zielonym `flutter doctor`)

8. **Utworzenie projektu w bieżącym katalogu** (nazwa katalogu ma myślniki — używamy poprawnej nazwy pakietu Dart):
   `flutter create --org com.mchapps --project-name datedare .`
   (działa w niepustym katalogu; `plan.md`/`instrukcje.txt` zostają).
9. **Zależności:** `flutter pub add provider google_mobile_ads shared_preferences intl`
   + `flutter pub add flutter_localizations --sdk flutter`.
10. **minSdk dla AdMob** — `google_mobile_ads` wymaga **minSdk ≥ 23**; ustaw w
    `android/app/build.gradle(.kts)` (jeśli domyślny `flutter.minSdkVersion` jest niższy).
11. **Struktura treści (data-driven, i18n × poziom)** — utwórz katalogi i puste/przykładowe pliki:
    - `assets/content/pl/warmup.json`, `.../hot.json`, `.../wild.json`
      (poziomy z planu: *Na rozgrzewkę* / *Robi się gorąco* / *Bez zahamowań*).
    - W każdym 1–2 przykładowe zadania w formacie z `plan.md` (sekcja „Przykładowy format zadania") — tylko by potwierdzić ładowanie; pełna pula to Faza 1.
    - Rejestracja `assets/content/` w `pubspec.yaml` (`flutter: assets:`).
12. **i18n scaffolding** — `l10n.yaml` (`arb-dir: lib/l10n`, `template-arb-file: app_pl.arb`,
    `output-localization-file: app_localizations.dart`), pliki `lib/l10n/app_pl.arb` i `app_en.arb`
    z 1 przykładowym kluczem; `generate: true` w `pubspec.yaml`; `flutter gen-l10n`.

## Część C — Spike AdMob (testowe ID, ja)

13. **AndroidManifest** (`android/app/src/main/AndroidManifest.xml`) — `<meta-data>`
    `com.google.android.gms.ads.APPLICATION_ID` = testowy app id Google
    `ca-app-pub-3940256099942544~3347511713`.
14. **main.dart** — `WidgetsFlutterBinding.ensureInitialized()` + `MobileAds.instance.initialize()`;
    prosty `Scaffold` z `BannerAd` na testowym unit id `ca-app-pub-3940256099942544/6300978111`.
15. **Uruchomienie** — `flutter run` na emulatorze; potwierdzenie że baner się renderuje.
16. **Lint** — `flutter analyze` bez błędów.

## Część D — Google Play Developer (tylko Ty, uruchom wcześnie)

17. **[Ty]** Załóż konto Google Play Developer (25 USD) — weryfikacja tożsamości trwa dni;
    start teraz, by nie blokować Fazy 2/3. (Nie wymaga gotowej aplikacji.)

---

## Pliki tworzone/modyfikowane (po `flutter create`)
- `pubspec.yaml` — zależności, `assets:`, `generate: true`.
- `l10n.yaml` (nowy), `lib/l10n/app_pl.arb`, `lib/l10n/app_en.arb` (nowe).
- `lib/main.dart` — init AdMob + baner testowy.
- `android/app/src/main/AndroidManifest.xml` — meta-data AdMob app id.
- `android/app/build.gradle(.kts)` — `minSdk` ≥ 23.
- `assets/content/pl/{warmup,hot,wild}.json` (nowe, przykładowe).

## Weryfikacja (Done Fazy 0)
1. `flutter doctor -v` — Flutter + Android toolchain + emulator zielone.
2. `flutter analyze` — czysto.
3. `flutter run` na uruchomionym AVD — aplikacja startuje, **testowy baner AdMob widoczny** u dołu, brak błędów w konsoli.
4. Konto Google Play Developer — założone, w trakcie weryfikacji.

## Uwagi / ryzyka Fazy 0
- PATH działa dopiero w **nowym** terminalu po kroku 2.
- Pierwsze `flutter run` długo buduje (Gradle pobiera zależności) — to normalne.
- Jeśli `flutter doctor` zgłosi brak JDK, wskaż JBR Android Studio: `flutter config --jdk-dir "<ścieżka do jbr>"`.
- Treść zadań (pełna pula PL × 3 poziomy) NIE jest częścią Fazy 0 — to Faza 1; tu tylko przykłady do potwierdzenia ładowania.
