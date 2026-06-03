import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/crash_reporter.dart';
import '../widgets/app_background.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/scroll_safe_column.dart';
import 'diagnostics_screen.dart';
import 'settings_screen.dart';
import 'setup_screen.dart';

/// Ekran startowy: logo + "Nowa gra" + baner AdMob na dole.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Po wejściu na ekran startowy: jeśli zapisano wcześniejszy błąd, zaproponuj
    // wysłanie raportu (nieblokująco).
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybePromptReport());
  }

  Future<void> _maybePromptReport() async {
    if (!await CrashReporter.hasReport() || !mounted) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          l10n?.diagPreviousError ?? 'Wykryto wcześniejszy błąd aplikacji.',
        ),
        duration: const Duration(seconds: 8),
        action: SnackBarAction(
          label: l10n?.diagShow ?? 'Pokaż',
          onPressed: () => navigator.push(
            MaterialPageRoute(builder: (_) => const DiagnosticsScreen()),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: l10n.settingsTitle,
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
            },
          ),
        ],
      ),
      body: AppBackground(
        child: SafeArea(
          child: ScrollSafeColumn(
            padding: const EdgeInsets.all(24),
            children: [
              Image.asset(
                'assets/icon/icon_foreground.png',
                width: 160,
                height: 160,
              ),
              const SizedBox(height: 24),
              Text(
                l10n.appTitle,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.homeTagline,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 40),
              FilledButton.icon(
                icon: const Icon(Icons.play_arrow),
                label: Text(l10n.newGameButton),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SetupScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const SafeArea(child: BannerAdWidget()),
    );
  }
}
