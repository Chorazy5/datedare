import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persystencja ustawień: wybrany język + flaga akceptacji 18+.
/// Reaktywny (ChangeNotifier) — zmiana języka i akceptacja gate'a
/// przebudowują aplikację (routing gate ↔ Home w `main.dart`).
class SettingsService extends ChangeNotifier {
  static const _kLanguage = 'language_code';

  /// Języki z pełnym wsparciem (UI + treść zadań). Spójne z
  /// `AppLocalizations.supportedLocales`.
  static const supportedLanguages = {'pl', 'en'};

  /// Język awaryjny, gdy język systemu nie jest wspierany — angielski jako
  /// domyślny dla całej publiczności nie-polskiej.
  static const defaultLanguage = 'en';

  final SharedPreferences _prefs;
  Locale _locale;
  // Akceptacja 18+ NIE jest utrwalana — gate pojawia się przy każdym
  // uruchomieniu aplikacji (treści dla dorosłych).
  bool _adultAccepted = false;

  /// [systemLanguageCode] pozwala wstrzyknąć język systemu w testach; w
  /// produkcji domyślnie bierzemy go z `PlatformDispatcher`.
  SettingsService(this._prefs, {String? systemLanguageCode})
    : _locale = Locale(
        _resolveInitialLanguage(
          _prefs,
          systemLanguageCode ?? PlatformDispatcher.instance.locale.languageCode,
        ),
      );

  /// Ustala język startowy: ręczny wybór zapisany w prefs ma priorytet; w jego
  /// braku bierzemy język systemu, jeśli jest wspierany, a inaczej
  /// [defaultLanguage] (angielski). Auto-wykrytego języka NIE zapisujemy —
  /// dopiero [setLanguage] utrwala wybór, więc do tego czasu appka podąża za
  /// ustawieniami systemu.
  static String _resolveInitialLanguage(
    SharedPreferences prefs,
    String systemLanguageCode,
  ) {
    final saved = prefs.getString(_kLanguage);
    if (saved != null && supportedLanguages.contains(saved)) return saved;
    return supportedLanguages.contains(systemLanguageCode)
        ? systemLanguageCode
        : defaultLanguage;
  }

  /// Tworzy serwis na bazie domyślnych SharedPreferences.
  static Future<SettingsService> create() async {
    return SettingsService(await SharedPreferences.getInstance());
  }

  /// Aktualne locale UI (zawsze ustawione; domyślnie polski).
  Locale get locale => _locale;

  /// Zmienia język UI: zapis do prefs + powiadomienie nasłuchujących.
  Future<void> setLanguage(String code) async {
    if (code == _locale.languageCode) return;
    await _prefs.setString(_kLanguage, code);
    _locale = Locale(code);
    notifyListeners();
  }

  /// Czy użytkownik potwierdził ukończone 18 lat (gate egzekwowany na starcie).
  bool get adultAccepted => _adultAccepted;

  /// Zapisuje akceptację 18+ na czas sesji (bez utrwalania), powiadamiając
  /// nasłuchujących — `main.dart` przełącza AgeGate → Home. Po restarcie apki
  /// stan wraca do `false`, więc gate pokazuje się ponownie.
  void setAdultAccepted(bool value) {
    if (value == _adultAccepted) return;
    _adultAccepted = value;
    notifyListeners();
  }
}
