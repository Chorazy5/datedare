// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'DateDare';

  @override
  String get homeTagline => 'A game for couples';

  @override
  String get newGameButton => 'New game';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageSectionLabel => 'Language';

  @override
  String get languagePolish => 'Polish';

  @override
  String get languageEnglish => 'English';

  @override
  String get setupTitle => 'Players';

  @override
  String get setupIntro =>
      'Each of you enters your secret wish in turn — so the other can\'t see it. Keep them secret until the end of the game. 🤫';

  @override
  String get player1Heading => 'Player 1';

  @override
  String get player2Heading => 'Player 2';

  @override
  String get nameLabel => 'Name';

  @override
  String get fantasyLabel => 'Your secret wish';

  @override
  String get fantasyPrivacyHint =>
      'The other person won\'t see this — go for it. 😉';

  @override
  String get genderFemale => 'Woman';

  @override
  String get genderMale => 'Man';

  @override
  String get continueButton => 'Continue';

  @override
  String get startGameButton => 'Let\'s start';

  @override
  String get handoffTitle => 'Pass the phone';

  @override
  String handoffBody(String name) {
    return 'Now the other person enters their details. $name — no peeking! 🙈';
  }

  @override
  String get handoffButton => 'Passing the phone';

  @override
  String get levelSelectTitle => 'Choose a level';

  @override
  String get levelWarmupName => 'Warm-up 🙂';

  @override
  String get levelWarmupSubtitle => 'Great for a first date';

  @override
  String get levelHotName => 'Heating up 🔥';

  @override
  String get levelHotSubtitle => 'Once you know each other';

  @override
  String get levelWildName => 'No limits 🌶️';

  @override
  String get levelWildSubtitle => 'For daring couples';

  @override
  String taskCounter(int current, int total) {
    return 'Task $current/$total';
  }

  @override
  String turnLabel(String name) {
    return 'Turn: $name';
  }

  @override
  String get resultSuccess => 'Done ✓';

  @override
  String get resultFail => 'Not done ✗';

  @override
  String get resultRefuse => 'Refuse';

  @override
  String scoreLabel(String name, int score) {
    return '$name: $score pts';
  }

  @override
  String get noTaskAvailable => 'No tasks for this configuration.';

  @override
  String get gameEndTitle => 'Game over';

  @override
  String winnerAnnounce(String name) {
    return '$name wins! 🎉';
  }

  @override
  String get drawAnnounce => 'It\'s a draw! 🤝';

  @override
  String loserFantasyReminder(String loser, String winner, String fantasy) {
    return '$loser has fewer points and grants the winner\'s secret wish ($winner): $fantasy';
  }

  @override
  String get drawFantasyReminder =>
      'A draw — grant each other\'s secret wishes: 😏';

  @override
  String playerWishLine(String name, String fantasy) {
    return '$name\'s secret wish: $fantasy';
  }

  @override
  String get playAgainButton => 'Play again';

  @override
  String get backHomeButton => 'Back to menu';

  @override
  String get ageGateTitle => 'Adult content (18+)';

  @override
  String get ageGateBody =>
      'DateDare is a suggestive game for couples, intended for adults only. By entering, you confirm that you are at least 18 years old.';

  @override
  String get ageGateConfirm => 'I am 18 or older — enter';

  @override
  String get ageGateExit => 'Exit';

  @override
  String get privacyPolicyLabel => 'Privacy policy';

  @override
  String get privacyPolicySectionLabel => 'About';

  @override
  String get privacyPolicyOpenError => 'Could not open the privacy policy.';

  @override
  String get diagTitle => 'Diagnostics';

  @override
  String get diagnosticsEntryLabel => 'Send diagnostic logs';

  @override
  String get diagDescription =>
      'If the app was unstable, send the report below — it helps find the cause.';

  @override
  String get diagStartupFailure =>
      'The app failed to start. Send the report to help find the cause.';

  @override
  String get diagEmpty => 'No saved errors.';

  @override
  String get diagSendEmail => 'Send via email';

  @override
  String get diagCopy => 'Copy';

  @override
  String get diagClear => 'Clear';

  @override
  String get diagRetry => 'Try again';

  @override
  String get diagCopied => 'Copied to clipboard.';

  @override
  String get diagEmailError => 'Could not open the email client.';

  @override
  String get diagPreviousError => 'A previous app error was detected.';

  @override
  String get diagShow => 'Show';
}
