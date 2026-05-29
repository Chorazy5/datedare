import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_links.dart';
import '../l10n/app_localizations.dart';

/// Otwiera politykę prywatności w przeglądarce. Przy niepowodzeniu pokazuje
/// SnackBar (lokalizowany). Reużywane przez AgeGate i Ustawienia.
Future<void> openPrivacyPolicy(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final uri = Uri.parse(AppLinks.privacyPolicyUrl);
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!ok) {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.privacyPolicyOpenError)),
    );
  }
}
