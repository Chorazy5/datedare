import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Zgoda na reklamy (UMP — User Messaging Platform) wymagana w EOG/RODO.
///
/// Wywoływane w `main()` PRZED `MobileAds.instance.initialize()`. Pobiera stan
/// zgody i — jeśli wymagane (np. użytkownik w EOG) — pokazuje formularz zgody.
/// Błędy nie blokują startu aplikacji (reklamy spersonalizowane mogą po prostu
/// nie zostać wyświetlone).
class ConsentService {
  ConsentService._();

  static Future<void> gatherConsent() async {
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

    final completer = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      params,
      () async {
        // Sukces aktualizacji — pokaż formularz, jeśli jest wymagany.
        await ConsentForm.loadAndShowConsentFormIfRequired((formError) {
          if (!completer.isCompleted) completer.complete();
        });
      },
      (FormError error) {
        // Błąd UMP nie blokuje aplikacji.
        if (!completer.isCompleted) completer.complete();
      },
    );
    return completer.future;
  }
}
