import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/crash_reporter.dart';
import '../widgets/app_background.dart';

/// Jeśli zapisano wcześniejszy błąd, pokazuje nieblokujący SnackBar z akcją
/// otwarcia [DiagnosticsScreen]. Wołane z pierwszych ekranów po starcie
/// (age gate, home), by log dało się wysłać nawet po crashu na starcie.
Future<void> maybePromptCrashReport(BuildContext context) async {
  if (!await CrashReporter.hasReport() || !context.mounted) return;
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

/// Ekran diagnostyczny: pokazuje zapisane raporty błędów i pozwala je wysłać
/// e-mailem lub skopiować. Pełni rolę „siatki bezpieczeństwa" na starcie, więc
/// teksty mają twardy fallback po polsku — działa nawet, gdy lokalizacja
/// nie zdążyła się zainicjalizować ([startupFailure] == true).
class DiagnosticsScreen extends StatefulWidget {
  /// Pokazany zamiast wiszącego splashu, gdy inicjalizacja zawiodła krytycznie.
  final bool startupFailure;

  /// Ponawia inicjalizację (dostępne tylko przy [startupFailure]).
  final VoidCallback? onRetry;

  const DiagnosticsScreen({
    super.key,
    this.startupFailure = false,
    this.onRetry,
  });

  @override
  State<DiagnosticsScreen> createState() => _DiagnosticsScreenState();
}

class _DiagnosticsScreenState extends State<DiagnosticsScreen> {
  late Future<String> _report;

  @override
  void initState() {
    super.initState();
    _report = CrashReporter.read();
  }

  void _reload() => setState(() => _report = CrashReporter.read());

  Future<void> _send() async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await CrashReporter.sendByEmail();
    if (!ok && mounted) {
      messenger.showSnackBar(
        SnackBar(content: Text(_t(context).emailError)),
      );
    }
  }

  Future<void> _copy() async {
    final messenger = ScaffoldMessenger.of(context);
    await CrashReporter.copyToClipboard();
    if (mounted) {
      messenger.showSnackBar(SnackBar(content: Text(_t(context).copied)));
    }
  }

  Future<void> _clear() async {
    await CrashReporter.clear();
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final t = _t(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.title)),
      body: AppBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.startupFailure ? t.startupFailure : t.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: FutureBuilder<String>(
                    future: _report,
                    builder: (context, snapshot) {
                      final text = snapshot.data ?? '';
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (text.isEmpty) {
                        return Center(child: Text(t.empty));
                      }
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: SingleChildScrollView(
                          child: SelectableText(
                            text,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  icon: const Icon(Icons.email_outlined),
                  label: Text(t.sendEmail),
                  onPressed: _send,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.copy),
                        label: Text(t.copy),
                        onPressed: _copy,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.delete_outline),
                        label: Text(t.clear),
                        onPressed: _clear,
                      ),
                    ),
                  ],
                ),
                if (widget.startupFailure && widget.onRetry != null) ...[
                  const SizedBox(height: 8),
                  TextButton.icon(
                    icon: const Icon(Icons.refresh),
                    label: Text(t.retry),
                    onPressed: widget.onRetry,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  _DiagText _t(BuildContext context) => _DiagText(AppLocalizations.of(context));
}

/// Dostęp do tekstów z bezpiecznym fallbackiem po polsku (gdy l10n niedostępne).
class _DiagText {
  final AppLocalizations? l;
  const _DiagText(this.l);

  String get title => l?.diagTitle ?? 'Diagnostyka';
  String get description =>
      l?.diagDescription ??
      'Jeśli aplikacja działała niestabilnie, wyślij poniższy raport — pomoże znaleźć przyczynę.';
  String get startupFailure =>
      l?.diagStartupFailure ??
      'Nie udało się uruchomić aplikacji. Wyślij raport, aby pomóc znaleźć przyczynę.';
  String get empty => l?.diagEmpty ?? 'Brak zapisanych błędów.';
  String get sendEmail => l?.diagSendEmail ?? 'Wyślij na e-mail';
  String get copy => l?.diagCopy ?? 'Kopiuj';
  String get clear => l?.diagClear ?? 'Wyczyść';
  String get retry => l?.diagRetry ?? 'Spróbuj ponownie';
  String get copied => l?.diagCopied ?? 'Skopiowano do schowka.';
  String get emailError =>
      l?.diagEmailError ?? 'Nie udało się otworzyć klienta poczty.';
}
