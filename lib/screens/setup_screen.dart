import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/gender.dart';
import '../models/player.dart';
import '../widgets/app_background.dart';
import '../widgets/scroll_safe_column.dart';
import 'level_select_screen.dart';

/// Setup sekwencyjny: najpierw dane wpisuje Gracz 1, potem (po przekazaniu
/// telefonu) Gracz 2 — dzięki temu nikt nie podejrzy sekretnego życzenia
/// drugiej osoby.
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

/// Kroki kreatora.
enum _Step { player1, handoff, player2 }

class _SetupScreenState extends State<SetupScreen> {
  _Step _step = _Step.player1;

  // Dane Gracza 1 zachowane między krokami.
  late Player _player1;

  void _onPlayer1Done(Player player) {
    setState(() {
      _player1 = player;
      _step = _Step.handoff;
    });
  }

  void _onHandoffDone() {
    setState(() => _step = _Step.player2);
  }

  void _onPlayer2Done(Player player2) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LevelSelectScreen(players: [_player1, player2]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.setupTitle)),
      body: AppBackground(
        child: SafeArea(
          child: switch (_step) {
            _Step.player1 => _PlayerForm(
              key: const ValueKey('player1'),
              heading: l10n.player1Heading,
              submitLabel: l10n.continueButton,
              onSubmit: _onPlayer1Done,
              intro: l10n.setupIntro,
            ),
            _Step.handoff => _HandoffView(
              previousPlayerName: _player1.name,
              onContinue: _onHandoffDone,
            ),
            _Step.player2 => _PlayerForm(
              key: const ValueKey('player2'),
              heading: l10n.player2Heading,
              submitLabel: l10n.startGameButton,
              onSubmit: _onPlayer2Done,
            ),
          },
        ),
      ),
    );
  }
}

/// Ekran przekazania telefonu między graczami.
class _HandoffView extends StatelessWidget {
  final String previousPlayerName;
  final VoidCallback onContinue;

  const _HandoffView({
    required this.previousPlayerName,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: ScrollSafeColumn(
        children: [
          Icon(
            Icons.phonelink_ring,
            size: 80,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 24),
          Text(
            l10n.handoffTitle,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.handoffBody(previousPlayerName),
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          FilledButton.icon(
            icon: const Icon(Icons.arrow_forward),
            label: Text(l10n.handoffButton),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: onContinue,
          ),
        ],
      ),
    );
  }
}

/// Formularz jednego gracza: imię + płeć K/M + sekretne życzenie.
class _PlayerForm extends StatefulWidget {
  final String heading;
  final String submitLabel;
  final ValueChanged<Player> onSubmit;

  /// Opcjonalna nota wstępna (pokazywana tylko Graczowi 1): wyjaśnia, że
  /// sekretne życzenia mają pozostać wzajemnie nieznane.
  final String? intro;

  const _PlayerForm({
    super.key,
    required this.heading,
    required this.submitLabel,
    required this.onSubmit,
    this.intro,
  });

  @override
  State<_PlayerForm> createState() => _PlayerFormState();
}

class _PlayerFormState extends State<_PlayerForm> {
  final _name = TextEditingController();
  final _fantasy = TextEditingController();
  Gender? _gender;

  @override
  void initState() {
    super.initState();
    _name.addListener(_refresh);
    _fantasy.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _name.dispose();
    _fantasy.dispose();
    super.dispose();
  }

  bool get _isComplete =>
      _name.text.trim().isNotEmpty &&
      _gender != null &&
      _fantasy.text.trim().isNotEmpty;

  void _submit() {
    widget.onSubmit(
      Player(
        name: _name.text.trim(),
        gender: _gender!,
        fantasy: _fantasy.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (widget.intro != null) ...[
          _IntroNote(text: widget.intro!),
          const SizedBox(height: 16),
        ],
        Text(widget.heading, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        TextField(
          controller: _name,
          decoration: InputDecoration(
            labelText: l10n.nameLabel,
            border: const OutlineInputBorder(),
          ),
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: 16),
        SegmentedButton<Gender>(
          segments: [
            ButtonSegment(value: Gender.female, label: Text(l10n.genderFemale)),
            ButtonSegment(value: Gender.male, label: Text(l10n.genderMale)),
          ],
          selected: _gender == null ? const {} : {_gender!},
          emptySelectionAllowed: true,
          onSelectionChanged: (sel) {
            if (sel.isNotEmpty) setState(() => _gender = sel.first);
          },
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _fantasy,
          decoration: InputDecoration(
            labelText: l10n.fantasyLabel,
            helperText: l10n.fantasyPrivacyHint,
            helperMaxLines: 2,
            border: const OutlineInputBorder(),
          ),
          textCapitalization: TextCapitalization.sentences,
          minLines: 1,
          maxLines: 3,
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _isComplete ? _submit : null,
          child: Text(widget.submitLabel),
        ),
      ],
    );
  }
}

/// Nota wstępna na starcie Setupu: sekretne życzenia mają pozostać wzajemnie
/// tajne. Stylem nawiązuje do innych kart informacyjnych w aplikacji.
class _IntroNote extends StatelessWidget {
  final String text;

  const _IntroNote({required this.text});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.visibility_off_outlined,
            color: scheme.onSecondaryContainer,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: scheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
