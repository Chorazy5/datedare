import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'screens/age_gate_screen.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';
import 'services/consent_service.dart';
import 'services/interstitial_ad_service.dart';
import 'services/settings_service.dart';
import 'state/game_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Od razu uruchamiamy UI z czystym splashem Flutter; inicjalizacja
  // (zgoda UMP, reklamy, ustawienia) biegnie w tle — dzięki temu systemowy
  // splash Androida 12+ (ikona w kółku) jest tylko mignięciem.
  runApp(const DateDareBootstrap());
}

/// Pokazuje czysty splash, dopóki nie skończy się inicjalizacja, potem
/// przełącza na właściwą aplikację.
class DateDareBootstrap extends StatefulWidget {
  const DateDareBootstrap({super.key});

  @override
  State<DateDareBootstrap> createState() => _DateDareBootstrapState();
}

class _DateDareBootstrapState extends State<DateDareBootstrap> {
  SettingsService? _settings;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    // Zgoda UMP (EOG/RODO) PRZED inicjalizacją reklam.
    await ConsentService.gatherConsent();
    MobileAds.instance.initialize();
    final settings = await SettingsService.create();
    if (mounted) setState(() => _settings = settings);
  }

  @override
  Widget build(BuildContext context) {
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
