import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../ad_config.dart';

/// Reklama pełnoekranowa (interstitial) pokazywana na koniec partii
/// (przejście GameEnd → Home).
///
/// Wzorzec: [loadAd] preładowuje reklamę z wyprzedzeniem, [showThenNavigate]
/// pokazuje ją i po zamknięciu wykonuje `onDone`. Bezpieczny fallback —
/// gdy reklama nie jest gotowa (nie zdążyła się załadować lub błąd), `onDone`
/// wykonuje się natychmiast, więc nawigacja nigdy nie utknie.
class InterstitialAdService {
  InterstitialAd? _ad;
  bool _isLoading = false;

  /// Czy reklama jest załadowana i gotowa do pokazania.
  bool get isReady => _ad != null;

  /// Preład: ładuje reklamę w tle (idempotentne — ignoruje, gdy już trwa).
  void loadAd() {
    if (_isLoading || _ad != null) return;
    _isLoading = true;
    InterstitialAd.load(
      adUnitId: AdConfig.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _ad = ad;
          _isLoading = false;
        },
        onAdFailedToLoad: (error) {
          _ad = null;
          _isLoading = false;
        },
      ),
    );
  }

  /// Pokazuje reklamę; po jej zamknięciu (lub od razu, gdy brak reklamy)
  /// wywołuje [onDone] i preładowuje kolejną reklamę.
  void showThenNavigate(VoidCallback onDone) {
    final ad = _ad;
    if (ad == null) {
      onDone();
      return;
    }
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        loadAd();
        onDone();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        loadAd();
        onDone();
      },
    );
    _ad = null; // przejęte przez callbacki; zapobiega podwójnemu show()
    ad.show();
  }

  void dispose() {
    _ad?.dispose();
    _ad = null;
  }
}
