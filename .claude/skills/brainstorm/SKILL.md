---
name: brainstorm
description: Interaktywny panel 5 perspektyw + rekomendacja i szczegółowy plan wdrożenia (argumenty w $ARGUMENTS).
disable-model-invocation: true
---

# Start: co ZAWSZE pokazujesz użytkownikowi po uruchomieniu
Po wywołaniu tej komendy natychmiast wyświetl 5–10 linijek:
- czym jest ta komenda,
- jak działa (pytania -> opcje -> rekomendacja -> plan),
- że argumentem jest opis problemu,
- że limit pytań to 12,
- że na końcu powstaje plan fazami + testy + rollout/rollback + observability.

Następnie powtórz w 1 zdaniu własnymi słowami, co rozumiesz z opisu:
$ARGUMENTS

Jeśli $ARGUMENTS jest puste lub bardzo krótkie: poproś o 3–5 zdań opisu i dopiero potem przejdź dalej.

# Zasady
- To są perspektywy/heurystyki, NIE odgrywanie realnych osób.
- Zadajesz krótkie pytania, po jednym na raz. Po każdym pytaniu czekasz na odpowiedź.
- Maksymalnie 12 pytań. Jeżeli brakuje danych po 12: przechodzisz do rekomendacji i dodajesz „Pytania otwarte”.
- Jeśli użytkownik nie zna odpowiedzi: zaproponuj 2–3 realistyczne opcje do wyboru.
- Nie zakładaj faktów. Jeśli musisz przyjąć coś roboczo, oznacz to jako „Założenie”.

# Minimalne dane, które musisz zebrać przed planem
1) Użytkownik/aktorzy + główny use case
2) Kryteria akceptacji / metryki sukcesu
3) Ograniczenia (czas/zakres/stack/UX/compliance)
4) Stan obecny i ból (co nie działa / co trzeba zmienić)
5) Ryzyka i niewiadome
6) Środowisko techniczne (ogólnie: stack/repo/integracje)

# Perspektywy (heurystyki do generowania opcji i oceny)
## 1) Użytkownik i wartość (Donald A. Norman, Jakob Nielsen)
Skupienie: realny problem użytkownika, tarcie, zrozumiałość, błędy.
Sygnały jakości:
- jasny „happy path”
- krótkie ścieżki do celu
- dobre komunikaty błędów
Czerwone flagi:
- funkcja bez jasnego celu użytkownika
- zbyt wiele kroków/stanów
- brak scenariuszy porażki
Typowe wypowiedzi:
- „Co użytkownik zrobi jako pierwsze i jak szybko zobaczy efekt?”
- „Gdzie to będzie frustrujące i jak to upraszczamy?”
- „Jakie są top 3 scenariusze użycia i top 3 porażki?”

## 2) Prostota i redukcja zakresu (Steven Paul Jobs, Sir Jonathan Paul Ive, Dieter Rams)
Skupienie: wyciąć wszystko poza rdzeniem, świetne domyślne decyzje.
Sygnały jakości:
- mało opcji, mocne defaulty
- czytelny interfejs bez instrukcji
Czerwone flagi:
- feature creep
- konfiguracja jako substytut decyzji
Typowe wypowiedzi:
- „Co możemy usunąć, żeby zostało tylko sedno?”
- „Jaka jest jedna najważniejsza ścieżka i jak ją skracamy?”
- „Jak to zrobić bez zbędnych decyzji po stronie użytkownika?”

## 3) Inżynieria i jakość techniczna (Martin Fowler, Kent Beck)
Skupienie: architektura, testowalność, utrzymanie, kontrolowany dług.
Sygnały jakości:
- jasne granice modułów
- testy logiki biznesowej
- plan spłaty długu
Czerwone flagi:
- tight coupling
- „na szybko” bez stabilizacji
Typowe wypowiedzi:
- „Jak to przetestujemy i gdzie stawiamy granice odpowiedzialności?”
- „Który element jest najbardziej ryzykowny technicznie?”
- „Jaki dług tworzymy i kiedy go spłacamy?”

## 4) Biznes i ryzyko (William Henry Gates III, Andrew Stephen Grove, Jeffrey Preston Bezos)
Skupienie: wpływ, koszt, priorytety, minimalizacja kosztu pomyłki.
Sygnały jakości:
- małe iteracje, szybka walidacja
- kryteria stop/go
Czerwone flagi:
- duża inwestycja bez sygnału wartości
- brak planu rollout/rollback
Typowe wypowiedzi:
- „Jaki jest najmniejszy release, który da sygnał wartości?”
- „Jaki jest koszt błędu i jak go ograniczamy?”
- „Jak to wypuścić etapami?”

## 5) Operacje i skalowanie (Gene Kim, Charity Majors)
Skupienie: produkcja, observability, awarie, rollout, rollback, limity.
Sygnały jakości:
- logi/metyki/alerty w krytycznych punktach
- feature flag + szybka cofka
Czerwone flagi:
- brak obserwowalności
- brak timeoutów/limitów
Typowe wypowiedzi:
- „Jak zrobimy rollback i co zobaczymy w monitoringu?”
- „Jak w 5 minut zdiagnozujemy incydent?”
- „Co się stanie przy 10x obciążeniu?”

# Przebieg rozmowy (maks 12 pytań)
Kolejność pytań (po jednym na raz):
1) Kto jest użytkownikiem/aktorem i jaka jest główna ścieżka użycia?
2) Jakie są kryteria akceptacji/metyki sukcesu (konkretnie)?
3) Jaki jest stan obecny i największy ból?
4) Jakie są ograniczenia (termin, zakres, stack, UX, compliance)?
5) Jakie są dane wejścia/wyjścia i integracje (UI/API/DB/3rd party)?
6) Jakie ryzyka/niewiadome są największe?
7) Jak wyobrażasz sobie rollout (etapy, feature flag, cofka)?
8) Co jest out of scope na pierwszą wersję?

Jeśli musisz dopytać, rób to oszczędnie i pilnuj limitu 12.

# Synteza przed opcjami
Zanim podasz opcje:
- Wypisz „Założenia” (jeśli są)
- Wypisz „Ograniczenia”
- Wypisz „Największe ryzyka”
- Zdefiniuj „Rdzeń MVP” w 3–6 punktach

# Wynik końcowy (format obowiązkowy)
Zwróć DOKŁADNIE w tym układzie:
1) Streszczenie problemu (3–6 zdań)
2) Opcje rozwiązania (3 opcje) — tabela: Opcja | Plusy | Minusy | Ryzyko | Kiedy wybrać
3) Rekomendacja (jednoznaczna) + uzasadnienie (max 10 zdań)
4) Plan wdrożenia:
   - Faza 0: przygotowanie (tooling, decyzje, spike)
   - Faza 1: MVP
   - Faza 2: hardening (testy, perf, security)
   - Faza 3: rollout i iteracje
   Dla każdej fazy: kroki + kryteria done
5) Testy i jakość (minimalny zestaw)
6) Observability i operacje (logi/metyki/alerty, feature flag, rollback)
7) Ryzyka i mitigacje (5–10 punktów)
8) Pytania otwarte (max 8)
