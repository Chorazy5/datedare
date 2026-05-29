import 'package:flutter/foundation.dart';

/// Centralna konfiguracja jednostek reklamowych AdMob (config switch).
///
/// W trybie debug/profile używamy oficjalnych **testowych** ID Google, w
/// release — **produkcyjnych** ID Twojego konta AdMob. Dzięki temu nigdy nie
/// klikasz własnych prawdziwych reklam podczas developmentu (ryzyko bana konta).
///
/// PODMIANA NA PRODUKCJĘ (gdy założysz konto AdMob — patrz checklist B1):
///  1. Wklej tutaj prawdziwe ID banera i interstitiala (`_prodBanner...`,
///     `_prodInterstitial...`).
///  2. Podmień App ID w `android/app/src/main/AndroidManifest.xml`.
class AdConfig {
  AdConfig._();

  /// `true` poza release — wtedy serwujemy testowe reklamy Google.
  static const bool useTestAds = !kReleaseMode;

  // --- Oficjalne testowe ID Google (Android) ---
  static const String _testBanner = 'ca-app-pub-3940256099942544/6300978111';
  static const String _testInterstitial =
      'ca-app-pub-3940256099942544/1033173712';

  // --- Produkcyjne ID (konto AdMob: aplikacja DateDare) ---
  static const String _prodBanner =
      'ca-app-pub-9193687733307018/5221799443';
  static const String _prodInterstitial =
      'ca-app-pub-9193687733307018/1885189664';

  /// ID jednostki banera używane w aplikacji.
  static String get bannerAdUnitId => useTestAds ? _testBanner : _prodBanner;

  /// ID jednostki interstitial używane w aplikacji.
  static String get interstitialAdUnitId =>
      useTestAds ? _testInterstitial : _prodInterstitial;
}
