import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Animated explanation of a question: a drawn junction with vehicles moving
/// in the order the traffic rules require (docs/QUESTION_ANIMATIONS.md).
///
/// Pure data from the content pack. Anything this app version does not know
/// throws a [FormatException], and the question then simply keeps its picture.

/// Size of the drawing surface; every coordinate of a scene is in these units.
const kSceneWidth = 900.0;
const kSceneHeight = 620.0;

/// Optional parts of the drawing.
enum SceneFlag {
  approachLanes,
  crossBottom,
  crossFarRight,
  crossLeft,
  crossRight,
  divider,
  exitOnRed,
  extraRight,
  gear,
  inside,
  jam,
  lanes,
  median,
  noLine,
  northLanes,
  oneway,
  pictureOne,
  redAmberStart,
  reverse,
  sideReverse,
  signAhead,
  signPriority,
  signYield,
  singleLane,
  split,
  stopSign,
  stopsAtOfficer,
  straightRoad,
  threeLanes,
  tramSignal,
  warning,
  whistle,
  yellowTruck,
  zebra,
  zebraPeople,
}

enum SceneKind { officer, signal }

/// Who moves; also the name of the picture in the pack.
enum SceneActor {
  sedan,
  blue,
  white,
  black,
  green,
  yellow,
  violet,
  moto,
  truck,
  bus,
  tram,
  ambulance,
  person,
  cycle,
}

/// Captions that replace "step n of m" where waiting is the point.
enum ScenePhase {
  whiteApproaches,
  waitRedAmber,
  waitRed,
  checkBothSignals,
  pedestrianWaits,
  exitBlocked,
}

/// Alternative ways the same vehicle may go.
enum SceneRoute {
  straight,
  left,
  right,
  uturn,
  road1,
  road2,
  laneRight,
  laneMiddle,
  laneLeft,
}

/// State of a traffic light. Codes are the ones used in the pack.
enum SceneLight {
  off('off'),
  green('G'),
  red('R'),
  amber('amber'),
  redAmber('ready'),
  redArrowRight('Rr'),
  redArrowLeft('Rl'),
  redArrowAhead('Rf'),
  redArrowsAheadRight('RfR'),
  redArrowsLeftRight('LR'),
  greenArrowRight('Gr'),
  greenArrowLeft('Gl'),
  greenArrowsBoth('FR'),
  aheadArrow('gf'),
  leftArrow('gl'),
  redRightArrow('stopRight'),
  tramAheadRight('T'),
  tramAhead('Tf'),
  perLane('lane'),
  blinkingGreen('blinkG'),
  blinkingAmber('blinkY');

  const SceneLight(this.code);
  final String code;

  static SceneLight parse(String code) => values.firstWhere(
    (v) => v.code == code,
    orElse: () => throw FormatException('Unknown light', code),
  );
}

@immutable
class SceneOfficer {
  const SceneOfficer({
    required this.pose,
    required this.x,
    required this.y,
    required this.width,
    this.then,
  });

  final String pose;
  final double x;
  final double y;
  final double width;

  /// Pose after the officer changes the signal, if they do.
  final String? then;
}

@immutable
class SceneCar {
  const SceneCar({
    required this.actor,
    required this.sprite,
    required this.paths,
    required this.width,
    this.go = false,
    this.delay = 0,
    this.stage = 0,
    this.hue = 0,
    this.tag,
  });

  final SceneActor actor;
  final String sprite;

  /// SVG path data; more than one when the vehicle has a choice.
  final List<String> paths;
  final double width;

  /// Officer scenes: whether it may move, and when it starts (seconds).
  final bool go;
  final double delay;

  /// Signal scenes: the step it moves in; 0 = it waits all the time.
  final int stage;

  /// Rotation of the colour wheel in degrees, to recolour a picture.
  final double hue;
  final String? tag;

  String path(int route) =>
      route > 0 && route < paths.length ? paths[route] : paths.first;
}

@immutable
class Scene {
  const Scene({
    required this.kind,
    required this.cars,
    this.flags = const {},
    this.lights = const [],
    this.routes = const [],
    this.rails = const [],
    this.track,
    this.officer,
    this.sign,
    this.phase,
  });

  final SceneKind kind;
  final List<SceneCar> cars;
  final Set<SceneFlag> flags;

  /// South, east, north, west approach; null = no light there.
  final List<SceneLight?> lights;

  /// Empty, or one entry per alternative path.
  final List<SceneRoute> routes;

  /// Rails of each tram, one entry per alternative path of that tram.
  final List<List<String>> rails;

  /// A single track with sleepers, as drawn in officer scenes.
  final String? track;
  final SceneOfficer? officer;
  final String? sign;
  final ScenePhase? phase;

  bool has(SceneFlag f) => flags.contains(f);

  /// Whether the drawing under the vehicles depends on the chosen route.
  bool get railsFollowRoute => rails.any((r) => r.length > 1);

  /// Seconds one step of a signal scene lasts.
  static const stepSeconds = 3.0;

  int get steps => kind == SceneKind.officer
      ? 1
      : cars.fold(1, (m, c) => c.stage > m ? c.stage : m);

  double get seconds => kind == SceneKind.officer
      ? cars.fold(3, (m, c) => c.delay + 3.55 > m ? c.delay + 3.55 : m)
      : steps * stepSeconds;

  int stepAt(double t) {
    final step = 1 + t ~/ stepSeconds;
    return step > steps ? steps : step;
  }

  /// Every picture the scene draws, with the widest size it is drawn at.
  Map<String, double> get sprites {
    final out = <String, double>{};
    void add(String name, double width) =>
        out[name] = (out[name] ?? 0) > width ? out[name]! : width;
    add('tree', 114);
    for (final c in cars) {
      add(c.sprite, c.width);
    }
    if (officer case final o?) {
      add('gai-${o.pose}', o.width);
      if (o.then case final then?) add('gai-$then', o.width);
    }
    if (sign case final s?) add(s, 80);
    if (has(SceneFlag.split)) add('gai-east-forward', 185);
    if (has(SceneFlag.zebraPeople)) {
      add('person', 19);
      add('kid', 18);
    }
    if (has(SceneFlag.gear)) {
      add('wand', 32);
      add('paddle', 114);
    }
    if (has(SceneFlag.whistle)) add('whistle', 95);
    if (has(SceneFlag.warning)) add('sign-light', 77);
    if (has(SceneFlag.sideReverse)) add('reverse-off', 64);
    if (has(SceneFlag.reverse)) add('reverse-off', 57);
    if (has(SceneFlag.signAhead)) add('sign-ahead', 67);
    if (has(SceneFlag.signYield)) add('sign-yield', 67);
    if (has(SceneFlag.signPriority)) add('sign-priority', 67);
    if (has(SceneFlag.tramSignal)) add('tramlight-1110', 94);
    if (lights.contains(SceneLight.tramAheadRight)) add('tramlight-0111', 123);
    if (lights.contains(SceneLight.tramAhead)) add('tramlight-0101', 123);
    return out;
  }

  static Scene parse(String source) {
    try {
      return _parse(jsonDecode(source) as Map<String, Object?>);
    } on FormatException {
      rethrow;
    } on Object catch (e) {
      throw FormatException('Bad scene: $e');
    }
  }

  static T _named<T extends Enum>(List<T> values, Object? name) =>
      values.firstWhere(
        (v) => v.name == name,
        orElse: () => throw FormatException('Unknown $T', name),
      );

  static double _num(Object? v) => (v! as num).toDouble();

  static List<String> _strings(Object? v) =>
      List.unmodifiable((v as List? ?? const []).cast<String>());

  static Scene _parse(Map<String, Object?> j) {
    final officer = j['officer'] as Map<String, Object?>?;
    final scene = Scene(
      kind: _named(SceneKind.values, j['kind']),
      flags: {
        for (final f in _strings(j['flags'])) _named(SceneFlag.values, f),
      },
      lights: [
        for (final l in j['lights'] as List? ?? const [])
          l == null ? null : SceneLight.parse(l as String),
      ],
      routes: [
        for (final r in _strings(j['routes'])) _named(SceneRoute.values, r),
      ],
      rails: [for (final r in j['rails'] as List? ?? const []) _strings(r)],
      track: j['track'] as String?,
      sign: j['sign'] as String?,
      phase: j['phase'] == null ? null : _named(ScenePhase.values, j['phase']),
      officer: officer == null
          ? null
          : SceneOfficer(
              pose: officer['pose']! as String,
              then: officer['then'] as String?,
              x: _num(officer['x']),
              y: _num(officer['y']),
              width: _num(officer['w']),
            ),
      cars: [
        for (final c in (j['cars']! as List).cast<Map<String, Object?>>())
          SceneCar(
            actor: _named(SceneActor.values, c['name'] ?? c['id']),
            sprite: c['id']! as String,
            paths: _strings(c['paths']),
            width: _num(c['w']),
            go: c['go'] as bool? ?? false,
            delay: _num(c['delay'] ?? 0),
            stage: c['stage'] as int? ?? 0,
            hue: _num(c['hue'] ?? 0),
            tag: c['tag'] as String?,
          ),
      ],
    );
    if (scene.cars.any((c) => c.paths.isEmpty) ||
        scene.rails.any((r) => r.isEmpty)) {
      throw const FormatException('A vehicle without a path');
    }
    if (scene.kind == SceneKind.officer && scene.officer == null) {
      throw const FormatException('An officer scene without an officer');
    }
    return scene;
  }
}

/// Animation of one question, in the display language.
@immutable
class QuestionAnimation {
  const QuestionAnimation({required this.scene, required this.note});

  final Scene scene;

  /// One or two sentences under the animation; may be empty.
  final String note;
}
