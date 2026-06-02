import 'package:flutter/material.dart';

/// Kolumna odporna na overflow. Domyślnie wypełnia dostępną wysokość (więc
/// `mainAxisAlignment.center` nadal centruje treść), a gdy treść przerasta
/// ekran (duża czcionka systemowa / mały ekran) — pozwala ją przewinąć.
///
/// `intrinsic: true` owija zawartość w `IntrinsicHeight` — wymagane, gdy w
/// dzieciach jest `Expanded`/`Spacer` (np. ekran rozgrywki).
class ScrollSafeColumn extends StatelessWidget {
  final List<Widget> children;
  final MainAxisAlignment mainAxisAlignment;
  final EdgeInsets padding;
  final bool intrinsic;

  const ScrollSafeColumn({
    super.key,
    required this.children,
    this.mainAxisAlignment = MainAxisAlignment.center,
    this.padding = EdgeInsets.zero,
    this.intrinsic = false,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        Widget column = Column(
          mainAxisAlignment: mainAxisAlignment,
          children: children,
        );
        if (intrinsic) column = IntrinsicHeight(child: column);
        return SingleChildScrollView(
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight - padding.vertical,
            ),
            child: column,
          ),
        );
      },
    );
  }
}
