import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../state/game_controller.dart';
import '../theme/app_palette.dart';
import '../widgets/app_background.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/scroll_safe_column.dart';
import 'game_end_screen.dart';

/// Rozgrywka: zadanie z podstawionymi imionami, licznik x/10, pasek wyniku
/// i 3 przyciski wyniku.
class GamePlayScreen extends StatelessWidget {
  const GamePlayScreen({super.key});

  void _handleResult(BuildContext context, TaskResult result) {
    final controller = context.read<GameController>();
    controller.recordResult(result);
    if (controller.isGameOver) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const GameEndScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      bottomNavigationBar: const SafeArea(child: BannerAdWidget()),
      body: AppBackground(
        child: SafeArea(
          child: Consumer<GameController>(
            builder: (context, controller, _) {
              if (controller.isGameOver) {
                return const SizedBox.shrink();
              }
              final actor = controller.actor;
              final target = controller.target;
              final task = controller.currentTask;

              return Padding(
                padding: const EdgeInsets.all(20),
                child: ScrollSafeColumn(
                  mainAxisAlignment: MainAxisAlignment.start,
                  intrinsic: true,
                  children: [
                    _ScoreBar(controller: controller),
                    const SizedBox(height: 12),
                    Text(
                      l10n.taskCounter(
                        controller.actorTaskNumber,
                        controller.tasksPerPlayer,
                      ),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      l10n.turnLabel(actor.name),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 24),
                    Expanded(
                      child: Center(
                        child: _TaskCard(
                          text: task == null
                              ? l10n.noTaskAvailable
                              : task.render(
                                  actor: actor.name,
                                  target: target.name,
                                  actorGender: actor.gender,
                                  targetGender: target.gender,
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      icon: const Icon(Icons.check),
                      label: Text(l10n.resultSuccess),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppPalette.of(context).success,
                        foregroundColor: Colors.black,
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: () =>
                          _handleResult(context, TaskResult.success),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.close),
                      label: Text(l10n.resultFail),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: () => _handleResult(context, TaskResult.fail),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.block),
                      label: Text(l10n.resultRefuse),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        foregroundColor: AppPalette.of(context).danger,
                        side: BorderSide(color: AppPalette.of(context).danger),
                      ),
                      onPressed: () =>
                          _handleResult(context, TaskResult.refuse),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Karta z treścią aktualnego zadania — wyeksponowana na ciemnym tle.
class _TaskCard extends StatelessWidget {
  final String text;

  const _TaskCard({required this.text});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: scheme.outline),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
    );
  }
}

class _ScoreBar extends StatelessWidget {
  final GameController controller;

  const _ScoreBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final players = controller.players;
    // Wrap (nie Row) + ograniczona szerokość etykiety: przy dużej czcionce /
    // małym ekranie chipy zawijają się zamiast wychodzić poza ekran.
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        for (final p in players)
          Chip(
            label: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 180),
              child: Text(
                l10n.scoreLabel(p.name, p.score),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
      ],
    );
  }
}
