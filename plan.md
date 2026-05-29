# Plan — gra dla par (Android, Flutter)

## Decyzje zatwierdzone (skrót)
Flutter · Android na start · pass-and-play (jeden telefon, offline, bez kont) · treść PL, architektura i18n-ready + przełącznik języka · monetyzacja AdMob · publikowana treść „pikantna, ale nie dosłowna" (zgodność z AdMob) · płeć K/M steruje doborem zadań (pary hetero i jednopłciowe) · koniec gry przez **licznik zadań** (10/osobę, ~1h), bez timera · punktacja: ✓ +1 wykonującemu, ✗ +1 przeciwnikowi, odmowa +2 przeciwnikowi.

## Struktura poziomów

Oś = **intensywność („temperatura")**, nie numer randki (odporne na „która to randka", czysto mapuje się na rating sklepu).

| Poziom | Nazwa | Podtytuł (kontekst) | Charakter treści | Granica |
|---|---|---|---|---|
| 1 | **Na rozgrzewkę** 🙂 | „Świetne na pierwszą randkę" | Przełamanie lodów, komplementy, delikatny dotyk, śmiech | W pełni AdMob-safe |
| 2 | **Robi się gorąco** 🔥 | „Gdy już się znacie" | Flirt, pocałunki, sugestywne, ale bez dosłowności | AdMob-safe (sugestywne) |
| 3 | **Bez zahamowań** 🌶️ | „Dla odważnych par" | Najmocniejsze w granicy Google Play 18+ / AdMob | Linia graniczna — kalibrowana |

---

## 1) Streszczenie problemu
Budujesz i chcesz jak najszybciej opublikować na Google Play prostą, **offline'ową, tekstową grę dla par we Flutterze** (Android na start). To gra turowa „prawda/wyzwanie" dla **jednego telefonu podawanego między partnerów**: oboje podają imię, płeć (K/M) i „fantazję dla przegranego", wybierają poziom intensywności i naprzemiennie wykonują **losowane zadania dopasowane do płci obojga**, zbierając punkty. Grę kończy **licznik zadań** (≈10/osobę → ~1h), nie zegar. Treść rośnie od delikatnej do mocnej (w granicy akceptowalnej przez sklep i AdMob), trzymana w plikach (i18n- i intensywność-ready). **Cel nadrzędny: nauka pełnego procesu publikacji**; przychód reklamowy drugorzędny. Główne niewiadome to polityki sklepu wobec treści 18+ i zgodność z AdMob.

## 2) Opcje rozwiązania

| Opcja | Plusy | Minusy | Ryzyko | Kiedy wybrać |
|---|---|---|---|---|
| **A. Flutter offline, treść „pikantna nie dosłowna", AdMob** | Najszybsza publikacja; AdMob działa; jeden codebase; pełny cel nauki | Poziom 3 łagodniejszy niż „wprost erotyczny" | **Niskie** | Priorytet: przejść proces i mieć działające reklamy ⭐ |
| **B. Flutter offline, treść wprost erotyczna, sieć reklam dla dorosłych** | Pełna „sprośność" | AdMob odpada; adult-ad sieci słabe na Androida; wyższe ryzyko odrzucenia Play | **Wysokie** | Gdy mocna treść > łatwa publikacja |
| **C. Flutter offline, mocna treść, BEZ reklam na razie** | Pełna treść; brak konfliktu z AdMob | Brak nauki monetyzacji; reklamy później | **Średnie** | Gdy reklamy chcesz odłożyć |

## 3) Rekomendacja
**Opcja A**, z architekturą data-driven: treść w plikach, a w wersji *opublikowanej* poziom „Bez zahamowań" trzymany w granicy „sugestywne, nie dosłowne" (akceptowalnej przez Google Play 18+ i AdMob). Mocniejszą pulę możesz trzymać „w szufladzie" na przyszłość — zmiana pliku, nie aplikacji. Powód: Twój cel to **szybkie przejście procesu i nauka**. Opcja A daje działającą publikację, działające reklamy i pełen cykl deweloperski bez walki z politykami. Opcja B niemal gwarantuje problemy z AdMob i podnosi ryzyko odrzucenia (spowalnia naukę). Opcja C pozbawia Cię nauki integracji monetyzacji. Rozdzielenie treści od kodu sprawia, że i „temperatura" zadań, i język to później kwestia pliku. Krótko: A = najwięcej nauki przy najmniejszym tarciu, a decyzję o mocniejszej treści odkładasz bez kosztu architektonicznego.

## 4) Plan wdrożenia

### Faza 0 — Przygotowanie (tooling, decyzje, spike)
**Kroki:**
- Instalacja Flutter SDK + Android Studio + emulator; `flutter doctor` zielony.
- `flutter create`; uruchomienie szkieletu na fizycznym Androidzie (tryb dev).
- Założenie konta **Google Play Developer (25$)** — uruchom wcześnie (weryfikacja tożsamości trwa).
- Decyzje techniczne: i18n (`flutter_localizations` + `intl`); struktura treści (JSON per język × poziom w `assets/`); zarządzanie stanem (np. `provider`/`riverpod` — proste).
- Spike: `google_mobile_ads` z **testowym** ID — potwierdzenie, że banner się wyświetla.

**Done:** szkielet działa na telefonie; konto Play w weryfikacji; testowa reklama widoczna.

### Faza 1 — MVP
**Kroki:**
- **Model danych:** `Player {name, gender}`, `Task {id, level, text, actorGender, targetGender, pairing, tags}`, `GameState {players, level, tasksPerPlayer=10, doneCount per player, scores, usedTaskIds}`.
- **Ekrany:** Setup (imiona + płeć K/M + fantazje) → Wybór poziomu (3 intensywności) → Rozgrywka → Koniec gry.
- **Pętla tury:** wybór losowego zadania **przefiltrowanego po płci obojga** → wyświetlenie z podstawionymi imionami (`{actor}`/`{target}`) → przyciski wyniku → punktacja → następna tura.
- **Koniec gry:** gdy oboje wykonali N=10 zadań → zwycięzca (lub remis) + przypomnienie fantazji wygranego.
- **Licznik:** „Zadanie 4/10" + pasek wyniku (bez zegara).
- **Treść:** 3 poziomy po polsku; baza zadań **neutralnych płciowo** (`any`) + zadania genderowo-specyficzne pisane **symetrycznie** (K→M, M→K, K→K, M→M), by każda para miała komplet bez „głodu zadań" przy 10/osobę.
- **i18n:** cały tekst UI + treści przez warstwę lokalizacji; przełącznik języka w ustawieniach (na start tylko PL).
- **Persystencja:** wybrany język + zgoda 18+ w `shared_preferences`.

**Done:** pełna partia od startu do zwycięzcy na telefonie, dla każdej konfiguracji płci; treść z plików; przełącznik języka działa.

### Faza 2 — Hardening (testy, perf, security, compliance)
**Kroki:**
- Testy jednostkowe i widgetowe (sekcja 5).
- **Gate 18+** na starcie + **polityka prywatności** (wymagana przez Play — AdMob/Crashlytics zbierają dane, mimo że gra offline).
- **IARC content rating** + **Data Safety form** w Play Console (uczciwie: treść sugestywna dla dorosłych).
- Podmiana testowych ID reklam na **produkcyjne**; **Google UMP consent** (zgody reklamowe w EOG).
- Grafiki: ikona, splash, zrzuty, opis (bez słów-zapalników typu „porn/explicit/sex").
- **Play App Signing**; build `aab` release; `flutter analyze` czysty.

**Done:** `flutter build appbundle` przechodzi; testy zielone; formularze Play wypełnione; gate 18+ i polityka gotowe.

### Faza 3 — Rollout i iteracje
**Kroki:**
- **Internal testing** → **Closed testing** (dla nowych kont Google wymóg: **≥12 testerów przez 14 dni** przed produkcją — zwerbuj wcześnie).
- Zbiórka feedbacku, poprawki treści/UX.
- **Production** rollout etapowy (20% → 100%).
- Monitoring odrzuceń/ostrzeżeń AdMob; iteracja treści jeśli reklamy ograniczone.

**Done:** aplikacja na produkcji, reklamy serwują — pełny cykl release przerobiony (cel nauki osiągnięty).

## 5) Testy i jakość (minimalny zestaw)
- **Punktacja:** ✓ → +1 wykonującemu; ✗ → +1 przeciwnikowi; odmowa → +2 przeciwnikowi.
- **Koniec gry przez licznik zadań:** kończy się gdy **oboje** wykonali N=10 (nie czas); poprawny zwycięzca; **remis** przy równych punktach.
- **Dobór wg płci:** dla K+K, M+M, K+M losowanie zwraca **tylko** zadania zgodne z `actorGender`/`targetGender`/`pairing`.
- **Brak „głodu zadań":** dla każdej konfiguracji płci pula po filtrze ma **≥ 10 zadań/osobę** bez powtórek w sesji.
- **Szablony:** `{actor}`/`{target}` poprawnie podstawiają imiona; brak błędów rodzaju gramatycznego (warianty K/M lub formy neutralne).
- **Treść:** poprawne ładowanie/parsowanie plików per poziom/język; fallback do PL przy braku tłumaczenia.
- **Widget:** Setup → Gra → Koniec; blokada startu bez kompletu danych; licznik „x/10" rośnie poprawnie.
- **Smoke** na fizycznym Androidzie + reklama testowa; **lint** `flutter analyze` bez błędów.

## 6) Observability i operacje
- **Diagnostyka:** Firebase Crashlytics (crash-free rate); opcjonalnie Analytics: start partii, wybór poziomu, koniec partii, klik reklamy.
- **Metryki sklepowe/reklamowe:** Play Console (instalacje, ANR/crash rate, oceny); AdMob (wyświetlenia, eCPM, **match rate** — niski = treść uznana za adult → sygnał ostrzegawczy).
- **Config „temperatury" i reklam:** poziom mocy zadań i widoczność reklam sterowane configiem (lokalny plik teraz; Firebase Remote Config później) → zdalne złagodzenie treści bez nowego wydania.
- **Rollback:** rollout etapowy + trzymanie poprzedniego działającego `aab`; wstrzymanie rolloutu w Play Console przy lawinie crashy.
- **Incydent w 5 min:** Crashlytics (stacktrace) + Play pre-launch report + zdarzenia Analytics wokół crasha.

## 7) Ryzyka i mitigacje
1. **AdMob blokuje reklamy przy treści 18+** → publikowaną treść trzymać „sugestywną, nie dosłowną"; monitorować match rate; config do złagodzenia.
2. **Odrzucenie ratingu/polityki Play** → uczciwa ankieta IARC, gate 18+, brak nagości w grafikach/opisie, brak słów-zapalników w listingu.
3. **Wymóg 12 testerów × 14 dni (nowe konto)** → zwerbuj testerów wcześnie; wlicz 2 tygodnie w harmonogram.
4. **Brak polityki prywatności mimo offline** → AdMob/Crashlytics zbierają dane → przygotuj politykę + Data Safety form.
5. **Zgody RODO/UMP (EOG)** → wdróż Google UMP consent.
6. **Niedobór zadań po filtrze płci** → duża baza `any` + zadania genderowe pisane **symetrycznie** (komplet dla K+K/M+M/K+M); test „głodu zadań" pilnuje minimum.
7. **Powtarzalność/nuda** → ≥30 zadań/poziom (po filtrze i tak ≥10/osobę), losowanie bez powtórek w sesji, łatwe dosypywanie przez pliki.
8. **Błędy rodzaju gramatycznego w PL** → formy neutralne lub warianty K/M w szablonach; test pokrywający.
9. **Brak Maca blokuje przyszłe iOS** → Flutter już cross-platform; iOS przez chmurowy build (np. Codemagic), gdy zdecydujesz.

## 8) Pytania otwarte (do startu prac)
1. **Granica poziomu 3** w wersji publikowanej: akceptujesz „pikantne, nie dosłowne" (zgodność z AdMob), czy chcesz, bym przygotował też osobną „mocniejszą" pulę trzymaną poza publikacją? Chcę również mocniejsze treści. Staraj się je zmiękczyć jak się da. Treści te mają już być w aplikacji. Może uda się jakoś to pominąć. Najwyżej usuniemy z czasem.
2. **Poziom genderowości treści:** więcej zadań **neutralnych** (`any`, prościej, mniejsze ryzyko) czy świadomie dużo zadań **wprost odwołujących się do płci/anatomii** (więcej wariantów symetrycznych do napisania)? Więcej zadań wprost odwołujących się do płci i anatomii.
3. **N zadań/osobę = 10** (kalibracja ~1h) — zostawiamy, czy inna wartość? Dodać tryby krótki/długi (5/15)? Na razie zostawiamy jeden tryb gry.
4. **Nazwa robocza + identyfikator pakietu** (np. `com.twojanazwa.datedare`)? Może być.
5. Reklamy: stały banner, czy też **interstitial** między partiami / **rewarded** za bonus? Chyba interstitial, ale możesz też coś zaproponować od siebie. Nie wiem co to jest "Rewarded za bonus".
6. **Co robię najpierw:** generuję pełną pulę zadań PL (3 poziomy, z wariantami płci), czy stawiam szkielet projektu Flutter (Faza 0)? Co uważasz.

---

## Przykładowy format zadania (data-driven)

```json
{
  "id": "d1_042",
  "level": "warmup",
  "text": "{actor}, spójrz {target} głęboko w oczy przez 30 sekund bez śmiechu.",
  "actorGender": "any",
  "targetGender": "any",
  "pairing": "any",
  "tags": ["eye_contact", "soft"]
}
```

- `actorGender` / `targetGender`: `any | male | female`
- `pairing`: `any | same | different`
- Randomizer filtruje pulę po: poziom + płeć aktora + płeć partnera + `pairing`, potem losuje bez powtórek w sesji.
