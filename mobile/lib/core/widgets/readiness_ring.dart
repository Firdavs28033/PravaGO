import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import 'motion.dart';

/// Circular readiness indicator. [value] null means "not assessed yet": the
/// ring stays empty and shows a dash instead of an invented number.
class ReadinessRing extends StatelessWidget {
  const ReadinessRing({
    super.key,
    required this.value,
    this.size = 120,
    this.caption,
  });

  final double? value;
  final double size;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final target = (value ?? 0).clamp(0.0, 1.0);
    final label = value == null ? '—' : '${(target * 100).round()}%';
    return Semantics(
      label: caption,
      value: label,
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: target),
          duration: PgMotionScope.duration(
            context,
            const Duration(milliseconds: 900),
          ),
          curve: Curves.easeOutCubic,
          builder: (context, v, _) => SizedBox.square(
            dimension: size,
            child: CustomPaint(
              painter: _RingPainter(
                value: v,
                track: context.pg.track,
                stroke: size * 0.09,
              ),
              child: Center(
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: PgTextScale.compact,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        child: Text(
                          label,
                          style: context.text.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: size * 0.22,
                          ),
                        ),
                      ),
                      if (caption != null)
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: size * 0.1),
                          child: Text(
                            caption!,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.labelSmall?.copyWith(
                              color: context.pg.mutedText,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.value,
    required this.track,
    required this.stroke,
  });

  final double value;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;
    canvas.drawArc(r, 0, math.pi * 2, false, base);
    if (value <= 0) return;
    final fg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
        colors: [PgColors.successOnDark, PgColors.secondary],
      ).createShader(rect);
    canvas.drawArc(r, -math.pi / 2, math.pi * 2 * value, false, fg);
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.track != track;
}
