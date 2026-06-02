import 'package:flutter/material.dart';

import '../widgets/app_background.dart';

/// Czysty ekran ładowania (Flutter): logo na gradiencie Dusk. Pokazywany,
/// dopóki trwa inicjalizacja (zgoda UMP, reklamy, ustawienia) — zastępuje
/// systemowy splash Androida 12+ (który maskuje ikonę w kółko).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Center(
          child: Image.asset(
            'assets/icon/icon_foreground.png',
            width: 200,
            height: 200,
          ),
        ),
      ),
    );
  }
}
