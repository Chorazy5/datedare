import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/game_level.dart';
import '../models/player.dart';
import '../services/settings_service.dart';
import '../services/task_repository.dart';
import '../state/game_controller.dart';
import '../theme/app_palette.dart';
import '../widgets/app_background.dart';
import 'game_play_screen.dart';

/// Wybór poziomu intensywności (3 karty). Po wyborze ładuje pulę zadań
/// danego poziomu i rozpoczyna partię.
class LevelSelectScreen extends StatefulWidget {
  final List<Player> players;

  /// Wstrzykiwalne repozytorium (testy mogą podać własny AssetBundle).
  final TaskRepository? repository;

  const LevelSelectScreen({super.key, required this.players, this.repository});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  bool _loading = false;

  // Język treści podąża za językiem UI (SettingsService). Wstrzyknięte repo
  // (testy) ma priorytet.
  TaskRepository get _repo =>
      widget.repository ??
      TaskRepository(
        language: context.read<SettingsService>().locale.languageCode,
      );

  Future<void> _start(Level level) async {
    setState(() => _loading = true);
    final controller = context.read<GameController>();
    try {
      final pool = await _repo.loadLevel(level);
      if (!mounted) return;
      controller.startGame(players: widget.players, level: level, pool: pool);
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const GamePlayScreen()));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = AppPalette.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.levelSelectTitle)),
      body: AppBackground(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : SafeArea(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _LevelCard(
                      title: l10n.levelWarmupName,
                      subtitle: l10n.levelWarmupSubtitle,
                      accent: palette.levelWarmup,
                      icon: Icons.local_bar,
                      onTap: () => _start(Level.warmup),
                    ),
                    _LevelCard(
                      title: l10n.levelHotName,
                      subtitle: l10n.levelHotSubtitle,
                      accent: palette.levelHot,
                      icon: Icons.local_fire_department,
                      onTap: () => _start(Level.hot),
                    ),
                    _LevelCard(
                      title: l10n.levelWildName,
                      subtitle: l10n.levelWildSubtitle,
                      accent: palette.levelWild,
                      icon: Icons.bolt,
                      onTap: () => _start(Level.wild),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color accent;
  final IconData icon;
  final VoidCallback onTap;

  const _LevelCard({
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Karta na ciemnej powierzchni (motyw), akcent niesie kolorowa ikona
    // i lewa krawędź w kolorze poziomu — czytelne na gradiencie Dusk.
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: accent.withValues(alpha: 0.5)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(20),
        leading: CircleAvatar(
          backgroundColor: accent.withValues(alpha: 0.18),
          foregroundColor: accent,
          child: Icon(icon),
        ),
        title: Text(title, style: Theme.of(context).textTheme.titleLarge),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(subtitle),
        ),
        trailing: Icon(Icons.chevron_right, color: accent),
        onTap: onTap,
      ),
    );
  }
}
