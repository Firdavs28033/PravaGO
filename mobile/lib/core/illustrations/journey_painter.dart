import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';

enum JourneyStop { done, current, locked }

/// Original winding learning road with milestone stops (bottom = start).
class JourneyPainter extends CustomPainter {
  const JourneyPainter({
    required this.stops,
    required this.track,
    required this.lockedColor,
  });

  final List<JourneyStop> stops;
  final Color track;
  final Color lockedColor;

  /// Positions of the stops in 0..1 space, shared with the widget that
  /// places labels.
  static List<Offset> layout(int n) => [
    for (var i = 0; i < n; i++)
      Offset(i.isEven ? 0.28 : 0.72, 1 - (i + 0.5) / n),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final pts = layout(stops.length)
        .map((o) => Offset(o.dx * size.width, o.dy * size.height))
        .toList();
    if (pts.isEmpty) return;

    final path = Path()..moveTo(pts.first.dx, size.height);
    path.lineTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      final a = pts[i - 1];
      final b = pts[i];
      final midY = (a.dy + b.dy) / 2;
      path.cubicTo(a.dx, midY, b.dx, midY, b.dx, b.dy);
    }

    final roadPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 22
      ..color = track;
    canvas.drawPath(path, roadPaint);

    // Completed part of the road in brand green.
    final doneCount = stops.where((s) => s == JourneyStop.done).length;
    if (doneCount > 0) {
      final metrics = path.computeMetrics().first;
      final segment = metrics.length * ((doneCount) / stops.length);
      canvas.drawPath(
        metrics.extractPath(0, segment),
        roadPaint..color = PgColors.secondary,
      );
    }

    final dash = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = PgArt.marking.withValues(alpha: 0.8);
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 16) {
        canvas.drawPath(m.extractPath(d, d + 7), dash);
      }
    }

    for (var i = 0; i < pts.length; i++) {
      final s = stops[i];
      final c = pts[i];
      final fill = Paint()
        ..color = switch (s) {
          JourneyStop.done => PgColors.secondary,
          JourneyStop.current => PgColors.primary,
          JourneyStop.locked => lockedColor,
        };
      if (s == JourneyStop.current) {
        canvas.drawCircle(
          c,
          24,
          Paint()..color = PgColors.primary.withValues(alpha: 0.2),
        );
      }
      canvas
        ..drawCircle(c, 17, Paint()..color = PgArt.marking)
        ..drawCircle(c, 14, fill);
      if (s == JourneyStop.done) {
        final tick = Paint()
          ..color = PgArt.marking
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round;
        canvas.drawPath(
          Path()
            ..moveTo(c.dx - 6, c.dy)
            ..lineTo(c.dx - 1.5, c.dy + 5)
            ..lineTo(c.dx + 6.5, c.dy - 5),
          tick,
        );
      }
    }
  }

  @override
  bool shouldRepaint(JourneyPainter oldDelegate) =>
      oldDelegate.stops != stops || oldDelegate.track != track;
}
