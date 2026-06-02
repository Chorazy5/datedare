import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persystencja ustawień: wybrany język + flaga akceptacji 18+.
/// Reaktywny (ChangeNotifier) — zmiana języka i akceptacja gate'a
/// przebudowują aplikację (routing gate ↔ Home w `main.dart`).
class SettingsService extends ChangeNotifier {
  static const _kLanguage = 'language_code';

  /// Domyślny język aplikacji, gdy nic nie zapisano.
  static const defaultLanguage = 'pl';

  final SharedPreferences _prefs;
  Locale _locale;
  // Akceptacja 18+ NIE jest utrwalana — gate pojawia się przy każdym
  // uruchomieniu aplikacji (treści dla dorosłych).
  bool _adultAccepted = false;

  SettingsService(this._prefs)
    : _locale = Locale(_prefs.getString(_kLanguage) ?? defaultLanguage);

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
