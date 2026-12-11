import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';
import 'car_painter.dart';

/// Hero scene for splash and onboarding: sky, an original city skyline
/// (generic domes and a tower), a perspective road and the PravaGO car.
class RoadScene extends StatelessWidget {
  const RoadScene({super.key, this.height = 220});

  final double height;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(PgRadius.xl),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: _ScenePainter(dark: dark),
            child: const Align(
              alignment: Alignment(0, 0.92),
              child: FractionallySizedBox(
                widthFactor: 0.46,
                child: AspectRatio(
                  aspectRatio: 200 / 140,
                  child: CustomPaint(painter: CarPainter()),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter({required this.dark});

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final horizon = h * 0.58;
    final paint = Paint()..isAntiAlias = true;

    // Sky.
    paint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: dark
          ? const [PgArt.skyTopDark, PgArt.skyBottomDark]
          : const [PgArt.skyTop, PgArt.skyBottom],
    ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, paint);
    paint.shader = null;

    // Sun / moon.
    paint.color = dark ? PgColors.slate200 : PgColors.warning;
    canvas.drawCircle(Offset(w * 0.82, h * 0.18), h * 0.07, paint);

    // Far skyline.
    paint.color = dark ? PgColors.indigoDeep : PgArt.skylineFar;
    final far = Path()..moveTo(0, horizon);
    final blocks = [0.06, 0.10, 0.07, 0.12, 0.08, 0.11, 0.09, 0.13, 0.07, 0.10];
    var x = 0.0;
    for (final b in blocks) {
      final bw = w / blocks.length;
      far
        ..lineTo(x, horizon - h * b)
        ..lineTo(x + bw * 0.8, horizon - h * b)
        ..lineTo(x + bw * 0.8, horizon);
      x += bw;
    }
    far
      ..lineTo(w, horizon)
      ..close();
    canvas.drawPath(far, paint);

    // Near skyline: tower on the left, domed buildings on the right.
    paint.color = dark ? PgColors.primary : PgArt.skyline;
    final tx = w * 0.16;
    canvas
      ..drawRect(
        Rect.fromLTRB(tx - 2, horizon - h * 0.42, tx + 2, horizon),
        paint,
      )
      ..drawCircle(Offset(tx, horizon - h * 0.30), h * 0.03, paint)
      ..drawPath(
        Path()
          ..moveTo(tx - 12, horizon)
          ..lineTo(tx, horizon - h * 0.18)
          ..lineTo(tx + 12, horizon)
          ..close(),
        paint,
      );
    for (final (cx, r) in [(0.62, 0.075), (0.76, 0.055), (0.88, 0.065)]) {
      final c = Offset(w * cx, horizon - h * 0.12);
      canvas
        ..drawRect(
          Rect.fromLTRB(c.dx - h * r, c.dy, c.dx + h * r, horizon),
          paint,
        )
        ..drawCircle(c, h * r, paint)
        ..drawRect(
          Rect.fromLTRB(c.dx - 1.5, c.dy - h * r - 8, c.dx + 1.5, c.dy - h * r),
          paint,
        );
    }
    // Minaret.
    canvas.drawRect(
      Rect.fromLTRB(w * 0.70 - 3, horizon - h * 0.30, w * 0.70 + 3, horizon),
      paint,
    );

    // Ground.
    paint.color = dark ? PgColors.successText : PgArt.grass;
    canvas.drawRect(Rect.fromLTRB(0, horizon, w, h), paint);

    // Road in perspective.
    paint.color = PgArt.asphalt;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.47, horizon)
        ..lineTo(w * 0.53, horizon)
        ..lineTo(w * 0.95, h)
        ..lineTo(w * 0.05, h)
        ..close(),
      paint,
    );
    // Centre dashes.
    paint.color = PgArt.marking;
    for (final (t0, t1) in [(0.05, 0.12), (0.2, 0.32), (0.42, 0.6)]) {
      final y0 = horizon + (h - horizon) * t0;
      final y1 = horizon + (h - horizon) * t1;
      final hw0 = 0.6 + 3 * t0;
      final hw1 = 0.6 + 3 * t1;
      canvas.drawPath(
        Path()
          ..moveTo(w / 2 - hw0, y0)
          ..lineTo(w / 2 + hw0, y0)
          ..lineTo(w / 2 + hw1, y1)
          ..lineTo(w / 2 - hw1, y1)
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_ScenePainter oldDelegate) => oldDelegate.dark != dark;
}
