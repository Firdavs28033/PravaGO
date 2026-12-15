import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import 'motion.dart';

/// Green linear progress from the reference. [value] null renders an empty
/// track (no invented progress).
class PgProgressBar extends StatelessWidget {
  const PgProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.onDark = false,
  });

  final double? value;
  final double height;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final v = (value ?? 0).clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(PgRadius.full),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(
              color: onDark
                  ? PgArt.marking.withValues(alpha: 0.25)
                  : context.pg.track,
            ),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: v),
              duration: PgMotionScope.duration(
                context,
                const Duration(milliseconds: 700),
              ),
              curve: Curves.easeOutCubic,
              builder: (context, x, _) => FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: x,
                child: const DecoratedBox(
                  decoration: BoxDecoration(gradient: PgGradients.success),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
