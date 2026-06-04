import 'package:datedare/services/settings_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SettingsService> _create({String systemLanguageCode = 'en'}) async {
  final prefs = await SharedPreferences.getInstance();
  return SettingsService(prefs, systemLanguageCode: systemLanguageCode);
}

void main() {
  test('zapisany wybór ma priorytet nad systemem', () async {
    SharedPreferences.setMockInitialValues({'language_code': 'pl'});
    final s = await _create(systemLanguageCode: 'en');
    expect(s.locale.languageCode, 'pl');
  });

  test('brak zapisu + system polski → polski', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await _create(systemLanguageCode: 'pl');
    expect(s.locale.languageCode, 'pl');
  });

  test('brak zapisu + system niewspierany → domyślnie angielski', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await _create(systemLanguageCode: 'fr');
    expect(s.locale.languageCode, 'en');
  });

  test('brak zapisu + system angielski → angielski', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await _create(systemLanguageCode: 'en');
    expect(s.locale.languageCode, 'en');
  });

  test('setLanguage zapisuje wybór i powiadamia', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await _create(systemLanguageCode: 'pl');

    var notified = 0;
    s.addListener(() => notified++);

    await s.setLanguage('en');
    expect(s.locale.languageCode, 'en');
    expect(notified, 1);
  });

  test('wybór języka jest utrwalany między instancjami', () async {
    SharedPreferences.setMockInitialValues({});
    final first = await _create(systemLanguageCode: 'pl');
    await first.setLanguage('en');

    // Druga instancja: system polski, ale zapis 'en' ma priorytet.
    final second = await _create(systemLanguageCode: 'pl');
    expect(second.locale.languageCode, 'en');
  });

  test('ponowne ustawienie tego samego języka nie powiadamia', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await _create(systemLanguageCode: 'pl');
    var notified = 0;
    s.addListener(() => notified++);

    await s.setLanguage('pl'); // już pl (wykryty z systemu)
    expect(notified, 0);
  });
}
