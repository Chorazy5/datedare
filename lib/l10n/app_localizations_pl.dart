// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'DateDare';

  @override
  String get homeTagline => 'Gra dla par';

  @override
  String get newGameButton => 'Nowa gra';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get languageSectionLabel => 'Język';

  @override
  String get languagePolish => 'Polski';

  @override
  String get languageEnglish => 'Angielski';

  @override
  String get setupTitle => 'Gracze';

  @override
  String get setupIntro =>
      'Każde z Was po kolei wpisuje swoje sekretne życzenie — tak, by druga osoba go nie widziała. Zachowajcie je w tajemnicy aż do końca gry. 🤫';

  @override
  String get player1Heading => 'Gracz 1';

  @override
  String get player2Heading => 'Gracz 2';

  @override
  String get nameLabel => 'Imię';

  @override
  String get fantasyLabel => 'Twoje sekretne życzenie';

  @override
  String get fantasyPrivacyHint =>
      'Druga osoba tego nie zobaczy — wpisz śmiało. 😉';

  @override
  String get genderFemale => 'Kobieta';

  @override
  String get genderMale => 'Mężczyzna';

  @override
  String get continueButton => 'Dalej';

  @override
  String get startGameButton => 'Zaczynamy';

  @override
  String get handoffTitle => 'Przekaż telefon';

  @override
  String handoffBody(String name) {
    return 'Teraz drugą osobę prosimy o wpisanie swoich danych. $name — nie podglądaj! 🙈';
  }

  @override
  String get handoffButton => 'Przekazuję telefon';

  @override
  String get levelSelectTitle => 'Wybierz poziom';

  @override
  String get levelWarmupName => 'Na rozgrzewkę 🙂';

  @override
  String get levelWarmupSubtitle => 'Świetne na pierwszą randkę';

  @override
  String get levelHotName => 'Robi się gorąco 🔥';

  @override
  String get levelHotSubtitle => 'Gdy już się znacie';

  @override
  String get levelWildName => 'Bez zahamowań 🌶️';

  @override
  String get levelWildSubtitle => 'Dla odważnych par';

  @override
  String taskCounter(int current, int total) {
    return 'Zadanie $current/$total';
  }

  @override
  String turnLabel(String name) {
    return 'Tura: $name';
  }

  @override
  String get resultSuccess => 'Wykonane ✓';

  @override
  String get resultFail => 'Niewykonane ✗';

  @override
  String get resultRefuse => 'Odmowa';

  @override
  String scoreLabel(String name, int score) {
    return '$name: $score pkt';
  }

  @override
  String get noTaskAvailable => 'Brak zadań dla tej konfiguracji.';

  @override
  String get gameEndTitle => 'Koniec gry';

  @override
  String winnerAnnounce(String name) {
    return 'Wygrywa $name! 🎉';
  }

  @override
  String get drawAnnounce => 'Remis! 🤝';

  @override
  String loserFantasyReminder(String loser, String winner, String fantasy) {
    return '$loser ma mniej punktów i spełnia sekretne życzenie zwycięzcy ($winner): $fantasy';
  }

  @override
  String get drawFantasyReminder =>
      'Remis — spełnijcie swoje sekretne życzenia nawzajem: 😏';

  @override
  String playerWishLine(String name, String fantasy) {
    return 'Sekretne życzenie $name: $fantasy';
  }

  @override
  String get playAgainButton => 'Zagraj ponownie';

  @override
  String get backHomeButton => 'Powrót do menu';

  @override
  String get ageGateTitle => 'Treści dla dorosłych (18+)';

  @override
  String get ageGateBody =>
      'DateDare to gra dla par o charakterze sugestywnym, przeznaczona wyłącznie dla osób pełnoletnich. Wchodząc, potwierdzasz, że masz ukończone 18 lat.';

  @override
  String get ageGateConfirm => 'Mam ukończone 18 lat — wejdź';

  @override
  String get ageGateExit => 'Wyjdź';

  @override
  String get privacyPolicyLabel => 'Polityka prywatności';

  @override
  String get privacyPolicySectionLabel => 'Informacje';

  @override
  String get privacyPolicyOpenError =>
      'Nie udało się otworzyć polityki prywatności.';

  @override
  String get diagTitle => 'Diagnostyka';

  @override
  String get diagnosticsEntryLabel => 'Wyślij logi diagnostyczne';

  @override
  String get diagDescription =>
      'Jeśli aplikacja działała niestabilnie, wyślij poniższy raport — pomoże znaleźć przyczynę.';

  @override
  String get diagStartupFailure =>
      'Nie udało się uruchomić aplikacji. Wyślij raport, aby pomóc znaleźć przyczynę.';

  @override
  String get diagEmpty => 'Brak zapisanych błędów.';

  @override
  String get diagSendEmail => 'Wyślij na e-mail';

  @override
  String get diagCopy => 'Kopiuj';

  @override
  String get diagClear => 'Wyczyść';

  @override
  String get diagRetry => 'Spróbuj ponownie';

  @override
  String get diagCopied => 'Skopiowano do schowka.';

  @override
  String get diagEmailError => 'Nie udało się otworzyć klienta poczty.';

  @override
  String get diagPreviousError => 'Wykryto wcześniejszy błąd aplikacji.';

  @override
  String get diagShow => 'Pokaż';
}
