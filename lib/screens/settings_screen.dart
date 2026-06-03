import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../services/external_links.dart';
import '../services/settings_service.dart';
import 'diagnostics_screen.dart';

/// Ustawienia: minimalny przełącznik języka PL/EN (utrwalany w prefs).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = context.watch<SettingsService>();
    final current = settings.locale.languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SafeArea(
        child: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                l10n.languageSectionLabel,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            RadioGroup<String>(
              groupValue: current,
              onChanged: (code) {
                if (code != null) {
                  context.read<SettingsService>().setLanguage(code);
                }
              },
              child: Column(
                children: [
                  RadioListTile<String>(
                    title: Text(l10n.languagePolish),
                    value: 'pl',
                  ),
                  RadioListTile<String>(
                    title: Text(l10n.languageEnglish),
                    value: 'en',
                  ),
                ],
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                l10n.privacyPolicySectionLabel,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text(l10n.privacyPolicyLabel),
              trailing: const Icon(Icons.open_in_new),
              onTap: () => openPrivacyPolicy(context),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                l10n.diagTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.bug_report_outlined),
              title: Text(l10n.diagnosticsEntryLabel),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const DiagnosticsScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
