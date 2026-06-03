import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../services/external_links.dart';
import '../services/settings_service.dart';
import '../widgets/app_background.dart';
import '../widgets/scroll_safe_column.dart';
import 'diagnostics_screen.dart';

/// Pełnoekranowy gate 18+ pokazywany na starcie, dopóki użytkownik nie
/// potwierdzi pełnoletności. Po akceptacji `SettingsService.notifyListeners`
/// przełącza routing w `main.dart` na HomeScreen.
class AgeGateScreen extends StatefulWidget {
  const AgeGateScreen({super.key});

  @override
  State<AgeGateScreen> createState() => _AgeGateScreenState();
}

class _AgeGateScreenState extends State<AgeGateScreen> {
  @override
  void initState() {
    super.initState();
    // Pierwszy interaktywny ekran po splashu — jeśli był wcześniejszy błąd,
    // zaproponuj wysłanie raportu (działa nawet, gdy crash był przed Home).
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => maybePromptCrashReport(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: ScrollSafeColumn(
            padding: const EdgeInsets.all(24),
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 72,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 24),
              Text(
                l10n.ageGateTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.ageGateBody,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 32),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () =>
                    context.read<SettingsService>().setAdultAccepted(true),
                child: Text(l10n.ageGateConfirm),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                // Zamyka aplikację (Android).
                onPressed: () => SystemNavigator.pop(),
                child: Text(l10n.ageGateExit),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => openPrivacyPolicy(context),
                child: Text(l10n.privacyPolicyLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
