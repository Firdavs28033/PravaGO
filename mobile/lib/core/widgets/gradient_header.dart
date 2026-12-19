import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';

/// Blue-violet hero header with rounded bottom corners (home dashboard).
class GradientHeader extends StatelessWidget {
  const GradientHeader({super.key, required this.child});

  final Widget child;

  @override
  // The header is always the dark gradient, so the status bar above it
  // needs light icons in both themes.
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: PgGradients.hero,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(PgRadius.xl + 4),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            PgSpace.screen,
            PgSpace.lg,
            PgSpace.screen,
            PgSpace.xxl,
          ),
          child: child,
        ),
      ),
    ),
  );
}
