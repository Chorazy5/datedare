import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../state/game_controller.dart';
import '../widgets/banner_ad_widget.dart';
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
      body: SafeArea(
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
              child: Column(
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
                      child: Text(
                        task == null
                            ? l10n.noTaskAvailable
                            : task.render(
                                actor: actor.name,
                                target: target.name,
                                actorGender: actor.gender,
                                targetGender: target.gender,
                              ),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    icon: const Icon(Icons.check),
                    label: Text(l10n.resultSuccess),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.green,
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
                      foregroundColor: Colors.red,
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (final p in players)
          Chip(label: Text(l10n.scoreLabel(p.name, p.score))),
      ],
    );
  }
}
