import 'dart:math' as math;
import 'dart:ui';

/// A vehicle's way through the junction, measured once.
class ScenePath {
  ScenePath._(this.path, this._metric);

  /// Parses the subset of SVG path data that scenes use: absolute
  /// M, L, H, V, Q and C with one starting point.
  factory ScenePath.parse(String data) {
    final path = Path();
    var x = 0.0;
    var y = 0.0;
    var started = false;
    var end = 0;
    for (final m in _command.allMatches(data)) {
      if (m.start != end) throw FormatException('Bad path', data, end);
      end = m.end;
      final n = [
        for (final v in _number.allMatches(m[2]!)) double.parse(v[0]!),
      ];
      final size = _sizes[m[1]]!;
      if (n.isEmpty || n.length % size != 0 || started == (m[1] == 'M')) {
        throw FormatException('Bad path', data, m.start);
      }
      if (m[1] == 'M' && n.length != 2) {
        throw FormatException('Bad path', data, m.start);
      }
      for (var i = 0; i < n.length; i += size) {
        switch (m[1]) {
          case 'M':
            path.moveTo(x = n[0], y = n[1]);
            started = true;
          case 'L':
            path.lineTo(x = n[i], y = n[i + 1]);
          case 'H':
            path.lineTo(x = n[i], y);
          case 'V':
            path.lineTo(x, y = n[i]);
          case 'Q':
            path.quadraticBezierTo(n[i], n[i + 1], x = n[i + 2], y = n[i + 3]);
          case 'C':
            path.cubicTo(
              n[i],
              n[i + 1],
              n[i + 2],
              n[i + 3],
              x = n[i + 4],
              y = n[i + 5],
            );
        }
      }
    }
    final metrics = path.computeMetrics().toList();
    if (end != data.length || metrics.length != 1) {
      throw FormatException('Bad path', data, end);
    }
    return ScenePath._(path, metrics.single);
  }

  static final _command = RegExp(r'([MLHVQC])([-0-9., ]+)');
  static final _number = RegExp(r'-?\d+(?:\.\d+)?');
  static const _sizes = {'M': 2, 'L': 2, 'H': 1, 'V': 1, 'Q': 4, 'C': 6};

  final Path path;
  final PathMetric _metric;

  double get length => _metric.length;

  Offset at(double s) =>
      _metric.getTangentForOffset(s.clamp(0.0, length))!.position;

  /// Direction of travel at [s], in radians (clockwise from the x axis).
  double angleAt(double s) {
    final d = at(s + 1) - at(s);
    return math.atan2(d.dy, d.dx);
  }

  Path between(double from, double to) => _metric.extractPath(from, to);
}

/// [source] cut into dashes; [pattern] is dash length, gap length.
Path dashed(Path source, (double, double) pattern) {
  final (dash, gap) = pattern;
  final out = Path();
  for (final m in source.computeMetrics()) {
    for (var s = 0.0; s < m.length; s += dash + gap) {
      out.addPath(m.extractPath(s, math.min(s + dash, m.length)), Offset.zero);
    }
  }
  return out;
}
