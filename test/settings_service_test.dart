import 'package:datedare/services/settings_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('domyślny język to polski', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await SettingsService.create();
    expect(s.locale.languageCode, 'pl');
  });

  test('setLanguage zapisuje wybór i powiadamia', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await SettingsService.create();

    var notified = 0;
    s.addListener(() => notified++);

    await s.setLanguage('en');
    expect(s.locale.languageCode, 'en');
    expect(notified, 1);
  });

  test('wybór języka jest utrwalany między instancjami', () async {
    SharedPreferences.setMockInitialValues({});
    final first = await SettingsService.create();
    await first.setLanguage('en');

    final second = await SettingsService.create();
    expect(second.locale.languageCode, 'en');
  });

  test('ponowne ustawienie tego samego języka nie powiadamia', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await SettingsService.create();
    var notified = 0;
    s.addListener(() => notified++);

    await s.setLanguage('pl'); // już pl
    expect(notified, 0);
  });
}
