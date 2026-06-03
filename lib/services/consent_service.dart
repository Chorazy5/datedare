import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'crash_reporter.dart';

/// Zgoda na reklamy (UMP — User Messaging Platform) wymagana w EOG/RODO.
///
/// Wywoływane w `main()` PRZED `MobileAds.instance.initialize()`. Pobiera stan
/// zgody i — jeśli wymagane (np. użytkownik w EOG) — pokazuje formularz zgody.
/// Błędy NIE blokują startu aplikacji (reklamy spersonalizowane mogą po prostu
/// nie zostać wyświetlone), a brak odpowiedzi nie zawiesza splashu (timeout).
class ConsentService {
  ConsentService._();

  static Future<void> gatherConsent() async {
    final completer = Completer<void>();
    try {
      final params = ConsentRequestParameters(
        // --- Testowanie formularza zgody w debug ---
        // Aby wymusić formularz EOG niezależnie od Twojej lokalizacji, odkomentuj
        // i wstaw ID urządzenia testowego. ID znajdziesz w logach po pierwszym
        // uruchomieniu z reklamami (szukaj: "Use ConsentDebugSettings...").
        // consentDebugSettings: ConsentDebugSettings(
        //   debugGeography: DebugGeography.debugGeographyEea,
        //   testIdentifiers: ['TWOJE_TEST_DEVICE_ID'],
        // ),
      );

      ConsentInformation.instance.requestConsentInfoUpdate(
        params,
        () async {
          // Sukces aktualizacji — pokaż formularz, jeśli jest wymagany.
          try {
            await ConsentForm.loadAndShowConsentFormIfRequired((formError) {
              if (!completer.isCompleted) completer.complete();
            });
          } catch (e, s) {
            await CrashReporter.record(e, s, context: 'consentForm');
            if (!completer.isCompleted) completer.complete();
          }
        },
        (FormError error) {
          // Błąd UMP nie blokuje aplikacji.
          if (!completer.isCompleted) completer.complete();
        },
      );
    } catch (e, s) {
      // requestConsentInfoUpdate może rzucić synchronicznie (np. zła konfiguracja).
      await CrashReporter.record(e, s, context: 'requestConsentInfoUpdate');
      if (!completer.isCompleted) completer.complete();
    }

    // Twardy limit, by brak opublikowanego komunikatu UMP / brak sieci nie
    // zawiesił splashu w nieskończoność.
    return completer.future.timeout(
      const Duration(seconds: 6),
      onTimeout: () {},
    );
  }
}
