import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pl.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pl'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In pl, this message translates to:
  /// **'DateDare'**
  String get appTitle;

  /// No description provided for @homeTagline.
  ///
  /// In pl, this message translates to:
  /// **'Gra dla par'**
  String get homeTagline;

  /// No description provided for @newGameButton.
  ///
  /// In pl, this message translates to:
  /// **'Nowa gra'**
  String get newGameButton;

  /// No description provided for @settingsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Ustawienia'**
  String get settingsTitle;

  /// No description provided for @languageSectionLabel.
  ///
  /// In pl, this message translates to:
  /// **'Język'**
  String get languageSectionLabel;

  /// No description provided for @languagePolish.
  ///
  /// In pl, this message translates to:
  /// **'Polski'**
  String get languagePolish;

  /// No description provided for @languageEnglish.
  ///
  /// In pl, this message translates to:
  /// **'Angielski'**
  String get languageEnglish;

  /// No description provided for @setupTitle.
  ///
  /// In pl, this message translates to:
  /// **'Gracze'**
  String get setupTitle;

  /// No description provided for @setupIntro.
  ///
  /// In pl, this message translates to:
  /// **'Każde z Was po kolei wpisuje swoje sekretne życzenie — tak, by druga osoba go nie widziała. Zachowajcie je w tajemnicy aż do końca gry. 🤫'**
  String get setupIntro;

  /// No description provided for @player1Heading.
  ///
  /// In pl, this message translates to:
  /// **'Gracz 1'**
  String get player1Heading;

  /// No description provided for @player2Heading.
  ///
  /// In pl, this message translates to:
  /// **'Gracz 2'**
  String get player2Heading;

  /// No description provided for @nameLabel.
  ///
  /// In pl, this message translates to:
  /// **'Imię'**
  String get nameLabel;

  /// No description provided for @fantasyLabel.
  ///
  /// In pl, this message translates to:
  /// **'Twoje sekretne życzenie'**
  String get fantasyLabel;

  /// No description provided for @fantasyPrivacyHint.
  ///
  /// In pl, this message translates to:
  /// **'Druga osoba tego nie zobaczy — wpisz śmiało. 😉'**
  String get fantasyPrivacyHint;

  /// No description provided for @genderFemale.
  ///
  /// In pl, this message translates to:
  /// **'Kobieta'**
  String get genderFemale;

  /// No description provided for @genderMale.
  ///
  /// In pl, this message translates to:
  /// **'Mężczyzna'**
  String get genderMale;

  /// No description provided for @continueButton.
  ///
  /// In pl, this message translates to:
  /// **'Dalej'**
  String get continueButton;

  /// No description provided for @startGameButton.
  ///
  /// In pl, this message translates to:
  /// **'Zaczynamy'**
  String get startGameButton;

  /// No description provided for @handoffTitle.
  ///
  /// In pl, this message translates to:
  /// **'Przekaż telefon'**
  String get handoffTitle;

  /// No description provided for @handoffBody.
  ///
  /// In pl, this message translates to:
  /// **'Teraz drugą osobę prosimy o wpisanie swoich danych. {name} — nie podglądaj! 🙈'**
  String handoffBody(String name);

  /// No description provided for @handoffButton.
  ///
  /// In pl, this message translates to:
  /// **'Przekazuję telefon'**
  String get handoffButton;

  /// No description provided for @levelSelectTitle.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz poziom'**
  String get levelSelectTitle;

  /// No description provided for @levelWarmupName.
  ///
  /// In pl, this message translates to:
  /// **'Na rozgrzewkę 🙂'**
  String get levelWarmupName;

  /// No description provided for @levelWarmupSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Świetne na pierwszą randkę'**
  String get levelWarmupSubtitle;

  /// No description provided for @levelHotName.
  ///
  /// In pl, this message translates to:
  /// **'Robi się gorąco 🔥'**
  String get levelHotName;

  /// No description provided for @levelHotSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Gdy już się znacie'**
  String get levelHotSubtitle;

  /// No description provided for @levelWildName.
  ///
  /// In pl, this message translates to:
  /// **'Bez zahamowań 🌶️'**
  String get levelWildName;

  /// No description provided for @levelWildSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Dla odważnych par'**
  String get levelWildSubtitle;

  /// No description provided for @taskCounter.
  ///
  /// In pl, this message translates to:
  /// **'Zadanie {current}/{total}'**
  String taskCounter(int current, int total);

  /// No description provided for @turnLabel.
  ///
  /// In pl, this message translates to:
  /// **'Tura: {name}'**
  String turnLabel(String name);

  /// No description provided for @resultSuccess.
  ///
  /// In pl, this message translates to:
  /// **'Wykonane ✓'**
  String get resultSuccess;

  /// No description provided for @resultFail.
  ///
  /// In pl, this message translates to:
  /// **'Niewykonane ✗'**
  String get resultFail;

  /// No description provided for @resultRefuse.
  ///
  /// In pl, this message translates to:
  /// **'Odmowa'**
  String get resultRefuse;

  /// No description provided for @scoreLabel.
  ///
  /// In pl, this message translates to:
  /// **'{name}: {score} pkt'**
  String scoreLabel(String name, int score);

  /// No description provided for @noTaskAvailable.
  ///
  /// In pl, this message translates to:
  /// **'Brak zadań dla tej konfiguracji.'**
  String get noTaskAvailable;

  /// No description provided for @gameEndTitle.
  ///
  /// In pl, this message translates to:
  /// **'Koniec gry'**
  String get gameEndTitle;

  /// No description provided for @winnerAnnounce.
  ///
  /// In pl, this message translates to:
  /// **'Wygrywa {name}! 🎉'**
  String winnerAnnounce(String name);

  /// No description provided for @drawAnnounce.
  ///
  /// In pl, this message translates to:
  /// **'Remis! 🤝'**
  String get drawAnnounce;

  /// No description provided for @loserFantasyReminder.
  ///
  /// In pl, this message translates to:
  /// **'{loser} ma mniej punktów i spełnia sekretne życzenie zwycięzcy ({winner}): {fantasy}'**
  String loserFantasyReminder(String loser, String winner, String fantasy);

  /// No description provided for @drawFantasyReminder.
  ///
  /// In pl, this message translates to:
  /// **'Remis — spełnijcie swoje sekretne życzenia nawzajem: 😏'**
  String get drawFantasyReminder;

  /// No description provided for @playerWishLine.
  ///
  /// In pl, this message translates to:
  /// **'Sekretne życzenie {name}: {fantasy}'**
  String playerWishLine(String name, String fantasy);

  /// No description provided for @playAgainButton.
  ///
  /// In pl, this message translates to:
  /// **'Zagraj ponownie'**
  String get playAgainButton;

  /// No description provided for @backHomeButton.
  ///
  /// In pl, this message translates to:
  /// **'Powrót do menu'**
  String get backHomeButton;

  /// No description provided for @ageGateTitle.
  ///
  /// In pl, this message translates to:
  /// **'Treści dla dorosłych (18+)'**
  String get ageGateTitle;

  /// No description provided for @ageGateBody.
  ///
  /// In pl, this message translates to:
  /// **'DateDare to gra dla par o charakterze sugestywnym, przeznaczona wyłącznie dla osób pełnoletnich. Wchodząc, potwierdzasz, że masz ukończone 18 lat.'**
  String get ageGateBody;

  /// No description provided for @ageGateConfirm.
  ///
  /// In pl, this message translates to:
  /// **'Mam ukończone 18 lat — wejdź'**
  String get ageGateConfirm;

  /// No description provided for @ageGateExit.
  ///
  /// In pl, this message translates to:
  /// **'Wyjdź'**
  String get ageGateExit;

  /// No description provided for @privacyPolicyLabel.
  ///
  /// In pl, this message translates to:
  /// **'Polityka prywatności'**
  String get privacyPolicyLabel;

  /// No description provided for @privacyPolicySectionLabel.
  ///
  /// In pl, this message translates to:
  /// **'Informacje'**
  String get privacyPolicySectionLabel;

  /// No description provided for @privacyPolicyOpenError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się otworzyć polityki prywatności.'**
  String get privacyPolicyOpenError;

  /// No description provided for @diagTitle.
  ///
  /// In pl, this message translates to:
  /// **'Diagnostyka'**
  String get diagTitle;

  /// No description provided for @diagnosticsEntryLabel.
  ///
  /// In pl, this message translates to:
  /// **'Wyślij logi diagnostyczne'**
  String get diagnosticsEntryLabel;

  /// No description provided for @diagDescription.
  ///
  /// In pl, this message translates to:
  /// **'Jeśli aplikacja działała niestabilnie, wyślij poniższy raport — pomoże znaleźć przyczynę.'**
  String get diagDescription;

  /// No description provided for @diagStartupFailure.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się uruchomić aplikacji. Wyślij raport, aby pomóc znaleźć przyczynę.'**
  String get diagStartupFailure;

  /// No description provided for @diagEmpty.
  ///
  /// In pl, this message translates to:
  /// **'Brak zapisanych błędów.'**
  String get diagEmpty;

  /// No description provided for @diagSendEmail.
  ///
  /// In pl, this message translates to:
  /// **'Wyślij na e-mail'**
  String get diagSendEmail;

  /// No description provided for @diagCopy.
  ///
  /// In pl, this message translates to:
  /// **'Kopiuj'**
  String get diagCopy;

  /// No description provided for @diagClear.
  ///
  /// In pl, this message translates to:
  /// **'Wyczyść'**
  String get diagClear;

  /// No description provided for @diagRetry.
  ///
  /// In pl, this message translates to:
  /// **'Spróbuj ponownie'**
  String get diagRetry;

  /// No description provided for @diagCopied.
  ///
  /// In pl, this message translates to:
  /// **'Skopiowano do schowka.'**
  String get diagCopied;

  /// No description provided for @diagEmailError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się otworzyć klienta poczty.'**
  String get diagEmailError;

  /// No description provided for @diagPreviousError.
  ///
  /// In pl, this message translates to:
  /// **'Wykryto wcześniejszy błąd aplikacji.'**
  String get diagPreviousError;

  /// No description provided for @diagShow.
  ///
  /// In pl, this message translates to:
  /// **'Pokaż'**
  String get diagShow;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pl'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pl':
      return AppLocalizationsPl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
