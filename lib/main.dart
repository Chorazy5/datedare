import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'screens/age_gate_screen.dart';
import 'screens/home_screen.dart';
import 'services/consent_service.dart';
import 'services/interstitial_ad_service.dart';
import 'services/settings_service.dart';
import 'state/game_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Zgoda UMP (EOG/RODO) PRZED inicjalizacją reklam.
  await ConsentService.gatherConsent();
  MobileAds.instance.initialize();
  final settings = await SettingsService.create();
  runApp(DateDareApp(settings: settings));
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
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            useMaterial3: true,
          ),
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
