import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';

/// Original top-down four-way intersection used by Traffic Lab previews.
/// [arrowProgress] (0..1) draws the suggested path of the learner's car.
class IntersectionPainter extends CustomPainter {
  const IntersectionPainter({this.arrowProgress = 1});

  final double arrowProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = Paint()..isAntiAlias = true;
    final road = w * 0.36;
    final cx = w / 2;
    final cy = h / 2;

    // Grass and trees.
    p.color = PgArt.grass;
    canvas.drawRect(Offset.zero & size, p);
    p.color = PgArt.tree;
    final rnd = math.Random(7);
    for (var i = 0; i < 16; i++) {
      final qx = i.isEven
          ? rnd.nextDouble() * (cx - road / 2 - 12) + 6
          : cx + road / 2 + 6 + rnd.nextDouble() * (cx - road / 2 - 12);
      final qy = i % 4 < 2
          ? rnd.nextDouble() * (cy - road / 2 - 12) + 6
          : cy + road / 2 + 6 + rnd.nextDouble() * (cy - road / 2 - 12);
      canvas.drawCircle(Offset(qx, qy), w * 0.028, p);
    }

    // Roads.
    p.color = PgArt.asphalt;
    canvas
      ..drawRect(Rect.fromLTWH(cx - road / 2, 0, road, h), p)
      ..drawRect(Rect.fromLTWH(0, cy - road / 2, w, road), p);

    // Centre dashes (outside the junction box).
    final dash = Paint()
      ..color = PgArt.marking
      ..strokeWidth = w * 0.008;
    void dashed(Offset a, Offset b) {
      const n = 4;
      for (var i = 0; i < n; i++) {
        final t0 = i / n;
        final t1 = t0 + 0.5 / n;
        canvas.drawLine(Offset.lerp(a, b, t0)!, Offset.lerp(a, b, t1)!, dash);
      }
    }

    final box = road / 2 + w * 0.13;
    dashed(Offset(cx, 0), Offset(cx, cy - box));
    dashed(Offset(cx, cy + box), Offset(cx, h));
    dashed(Offset.zero.translate(0, cy), Offset(cx - box, cy));
    dashed(Offset(cx + box, cy), Offset(w, cy));

    // Zebra crossings.
    p.color = PgArt.marking;
    final stripe = road / 9;
    for (var i = 0; i < 4; i++) {
      final o = -road / 2 + stripe * (2 * i + 1.2);
      canvas
        ..drawRect(
          Rect.fromLTWH(cx + o, cy + road / 2 + 2, stripe, w * 0.045),
          p,
        )
        ..drawRect(
          Rect.fromLTWH(
            cx + o,
            cy - road / 2 - 2 - w * 0.045,
            stripe,
            w * 0.045,
          ),
          p,
        )
        ..drawRect(
          Rect.fromLTWH(
            cx - road / 2 - 2 - w * 0.045,
            cy + o,
            w * 0.045,
            stripe,
          ),
          p,
        )
        ..drawRect(
          Rect.fromLTWH(cx + road / 2 + 2, cy + o, w * 0.045, stripe),
          p,
        );
    }

    // Cars: blue from the left, yellow from the right, learner from below.
    _car(
      canvas,
      Offset(cx - road * 0.95, cy + road * 0.22),
      w,
      PgArt.carBlue,
      horizontal: true,
    );
    _car(
      canvas,
      Offset(cx + road * 0.95, cy - road * 0.22),
      w,
      PgArt.carYellow,
      horizontal: true,
    );
    _car(
      canvas,
      Offset(cx + road * 0.22, cy + road * 1.0),
      w,
      PgArt.carBody,
      horizontal: false,
    );

    // Yield sign at the learner's approach.
    final sign = Offset(cx + road / 2 + w * 0.1, cy + road / 2 + w * 0.1);
    final s = w * 0.06;
    final tri = Path()
      ..moveTo(sign.dx - s, sign.dy - s * 0.7)
      ..lineTo(sign.dx + s, sign.dy - s * 0.7)
      ..lineTo(sign.dx, sign.dy + s)
      ..close();
    p.color = PgArt.signRed;
    canvas.drawPath(tri, p);
    p.color = PgArt.marking;
    canvas.drawPath(
      Path()
        ..moveTo(sign.dx - s * 0.55, sign.dy - s * 0.42)
        ..lineTo(sign.dx + s * 0.55, sign.dy - s * 0.42)
        ..lineTo(sign.dx, sign.dy + s * 0.5)
        ..close(),
      p,
    );

    // Suggested path arrow (straight ahead).
    if (arrowProgress > 0) {
      final start = Offset(cx + road * 0.22, cy + road * 0.62);
      final end = Offset(cx + road * 0.22, cy - road * 0.55);
      final tip = Offset.lerp(start, end, arrowProgress.clamp(0, 1))!;
      final arrow = Paint()
        ..color = PgColors.secondary
        ..strokeWidth = w * 0.045
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(start, tip, arrow);
      final head = w * 0.06;
      p.color = PgColors.secondary;
      canvas.drawPath(
        Path()
          ..moveTo(tip.dx - head, tip.dy + head * 0.2)
          ..lineTo(tip.dx + head, tip.dy + head * 0.2)
          ..lineTo(tip.dx, tip.dy - head)
          ..close(),
        p,
      );
    }
  }

  void _car(
    Canvas canvas,
    Offset c,
    double w,
    Color color, {
    required bool horizontal,
  }) {
    final long = w * 0.13;
    final short = w * 0.075;
    final rect = Rect.fromCenter(
      center: c,
      width: horizontal ? long : short,
      height: horizontal ? short : long,
    );
    final p = Paint()..isAntiAlias = true;
    p.color = PgArt.shadow;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.shift(const Offset(1.5, 2)),
        Radius.circular(w * 0.02),
      ),
      p,
    );
    p.color = color;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(w * 0.02)),
      p,
    );
    p.color = PgArt.carGlassTop;
    final glass = horizontal
        ? Rect.fromLTWH(
            rect.left + long * 0.3,
            rect.top + short * 0.15,
            long * 0.4,
            short * 0.7,
          )
        : Rect.fromLTWH(
            rect.left + short * 0.15,
            rect.top + long * 0.3,
            short * 0.7,
            long * 0.4,
          );
    canvas.drawRRect(
      RRect.fromRectAndRadius(glass, Radius.circular(w * 0.01)),
      p,
    );
  }

  @override
  bool shouldRepaint(IntersectionPainter oldDelegate) =>
      oldDelegate.arrowProgress != arrowProgress;
}

/// Square intersection art that fills any box (cover fit), so it never
/// stretches in wide cards.
class IntersectionArt extends StatelessWidget {
  const IntersectionArt({super.key, this.arrowProgress = 1});

  final double arrowProgress;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox.square(
          dimension: 320,
          child: CustomPaint(
            painter: IntersectionPainter(arrowProgress: arrowProgress),
          ),
        ),
      ),
    ),
  );
}
