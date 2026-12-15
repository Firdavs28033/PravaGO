import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';

/// Original front-view car, drawn from primitives on a 200 x 140 grid.
class CarPainter extends CustomPainter {
  const CarPainter({
    this.body = PgArt.carBody,
    this.bodyShade = PgArt.carBodyShade,
  });

  final Color body;
  final Color bodyShade;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 200;
    final sy = size.height / 140;
    canvas.save();
    canvas.scale(sx, sy);

    final fill = Paint()..isAntiAlias = true;

    // Ground shadow.
    fill.color = PgArt.shadow;
    canvas.drawOval(const Rect.fromLTWH(10, 118, 180, 18), fill);

    // Tyres.
    fill.color = PgArt.tyre;
    for (final x in [26.0, 146.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 100, 28, 30),
          const Radius.circular(8),
        ),
        fill,
      );
    }

    // Mirrors.
    fill.color = bodyShade;
    canvas.drawOval(const Rect.fromLTWH(14, 58, 20, 12), fill);
    canvas.drawOval(const Rect.fromLTWH(166, 58, 20, 12), fill);

    // Cabin.
    final cabin = Path()
      ..moveTo(56, 26)
      ..quadraticBezierTo(100, 18, 144, 26)
      ..lineTo(166, 72)
      ..lineTo(34, 72)
      ..close();
    // Opaque base colour: a translucent one would fade the gradient.
    fill.color = const Color(0xFF000000);
    fill.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [body, bodyShade],
    ).createShader(const Rect.fromLTWH(34, 18, 132, 54));
    canvas.drawPath(cabin, fill);
    fill.shader = null;

    // Windshield.
    final glass = Path()
      ..moveTo(62, 33)
      ..quadraticBezierTo(100, 27, 138, 33)
      ..lineTo(154, 66)
      ..lineTo(46, 66)
      ..close();
    // Opaque base colour: a translucent one would fade the gradient.
    fill.color = const Color(0xFF000000);
    fill.shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [PgArt.carGlassTop, PgArt.carGlassBottom],
    ).createShader(const Rect.fromLTWH(46, 27, 108, 39));
    canvas.drawPath(glass, fill);
    fill.shader = null;
    // Glass reflection.
    fill.color = const Color(0x33FFFFFF);
    canvas.drawPath(
      Path()
        ..moveTo(70, 34)
        ..lineTo(88, 32)
        ..lineTo(70, 64)
        ..lineTo(54, 64)
        ..close(),
      fill,
    );

    // Main body.
    final bodyRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(16, 64, 168, 50),
      const Radius.circular(20),
    );
    // Opaque base colour: a translucent one would fade the gradient.
    fill.color = const Color(0xFF000000);
    fill.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [body, Color.lerp(body, bodyShade, 0.85)!],
    ).createShader(bodyRect.outerRect);
    canvas.drawRRect(bodyRect, fill);
    fill.shader = null;

    // Headlights.
    for (final left in [24.0, 140.0]) {
      final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, 76, 36, 13),
        const Radius.circular(6),
      );
      fill.color = PgArt.carGlassTop;
      canvas.drawRRect(r, fill);
      fill.color = PgArt.headlight;
      canvas.drawRRect(r.deflate(3), fill);
    }

    // Grille.
    final grille = RRect.fromRectAndRadius(
      const Rect.fromLTWH(70, 80, 60, 20),
      const Radius.circular(8),
    );
    fill.color = PgArt.carGlassTop;
    canvas.drawRRect(grille, fill);
    final line = Paint()
      ..color = PgArt.asphaltLight
      ..strokeWidth = 1.6;
    for (var y = 85.0; y < 98; y += 4) {
      canvas.drawLine(Offset(76, y), Offset(124, y), line);
    }

    // Brand-coloured badge on the grille.
    fill.color = PgColors.secondary;
    canvas.drawCircle(const Offset(100, 90), 4, fill);

    // Plate.
    fill.color = PgArt.marking;
    final plate = RRect.fromRectAndRadius(
      const Rect.fromLTWH(84, 102, 32, 9),
      const Radius.circular(2),
    );
    canvas.drawRRect(plate, fill);
    canvas.drawRRect(
      plate,
      Paint()
        ..color = PgArt.asphaltLight
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(CarPainter oldDelegate) =>
      oldDelegate.body != body || oldDelegate.bodyShade != bodyShade;
}
