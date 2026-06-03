import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'screens/age_gate_screen.dart';
import 'screens/diagnostics_screen.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';
import 'services/consent_service.dart';
import 'services/crash_reporter.dart';
import 'services/interstitial_ad_service.dart';
import 'services/settings_service.dart';
import 'state/game_controller.dart';
import 'theme/app_theme.dart';

void main() {
  // Globalny guard: KAŻDY błąd (UI, asynchroniczny, w strefie) trafia do
  // rejestratora zamiast po cichu zabić aplikację na starcie.
  runZonedGuarded(
    () {
      WidgetsFlutterBinding.ensureInitialized();
      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        CrashReporter.record(
          details.exception,
          details.stack,
          context: 'FlutterError',
        );
      };
      PlatformDispatcher.instance.onError = (error, stack) {
        CrashReporter.record(error, stack, context: 'PlatformDispatcher');
        return true;
      };
      // Od razu uruchamiamy UI z czystym splashem Flutter; inicjalizacja
      // (zgoda UMP, reklamy, ustawienia) biegnie w tle — dzięki temu systemowy
      // splash Androida 12+ (ikona w kółku) jest tylko mignięciem.
      runApp(const DateDareBootstrap());
    },
    (error, stack) => CrashReporter.record(error, stack, context: 'Zone'),
  );
}

/// Pokazuje czysty splash, dopóki nie skończy się inicjalizacja, potem
/// przełącza na właściwą aplikację. Gdy inicjalizacja zawiedzie krytycznie,
/// zamiast wisieć na splashu pokazuje ekran diagnostyczny.
class DateDareBootstrap extends StatefulWidget {
  const DateDareBootstrap({super.key});

  @override
  State<DateDareBootstrap> createState() => _DateDareBootstrapState();
}

class _DateDareBootstrapState extends State<DateDareBootstrap> {
  SettingsService? _settings;
  bool _initFailed = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    if (_initFailed) setState(() => _initFailed = false);
    try {
      // Zgoda UMP (EOG/RODO) PRZED inicjalizacją reklam. Błąd nie blokuje startu.
      try {
        await ConsentService.gatherConsent();
      } catch (e, s) {
        await CrashReporter.record(e, s, context: 'gatherConsent');
      }
      // Inicjalizacja reklam PRZED jakimkolwiek BannerAd.load(); z limitem czasu,
      // by ewentualny zawis SDK nie zatrzymał startu.
      try {
        await MobileAds.instance.initialize().timeout(
          const Duration(seconds: 6),
        );
      } catch (e, s) {
        await CrashReporter.record(e, s, context: 'MobileAds.initialize');
      }
      final settings = await SettingsService.create();
      if (mounted) setState(() => _settings = settings);
    } catch (e, s) {
      // Krytyczny błąd (np. SharedPreferences) — pokaż ekran diagnostyczny
      // zamiast wisieć na splashu.
      await CrashReporter.record(e, s, context: '_init');
      if (mounted) setState(() => _initFailed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_initFailed) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(),
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DiagnosticsScreen(startupFailure: true, onRetry: _init),
      );
    }
    final settings = _settings;
    if (settings == null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(),
        home: const SplashScreen(),
      );
    }
    return DateDareApp(settings: settings);
  }
}

class DateDareApp extends StatelessWidget {
  final SettingsService settings;

  const DateDareApp({super.key, required this.settings});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GameController()),
        ChangeNotifierProvider<SettingsService>.value(value: settings),
        Provider<InterstitialAdService>(
          create: (_) => InterstitialAdService(),
          dispose: (_, service) => service.dispose(),
        ),
      ],
      child: Consumer<SettingsService>(
        builder: (context, settings, _) => MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
          // Zaszyty motyw Dusk (ciemna baza, gradient).
          theme: AppTheme.build(),
          // Język sterowany przez SettingsService (domyślnie polski).
          locale: settings.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          // Gate 18+ egzekwowany na starcie; po akceptacji (notifyListeners)
          // Consumer przebudowuje i pokazuje HomeScreen.
          home: settings.adultAccepted
              ? const HomeScreen()
              : const AgeGateScreen(),
        ),
      ),
    );
  }
}
