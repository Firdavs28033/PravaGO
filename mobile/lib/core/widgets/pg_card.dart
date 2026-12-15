import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';

/// Rounded surface card from the approved reference (radius 16, soft shadow).
class PgCard extends StatelessWidget {
  const PgCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(PgSpace.lg),
    this.onTap,
    this.gradient,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(PgRadius.lg);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? context.pg.card) : null,
        gradient: gradient,
        borderRadius: radius,
        border: Border.all(color: borderColor ?? context.pg.border),
        boxShadow: dark ? null : PgShadows.card,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
