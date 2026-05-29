import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/game_level.dart';
import '../models/player.dart';
import '../services/task_repository.dart';
import '../state/game_controller.dart';
import 'game_play_screen.dart';

/// Wybór poziomu intensywności (3 karty). Po wyborze ładuje pulę zadań
/// danego poziomu i rozpoczyna partię.
class LevelSelectScreen extends StatefulWidget {
  final List<Player> players;

  /// Wstrzykiwalne repozytorium (testy mogą podać własny AssetBundle).
  final TaskRepository? repository;

  const LevelSelectScreen({
    super.key,
    required this.players,
    this.repository,
  });

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  bool _loading = false;

  TaskRepository get _repo => widget.repository ?? TaskRepository();

  Future<void> _start(Level level) async {
    setState(() => _loading = true);
    final controller = context.read<GameController>();
    try {
      final pool = await _repo.loadLevel(level);
      if (!mounted) return;
      controller.startGame(
        players: widget.players,
        level: level,
        pool: pool,
      );
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const GamePlayScreen()),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.levelSelectTitle)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _LevelCard(
                    title: l10n.levelWarmupName,
                    subtitle: l10n.levelWarmupSubtitle,
                    color: Colors.green.shade100,
                    onTap: () => _start(Level.warmup),
                  ),
                  _LevelCard(
                    title: l10n.levelHotName,
                    subtitle: l10n.levelHotSubtitle,
                    color: Colors.orange.shade100,
                    onTap: () => _start(Level.hot),
                  ),
                  _LevelCard(
                    title: l10n.levelWildName,
                    subtitle: l10n.levelWildSubtitle,
                    color: Colors.red.shade100,
                    onTap: () => _start(Level.wild),
                  ),
                ],
              ),
            ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _LevelCard({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        contentPadding: const EdgeInsets.all(20),
        title: Text(title, style: Theme.of(context).textTheme.titleLarge),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(subtitle),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
