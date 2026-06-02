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
    return Container(
      decoration: BoxDecoration(
        gradient: AppPalette.of(context).backgroundGradient,
      ),
      child: child,
    );
  }
}
