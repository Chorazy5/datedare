import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../services/interstitial_ad_service.dart';
import '../state/game_controller.dart';
import '../widgets/app_background.dart';

/// Koniec gry: zwycięzca lub remis + przypomnienie fantazji przegranego.
class GameEndScreen extends StatefulWidget {
  const GameEndScreen({super.key});

  @override
  State<GameEndScreen> createState() => _GameEndScreenState();
}

class _GameEndScreenState extends State<GameEndScreen> {
  @override
  void initState() {
    super.initState();
    // Preład interstitiala — pokazany przy powrocie do menu. Użytkownik
    // czyta wynik, więc reklama zwykle zdąży się załadować (a jak nie —
    // fallback w serwisie od razu wykona nawigację).
    context.read<InterstitialAdService>().loadAd();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.read<GameController>();
    final winner = controller.winner;
    final loser = controller.loser;

    final headline = winner == null
        ? l10n.drawAnnounce
        : l10n.winnerAnnounce(winner.name);
    // Przy remisie nie ma przegranego — ujawniamy sekretne życzenia obojga,
    // żeby mogli je spełnić nawzajem. Inaczej przegrany spełnia życzenie zwycięzcy.
    final fantasyLine = (winner == null || loser == null)
        ? [
            l10n.drawFantasyReminder,
            for (final p in controller.players)
              l10n.playerWishLine(p.name, p.fantasy),
          ].join('\n\n')
        : l10n.loserFantasyReminder(loser.name, winner.name, winner.fantasy);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.gameEndTitle),
        automaticallyImplyLeading: false,
      ),
      body: AppBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.emoji_events,
                  size: 80,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                const SizedBox(height: 16),
                Text(
                  headline,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 16),
                for (final p in controller.players)
                  Text(
                    l10n.scoreLabel(p.name, p.score),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                const SizedBox(height: 24),
                Card(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      fantasyLine,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: () {
                    final navigator = Navigator.of(context);
                    // Interstitial na koniec partii, a po zamknięciu (lub od
                    // razu, gdy brak reklamy) powrót do menu — czyścimy stos.
                    context.read<InterstitialAdService>().showThenNavigate(
                      () => navigator.popUntil((route) => route.isFirst),
                    );
                  },
                  child: Text(l10n.backHomeButton),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
