import 'package:flutter/material.dart';

import '../theme/app_palette.dart';

/// Tło ekranu z gradientem motywu (Dusk). Maluje gradient pod całym `body`.
///
/// Użycie: owiń `body` Scaffolda. Scaffold może zostać przezroczysty lub nie —
/// gradient i tak wypełnia obszar `body`.
class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // SizedBox.expand wymusza wypełnienie całego `body` (na niektórych
    // urządzeniach body bywa luźne w szerokości — bez tego gradient i treść
    // zwężają się do szerokości zawartości). Przekazuje też ciasne
    // ograniczenia w dół, więc treść również wypełnia ekran.
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppPalette.of(context).backgroundGradient,
      ),
      child: SizedBox.expand(child: child),
    );
  }
}
