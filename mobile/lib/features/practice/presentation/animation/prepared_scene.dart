import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../domain/scene.dart';
import 'scene_path.dart';

/// A scene ready to draw: pictures decoded at the size they are shown, and
/// everything that never moves flattened into one image. A frame is then one
/// background blit plus a few small sprites, which low-end phones can keep up
/// with. Owns native images: call [dispose].
class PreparedScene {
  PreparedScene._(this.scene, this._scale, this._sprites);

  final Scene scene;

  /// Physical pixels per scene unit.
  final double _scale;
  final Map<String, _Sprite> _sprites;

  /// One, or one per route when the rails differ.
  final List<ui.Image> _backgrounds = [];
  late final List<_Car> _cars;
  final Map<String, TextPainter> _tags = {};

  /// Decodes [pictures] (name -> encoded image) and draws the background for
  /// a surface [pixelWidth] physical pixels wide.
  static Future<PreparedScene> prepare(
    Scene scene,
    Map<String, Uint8List> pictures, {
    required int pixelWidth,
  }) async {
    final scale = pixelWidth / kSceneWidth;
    final p = PreparedScene._(scene, scale, {});
    try {
      // Paths first: they are cheap and the most likely thing to be wrong.
      p._cars = [for (final c in scene.cars) _Car(c)];
      await Future.wait([
        for (final MapEntry(key: name, value: width) in scene.sprites.entries)
          p._load(name, width, pictures),
      ]);
      for (final c in scene.cars.where((c) => c.hue != 0)) {
        await p._recolour(c);
      }
      final layers = scene.railsFollowRoute ? scene.routes.length : 1;
      for (var route = 0; route < layers; route++) {
        p._backgrounds.add(
          await _record(
            (c) => p._paintStatic(c, route),
            pixelWidth,
            (kSceneHeight * scale).round(),
            scale,
          ),
        );
      }
      return p;
    } on Object {
      p._disposeImages();
      rethrow;
    }
  }

  void dispose() {
    _disposeImages();
    for (final t in _tags.values) {
      t.dispose();
    }
  }

  void _disposeImages() {
    for (final b in _backgrounds) {
      b.dispose();
    }
    _backgrounds.clear();
    for (final s in _sprites.values) {
      s.dispose();
    }
    _sprites.clear();
  }

  static Future<ui.Image> _record(
    void Function(Canvas) paint,
    int width,
    int height,
    double scale,
  ) async {
    final recorder = ui.PictureRecorder();
    paint(Canvas(recorder)..scale(scale));
    final picture = recorder.endRecording();
    try {
      return await picture.toImage(width, height);
    } finally {
      picture.dispose();
    }
  }

  Future<void> _load(
    String name,
    double width,
    Map<String, Uint8List> pictures,
  ) async {
    final bytes = pictures[name];
    if (bytes == null) throw FormatException('Missing picture', name);
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final codec = await ui.instantiateImageCodecWithSize(
      buffer,
      getTargetSize: (w, _) =>
          ui.TargetImageSize(width: math.min(w, (width * _scale).ceil())),
    );
    try {
      final image = (await codec.getNextFrame()).image;
      _sprites[name] = _Sprite(image, await _shadowOf(image, width));
    } finally {
      codec.dispose();
    }
  }

  /// Blurred outline of a sprite, at half size: blurring once here is far
  /// cheaper than blurring on every frame.
  Future<_Shadow> _shadowOf(ui.Image image, double width) async {
    const sigma = 2.5; // scene units
    const margin = sigma * 3;
    final size = Size(width, width * image.height / image.width);
    final full = Size(size.width + 2 * margin, size.height + 2 * margin);
    final scale = _scale / 2;
    final shadow = await _record(
      (c) => c.drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        const Offset(margin, margin) & size,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..imageFilter = ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma)
          ..colorFilter = const ColorFilter.mode(
            PgSceneArt.shadow,
            BlendMode.srcIn,
          ),
      ),
      math.max(1, (full.width * scale).ceil()),
      math.max(1, (full.height * scale).ceil()),
      scale,
    );
    return _Shadow(shadow, full.width / width);
  }

  static String _key(SceneCar c) =>
      c.hue == 0 ? c.sprite : '${c.sprite}@${c.hue}';

  Future<void> _recolour(SceneCar c) async {
    if (_sprites.containsKey(_key(c))) return;
    final plain = _sprites[c.sprite]!;
    final image = await _record(
      (canvas) => canvas.drawImage(
        plain.image,
        Offset.zero,
        Paint()..colorFilter = ColorFilter.matrix(_hueRotation(c.hue)),
      ),
      plain.image.width,
      plain.image.height,
      1,
    );
    _sprites[_key(c)] = _Sprite(
      image,
      _Shadow(plain.shadow.image.clone(), plain.shadow.ratio),
    );
  }

  /// The CSS `hue-rotate()` matrix.
  static List<double> _hueRotation(double degrees) {
    final a = degrees * math.pi / 180;
    final c = math.cos(a);
    final s = math.sin(a);
    return [
      .213 + c * .787 - s * .213, .715 - c * .715 - s * .715, //
      .072 - c * .072 + s * .928, 0, 0,
      .213 - c * .213 + s * .143, .715 + c * .285 + s * .140, //
      .072 - c * .072 - s * .283, 0, 0,
      .213 - c * .213 - s * .787, .715 - c * .715 + s * .715, //
      .072 + c * .928 + s * .072, 0, 0,
      0, 0, 0, 1, 0,
    ];
  }

  // --- Drawing helpers --------------------------------------------------------

  static final _spritePaint = Paint()..filterQuality = FilterQuality.medium;
  static Paint _fill(Color c) => Paint()..color = c;
  static Paint _stroke(Color c, double width) => Paint()
    ..color = c
    ..strokeWidth = width
    ..style = PaintingStyle.stroke;

  /// Draws a sprite centred on [at], [width] units wide.
  void _icon(Canvas c, String name, Offset at, double width) {
    final image = _sprites[name]!.image;
    c.drawImageRect(
      image,
      Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
      Rect.fromCenter(
        center: at,
        width: width,
        height: width * image.height / image.width,
      ),
      _spritePaint,
    );
  }

  void _shadow(Canvas c, String name, Offset at, double width) {
    final s = _sprites[name]!.shadow;
    final w = width * s.ratio;
    c.drawImageRect(
      s.image,
      Offset.zero & Size(s.image.width.toDouble(), s.image.height.toDouble()),
      Rect.fromCenter(
        center: at,
        width: w,
        height: w * s.image.height / s.image.width,
      ),
      _spritePaint,
    );
  }

  void _officer(Canvas c, String pose, double x, double y, double width) {
    final at = Offset(x, y - width * .44);
    _shadow(c, 'gai-$pose', at.translate(0, 3), width);
    _icon(c, 'gai-$pose', at, width);
  }

  static void _line(
    Canvas c,
    Path path,
    Color colour,
    double width, [
    (double, double)? dash,
  ]) => c.drawPath(
    dash == null ? path : dashed(path, dash),
    _stroke(colour, width),
  );

  static Path _segments(List<(double, double, double, double)> lines) {
    final p = Path();
    for (final (x, y, u, v) in lines) {
      p
        ..moveTo(x, y)
        ..lineTo(u, v);
    }
    return p;
  }

  void _tag(Canvas c, String text, Offset at) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: at, width: 64, height: 36),
        const Radius.circular(10),
      ),
      _fill(PgSceneArt.tag),
    );
    final painter = _tags[text] ??= TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w700,
          fontSize: 23,
          height: 1,
          color: PgSceneArt.line,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    painter.paint(c, at - painter.size.center(Offset.zero));
  }

  // --- Everything that never moves --------------------------------------------

  void _paintStatic(Canvas c, int route) {
    if (scene.has(SceneFlag.straightRoad)) {
      for (var y = 0.0; y < kSceneHeight; y += 111) {
        c
          ..save()
          ..clipRect(Rect.fromLTWH(0, y, kSceneWidth, 111))
          ..translate(0, y);
        _paintRoad(c);
        c.restore();
      }
    } else {
      _paintRoad(c);
    }
    switch (scene.kind) {
      case SceneKind.officer:
        _paintOfficerStatic(c);
      case SceneKind.signal:
        _paintSignalStatic(c, route);
    }
  }

  void _paintRoad(Canvas c) {
    c.drawRect(
      const Rect.fromLTWH(0, 0, kSceneWidth, kSceneHeight),
      _fill(PgSceneArt.road),
    );
    for (final x in [0.0, kSceneWidth]) {
      for (final y in [0.0, kSceneHeight]) {
        final sx = x == 0 ? 1.0 : -1.0;
        final sy = y == 0 ? 1.0 : -1.0;
        c
          ..save()
          ..translate(x, y)
          ..scale(sx, sy);
        for (final (d, colour) in const [
          (0.0, PgSceneArt.pavement),
          (5.0, PgSceneArt.kerb),
          (10.0, PgSceneArt.kerbInner),
          (32.0, PgSceneArt.lawnEdge),
          (36.0, PgSceneArt.lawn),
        ]) {
          c.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(-90, -90, 400 - d, 260 - d),
              Radius.circular(math.max(24, 61 - d)),
            ),
            _fill(colour),
          );
        }
        for (final (tx, ty, w) in const [
          (56.0, 47.0, 114.0),
          (147.0, 88.0, 66.0),
          (220.0, 32.0, 90.0),
        ]) {
          // The light comes from above in all four corners.
          _shadow(c, 'tree', Offset(tx, ty + 6 * sy), w);
          _icon(c, 'tree', Offset(tx, ty), w);
        }
        c.restore();
      }
    }
    for (final k in [-4.0, 4.0]) {
      _line(
        c,
        _segments([
          (450 + k, 0, 450 + k, 164),
          (450 + k, 456, 450 + k, 620),
          (0, 310 + k, 304, 310 + k),
          (596, 310 + k, 900, 310 + k),
        ]),
        PgSceneArt.roadLine,
        3,
      );
    }
    for (final k in [-70.0, 70.0]) {
      _line(
        c,
        _segments([
          (450 + k, 0, 450 + k, 157),
          (450 + k, 620, 450 + k, 463),
          (0, 310 + k, 295, 310 + k),
          (900, 310 + k, 605, 310 + k),
        ]),
        PgSceneArt.roadLine,
        3,
        (24, 20),
      );
    }
    _line(
      c,
      _segments(const [
        (310, 157, 444, 157),
        (456, 463, 590, 463),
        (295, 316, 295, 450),
        (605, 170, 605, 304),
      ]),
      PgSceneArt.roadLine,
      6,
    );
  }

  void _paintOfficerStatic(Canvas c) {
    if (scene.has(SceneFlag.approachLanes)) {
      c.drawRect(
        const Rect.fromLTWH(312, 455, 276, 165),
        _fill(PgSceneArt.road),
      );
      _line(
        c,
        _segments([
          for (final x in [380.0, 450.0, 520.0]) (x, 620, x, 465),
        ]),
        PgSceneArt.lineSoft,
        3,
        (24, 20),
      );
      _line(c, _segments(const [(310, 463, 590, 463)]), PgSceneArt.line, 5);
    }
    if (scene.has(SceneFlag.split)) {
      for (final x in [0.0, 450.0]) {
        c
          ..save()
          ..clipRect(Rect.fromLTWH(x, 0, 450, kSceneHeight))
          ..translate(x - 225, 0);
        _paintRoad(c);
        c.restore();
      }
      _line(c, _segments(const [(450, 0, 450, 620)]), PgSceneArt.line, 9);
      _officer(c, 'east-forward', 635, 311, 185);
    }
    if (scene.has(SceneFlag.singleLane)) {
      c.drawRect(
        const Rect.fromLTWH(454, 452, 134, 168),
        _fill(PgSceneArt.road),
      );
    }
    if (scene.has(SceneFlag.divider)) {
      _line(c, _segments(const [(600, 332, 900, 332)]), PgSceneArt.divider, 31);
    }
    if (scene.track case final track?) {
      final p = ScenePath.parse(track).path;
      _line(c, p, PgSceneArt.trackEdge, 60);
      _line(c, p, PgSceneArt.trackRail, 50);
      _line(c, p, PgSceneArt.trackGap, 41);
      _line(c, p, PgSceneArt.trackBed, 34);
      _line(c, p, PgSceneArt.trackSleeper, 36, (3, 15));
    }
    if (scene.has(SceneFlag.zebra)) {
      _line(
        c,
        _segments(const [
          (300, 176, 300, 442),
          (600, 176, 600, 442),
          (310, 162, 590, 162),
          (310, 458, 590, 458),
        ]),
        PgSceneArt.zebra,
        31,
        (11, 9),
      );
    }
    if (scene.has(SceneFlag.zebraPeople)) {
      _icon(c, 'person', const Offset(298, 319), 19);
      _icon(c, 'kid', const Offset(299, 290), 18);
    }
    if (scene.sign case final sign?) {
      _icon(c, sign, const Offset(642, 450), 80);
    }
    if (scene.has(SceneFlag.oneway)) {
      c.drawRect(
        const Rect.fromLTWH(608, 96, 98, 48),
        _fill(PgSceneArt.oneway),
      );
      _Arrow(ScenePath.parse('M561 120H695'), 130).paint(c, PgSceneArt.line);
    }
    if (scene.has(SceneFlag.gear)) {
      _icon(c, 'wand', const Offset(294, 288), 32);
      _icon(c, 'paddle', const Offset(616, 288), 114);
    }
    if (scene.has(SceneFlag.whistle)) {
      _icon(c, 'whistle', const Offset(608, 215), 95);
    }
    if (scene.officer case final o? when o.then == null) {
      _officer(c, o.pose, o.x, o.y, o.width);
    }
  }

  void _paintSignalStatic(Canvas c, int route) {
    if (scene.has(SceneFlag.median)) {
      _line(
        c,
        _segments(const [(595, 310, 910, 310), (0, 310, 305, 310)]),
        PgSceneArt.median,
        34,
      );
    }
    final road = _fill(PgSceneArt.road);
    if (scene.has(SceneFlag.lanes)) {
      c
        ..drawRect(const Rect.fromLTWH(311, 452, 278, 169), road)
        ..drawRect(const Rect.fromLTWH(311, 0, 278, 169), road);
      _line(
        c,
        _segments([
          for (final x in [385.0, 451.0, 520.0]) ...[
            (x, 620, x, 460),
            (x, 0, x, 157),
          ],
        ]),
        PgSceneArt.line,
        2,
        (24, 16),
      );
      _line(c, _segments(const [(310, 463, 590, 463)]), PgSceneArt.line, 5);
    }
    if (scene.has(SceneFlag.singleLane)) {
      c.drawRect(const Rect.fromLTWH(452, 468, 136, 155), road);
    }
    if (scene.has(SceneFlag.stopSign) || scene.has(SceneFlag.noLine)) {
      c.drawRect(const Rect.fromLTWH(455, 456, 136, 11), road);
    }
    if (scene.has(SceneFlag.threeLanes)) {
      c.drawRect(const Rect.fromLTWH(0, 174, 303, 130), road);
      _line(
        c,
        _segments(const [(0, 222, 302, 222), (0, 258, 302, 258)]),
        PgSceneArt.line,
        2,
        (17, 14),
      );
    }
    if (scene.has(SceneFlag.northLanes)) {
      c.drawRect(const Rect.fromLTWH(310, 0, 140, 154), road);
      _line(c, _segments(const [(364, 0, 364, 154)]), PgSceneArt.line, 2, (
        22,
        18,
      ));
    }
    void cross(double x, double y, double u, double v, double width) => _line(
      c,
      _segments([(x, y, u, v)]),
      PgSceneArt.lineSoft,
      width,
      (12, 8),
    );
    if (scene.has(SceneFlag.crossBottom)) cross(317, 420, 584, 420, 42);
    if (scene.has(SceneFlag.crossLeft)) cross(261, 178, 261, 439, 44);
    if (scene.has(SceneFlag.crossRight)) {
      final x = scene.has(SceneFlag.crossFarRight) ? 693.0 : 655.0;
      cross(x, 178, x, 440, 42);
    }
    for (final rail in scene.rails) {
      final p = ScenePath.parse(rail[route < rail.length ? route : 0]).path;
      _line(c, p, PgSceneArt.railBed, 44);
      _line(c, p, PgSceneArt.railSleeper, 44, (4, 14));
      _line(c, p, PgSceneArt.rail, 32);
      _line(c, p, PgSceneArt.railInner, 26);
    }
    if (scene.has(SceneFlag.warning)) {
      _icon(c, 'sign-light', const Offset(750, 531), 77);
    }
    if (scene.has(SceneFlag.sideReverse)) {
      _icon(c, 'reverse-off', const Offset(803, 339), 64);
      _line(
        c,
        _segments(const [
          (602, 312, 900, 312),
          (602, 375, 900, 375),
          (602, 383, 900, 383),
        ]),
        PgSceneArt.line,
        3,
        (15, 9),
      );
    }
    if (scene.has(SceneFlag.inside)) {
      _line(c, _segments(const [(381, 287, 381, 345)]), PgSceneArt.line, 6);
    }
    if (scene.has(SceneFlag.extraRight)) {
      c
        ..drawRect(
          const Rect.fromLTWH(677, 536, 57, 36),
          _fill(PgSceneArt.lampCase),
        )
        ..drawPath(
          Path()
            ..moveTo(686, 562)
            ..relativeLineTo(0, -17)
            ..moveTo(679, 552)
            ..relativeLineTo(7, -7)
            ..relativeLineTo(7, 7)
            ..moveTo(703, 554)
            ..relativeLineTo(23, 0)
            ..moveTo(718, 546)
            ..relativeLineTo(8, 8)
            ..relativeLineTo(-8, 8),
          _stroke(PgSceneArt.lampArrow, 4),
        );
    }
    if (scene.has(SceneFlag.tramSignal)) {
      _icon(c, 'tramlight-1110', const Offset(269, 504), 94);
    }
    for (final (flag, name) in const [
      (SceneFlag.signAhead, 'sign-ahead'),
      (SceneFlag.signYield, 'sign-yield'),
      (SceneFlag.signPriority, 'sign-priority'),
    ]) {
      if (scene.has(flag)) _icon(c, name, const Offset(760, 513), 67);
    }
    if (scene.has(SceneFlag.stopSign)) {
      _tag(c, 'STOP', const Offset(762, 518));
    }
    if (scene.has(SceneFlag.pictureOne)) {
      _tag(c, '1', const Offset(742, 525));
    }
    if (scene.has(SceneFlag.reverse)) {
      _icon(c, 'reverse-off', const Offset(486, 55), 57);
      _line(
        c,
        _segments(const [
          (451, 0, 451, 161),
          (518, 0, 518, 161),
          (526, 0, 526, 161),
        ]),
        PgSceneArt.line,
        3,
        (16, 8),
      );
    }
    if (scene.officer case final o? when o.then == null) {
      _officer(c, o.pose, o.x, o.y, o.width);
    }
  }

  // --- One frame --------------------------------------------------------------

  /// Draws the moment [t] seconds into the scene, filling [size].
  void paint(Canvas c, Size size, {required double t, int route = 0}) {
    final under = _backgrounds[route < _backgrounds.length ? route : 0];
    c.drawImageRect(
      under,
      Offset.zero & Size(under.width.toDouble(), under.height.toDouble()),
      Offset.zero & size,
      _spritePaint,
    );
    c
      ..save()
      ..scale(size.width / kSceneWidth, size.height / kSceneHeight);
    switch (scene.kind) {
      case SceneKind.officer:
        _paintOfficerFrame(c, t, route);
      case SceneKind.signal:
        _paintLights(c, t);
        _paintSignalFrame(c, t, route);
    }
    c.restore();
  }

  void _paintOfficerFrame(Canvas c, double t, int route) {
    if (scene.has(SceneFlag.whistle)) {
      for (var i = 0; i < 3; i++) {
        c.drawArc(
          Rect.fromCircle(
            center: const Offset(650, 210),
            radius: 20 + 18 * i + t * 15 % 20,
          ),
          -.75,
          1.5,
          false,
          _stroke(PgSceneArt.sound, 6),
        );
      }
    }
    if (scene.officer case final o? when o.then != null) {
      _officer(c, t >= 2.4 ? o.then! : o.pose, o.x, o.y, o.width);
    }
    final stopsHere = scene.has(SceneFlag.stopsAtOfficer);
    for (final car in _cars) {
      final p = car.path(route);
      final u = car.info.go
          ? ((t - car.info.delay) / 3.4).clamp(0.0, 1.0)
          : 0.0;
      if (u >= 1 && !stopsHere) continue;
      final s = p.length * (stopsHere ? u * (2 - u) : u * u * (1.8 - .8 * u));
      c.save();
      if (scene.has(SceneFlag.split)) {
        c.clipRect(
          Rect.fromLTWH(
            car.info.actor == SceneActor.sedan ? 0 : 450,
            0,
            450,
            kSceneHeight,
          ),
        );
      }
      _car(
        c,
        car,
        p,
        math.min(p.length - .1, s),
        indicator: u < .6 && (t * 3).floor().isEven,
        brakes: !car.info.go || stopsHere,
      );
      c.restore();
    }
  }

  void _paintSignalFrame(Canvas c, double t, int route) {
    final step = scene.stepAt(t);
    for (final car in _cars) {
      final p = car.path(route);
      final stage = car.info.stage;
      // A short path only brings the vehicle up to where it must stop.
      final ends = stage == 0 || p.length < 170;
      final u = stage == 0
          ? 0.0
          : ((t - (stage - 1) * Scene.stepSeconds - .18) / 2.8).clamp(0.0, 1.0);
      if (u >= 1 && !ends) continue;
      final s = p.length * (ends ? u * (2 - u) : u * u * (2 - u));
      final walks =
          car.info.actor == SceneActor.person ||
          car.info.actor == SceneActor.cycle;
      if (u == 0 && stage == step && !ends && !walks) {
        car.arrow(route).paint(c, PgSceneArt.route);
      }
      _car(
        c,
        car,
        p,
        math.min(p.length - .35, s),
        indicator:
            stage > 0 &&
            u < .7 &&
            (t * 3).floor().isEven &&
            car.info.actor != SceneActor.tram,
        brakes: !walks && (stage == 0 || stage > step || ends && u > .9),
        siren: (t * 6).floor().isOdd,
      );
      if (car.info.tag case final tag? when u < .85) _tag(c, tag, p.at(s));
    }
  }

  void _car(
    Canvas c,
    _Car car,
    ScenePath p,
    double s, {
    required bool indicator,
    required bool brakes,
    bool siren = false,
  }) {
    final w = car.info.width;
    final sprite = _key(car.info);
    final moto = car.info.actor == SceneActor.moto;
    // People stay upright; vehicles point where they go.
    final angle = car.info.actor == SceneActor.person ? 0.0 : p.angleAt(s);
    final at = p.at(s);
    c
      ..save()
      ..translate(at.dx, at.dy + 3)
      ..rotate(angle);
    _shadow(c, sprite, Offset.zero, w);
    c
      ..restore()
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(angle);
    _icon(c, sprite, Offset.zero, w);
    if (scene.has(SceneFlag.yellowTruck) &&
        car.info.actor == SceneActor.truck) {
      c.drawRect(
        const Rect.fromLTWH(-60, -19, 88, 38),
        _fill(PgSceneArt.truckBox),
      );
    }
    if (car.info.actor == SceneActor.ambulance) {
      c.drawRect(
        const Rect.fromLTWH(5, -16, 12, 32),
        _fill(siren ? PgSceneArt.siren : PgSceneArt.line),
      );
    }
    final side = car.turnSide(p);
    if (indicator && side != 0) {
      for (final end in [-1, 1]) {
        final lamp = Offset(end * w * .43, side * (moto ? 8 : 15));
        c
          ..drawCircle(lamp, 9, _fill(PgSceneArt.indicatorGlow))
          ..drawCircle(lamp, 4.4, _fill(PgSceneArt.indicator));
      }
    }
    if (brakes) {
      for (final z in [-1, 1]) {
        c.drawRect(
          Rect.fromLTWH(-w / 2, z * (moto ? 7 : 12) - 4, 5, 9),
          _fill(PgSceneArt.brake),
        );
      }
    }
    c.restore();
  }

  // --- Traffic lights ---------------------------------------------------------

  void _paintLights(Canvas c, double t) {
    if (scene.has(SceneFlag.inside)) {
      _lamp(c, SceneLight.green, const Offset(650, 505));
      _lamp(
        c,
        t < 2.1
            ? SceneLight.red
            : t < 3
            ? SceneLight.redAmber
            : SceneLight.green,
        const Offset(263, 387),
      );
      return;
    }
    SceneLight? at(int i) => i < scene.lights.length ? scene.lights[i] : null;
    var south = at(0);
    var east = at(1);
    if (scene.has(SceneFlag.redAmberStart) && t >= 3) south = SceneLight.green;
    if (scene.has(SceneFlag.exitOnRed) && t >= .9) south = SceneLight.red;
    final lit = t % 1 < .56;
    if (south == SceneLight.blinkingGreen) {
      south = lit ? SceneLight.green : SceneLight.off;
    } else if (south == SceneLight.blinkingAmber) {
      south = east = lit ? SceneLight.amber : SceneLight.off;
    }
    if (south == SceneLight.perLane) {
      for (final (i, l) in const [
        SceneLight.leftArrow,
        SceneLight.aheadArrow,
        SceneLight.redRightArrow,
      ].indexed) {
        _lamp(c, l, Offset(420 + 68.0 * i, 375), .85);
      }
    } else {
      _lamp(c, south, const Offset(658, 518));
    }
    _lamp(c, east, const Offset(669, 99));
    _lamp(c, at(2), const Offset(247, 90));
    _lamp(c, at(3), const Offset(229, 519));
  }

  void _lamp(Canvas c, SceneLight? light, Offset at, [double scale = 1]) {
    if (light == null) return;
    if (light == SceneLight.tramAheadRight || light == SceneLight.tramAhead) {
      final name = light == SceneLight.tramAhead ? '0101' : '0111';
      return _icon(c, 'tramlight-$name', at, 123);
    }
    c
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(scale);
    void box(double x, double y, double w, double h) => c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, w, h),
        const Radius.circular(11),
      ),
      _fill(PgSceneArt.lampCase),
    );
    void bulb(
      Offset o, {
      required bool on,
      required Color colour,
      double? arrow,
    }) {
      c.drawCircle(
        o,
        14,
        _fill(on && arrow == null ? colour : PgSceneArt.lampOff),
      );
      if (!on || arrow == null) return;
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(arrow)
        ..drawPath(
          _arrowGlyph,
          _stroke(colour, 4)
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        )
        ..restore();
    }

    const left = math.pi;
    const right = 0.0;
    const ahead = -math.pi / 2;
    box(-20, -56, 40, 112);
    bulb(
      const Offset(0, -36),
      on: _redLit.contains(light),
      colour: PgSceneArt.lampRed,
      arrow: light == SceneLight.redRightArrow ? right : null,
    );
    bulb(
      Offset.zero,
      on: light == SceneLight.redAmber || light == SceneLight.amber,
      colour: PgSceneArt.lampAmber,
    );
    bulb(
      const Offset(0, 36),
      on: _greenLit.contains(light),
      colour: PgSceneArt.lampGreen,
      arrow: switch (light) {
        SceneLight.aheadArrow => ahead,
        SceneLight.leftArrow => left,
        _ => null,
      },
    );
    void section(double x, double arrow, {bool on = true}) {
      box(x - 19, 17, 38, 38);
      bulb(Offset(x, 36), on: on, colour: PgSceneArt.lampArrow, arrow: arrow);
    }

    if (_leftSection.contains(light)) {
      // Fitted but dark when only the main green is on.
      section(
        -37,
        left,
        on:
            light == SceneLight.redArrowLeft ||
            light == SceneLight.redArrowsLeftRight,
      );
    }
    if (_rightSection.contains(light)) {
      section(37, light == SceneLight.redArrowAhead ? ahead : right);
    }
    c.restore();
  }

  static final _arrowGlyph = Path()
    ..moveTo(-10, 0)
    ..lineTo(9, 0)
    ..moveTo(2, -7)
    ..lineTo(9, 0)
    ..lineTo(2, 7);

  static const _redLit = {
    SceneLight.red,
    SceneLight.redArrowRight,
    SceneLight.redArrowLeft,
    SceneLight.redArrowAhead,
    SceneLight.redArrowsAheadRight,
    SceneLight.redArrowsLeftRight,
    SceneLight.redAmber,
    SceneLight.redRightArrow,
  };
  static const _greenLit = {
    SceneLight.green,
    SceneLight.greenArrowRight,
    SceneLight.greenArrowLeft,
    SceneLight.greenArrowsBoth,
    SceneLight.aheadArrow,
    SceneLight.leftArrow,
  };
  static const _leftSection = {
    SceneLight.redArrowLeft,
    SceneLight.redArrowsLeftRight,
    SceneLight.greenArrowLeft,
    SceneLight.greenArrowsBoth,
  };
  static const _rightSection = {
    SceneLight.redArrowRight,
    SceneLight.greenArrowRight,
    SceneLight.greenArrowsBoth,
    SceneLight.redArrowsLeftRight,
    SceneLight.redArrowAhead,
    SceneLight.redArrowsAheadRight,
  };
}

class _Sprite {
  _Sprite(this.image, this.shadow);

  final ui.Image image;
  final _Shadow shadow;

  void dispose() {
    image.dispose();
    shadow.image.dispose();
  }
}

class _Shadow {
  _Shadow(this.image, this.ratio);

  final ui.Image image;

  /// Width of the shadow picture relative to its sprite.
  final double ratio;
}

/// A vehicle with its measured paths.
class _Car {
  _Car(this.info) : _paths = [for (final p in info.paths) ScenePath.parse(p)];

  final SceneCar info;
  final List<ScenePath> _paths;
  final Map<ScenePath, int> _sides = {};
  final Map<ScenePath, _Arrow> _arrows = {};

  ScenePath path(int route) =>
      route > 0 && route < _paths.length ? _paths[route] : _paths.first;

  /// The planned way, dotted, before the vehicle starts.
  _Arrow arrow(int route) {
    final p = path(route);
    final tip = info.path(route).contains('Q') ? 260.0 : 160.0;
    return _arrows[p] ??= _Arrow(p, math.min(p.length - 10, tip));
  }

  /// 1 = turns right, -1 = left, 0 = goes straight.
  int turnSide(ScenePath p) => _sides[p] ??= () {
    final a = p.at(0);
    final b = p.at(4) - a;
    final z = p.at(p.length) - a;
    final cross = b.dx * z.dy - b.dy * z.dx;
    return cross.abs() < 1 ? 0 : cross.sign.toInt();
  }();
}

class _Arrow {
  _Arrow(ScenePath path, double tip)
    : _dashes = dashed(path.between(52, math.min(tip, path.length - 3) - 7), (
        12,
        8,
      )),
      _tip = path.at(math.min(tip, path.length - 3)),
      _angle = path.angleAt(math.min(tip, path.length - 3));

  final Path _dashes;
  final Offset _tip;
  final double _angle;

  static final _head = Path()
    ..moveTo(7, 0)
    ..lineTo(-15, -11)
    ..lineTo(-15, 11)
    ..close();

  void paint(Canvas c, Color colour) {
    c
      ..drawPath(_dashes, PreparedScene._stroke(colour, 5))
      ..save()
      ..translate(_tip.dx, _tip.dy)
      ..rotate(_angle)
      ..drawPath(_head, PreparedScene._fill(colour))
      ..restore();
  }
}
