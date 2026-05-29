import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persystencja ustawień: wybrany język + flaga akceptacji 18+.
/// Reaktywny (ChangeNotifier) — zmiana języka i akceptacja gate'a
/// przebudowują aplikację (routing gate ↔ Home w `main.dart`).
class SettingsService extends ChangeNotifier {
  static const _kLanguage = 'language_code';
  static const _kAdultAccepted = 'adult_accepted';

  /// Domyślny język aplikacji, gdy nic nie zapisano.
  static const defaultLanguage = 'pl';

  final SharedPreferences _prefs;
  Locale _locale;
  bool _adultAccepted;

  SettingsService(this._prefs)
      : _locale = Locale(
          _prefs.getString(_kLanguage) ?? defaultLanguage,
        ),
        _adultAccepted = _prefs.getBool(_kAdultAccepted) ?? false;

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

  /// Zapisuje akceptację 18+: prefs + powiadomienie nasłuchujących, dzięki
  /// czemu `main.dart` automatycznie przełącza AgeGate → Home.
  Future<void> setAdultAccepted(bool value) async {
    if (value == _adultAccepted) return;
    await _prefs.setBool(_kAdultAccepted, value);
    _adultAccepted = value;
    notifyListeners();
  }
}
