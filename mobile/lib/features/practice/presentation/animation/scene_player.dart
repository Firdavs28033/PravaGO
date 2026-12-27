import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../app/theme/tokens.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/scene.dart';
import 'prepared_scene.dart';

/// Plays a prepared scene once on its own, with pause, seek, replay, a choice
/// of route, and a way back to the [original] picture. With reduced motion it
/// waits for the learner to press play.
class ScenePlayer extends StatefulWidget {
  const ScenePlayer({
    super.key,
    required this.scene,
    required this.note,
    this.original,
  });

  /// Owned (and disposed) by the caller.
  final PreparedScene scene;
  final String note;
  final Widget? original;

  @override
  State<ScenePlayer> createState() => _ScenePlayerState();
}

class _ScenePlayerState extends State<ScenePlayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _time;
  late final AppLifecycleListener _lifecycle;
  bool _started = false;
  bool _showOriginal = false;
  int _route = 0;

  Scene get _scene => widget.scene.scene;

  @override
  void initState() {
    super.initState();
    final seconds = _scene.seconds;
    _time = AnimationController(
      vsync: this,
      upperBound: seconds,
      duration: Duration(milliseconds: (seconds * 1000).round()),
      // The scene runs in full when the learner presses play, also with
      // reduced motion; it just does not start by itself then.
      animationBehavior: AnimationBehavior.preserve,
    )..addStatusListener((_) => setState(() {}));
    _lifecycle = AppLifecycleListener(onHide: _pause);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!PgMotionScope.reducedOf(context)) _time.forward();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _time.dispose();
    super.dispose();
  }

  void _pause() {
    if (!_time.isAnimating) return;
    _time.stop();
    setState(() {});
  }

  void _toggle() {
    if (_time.isAnimating) return _pause();
    _time.forward(from: _time.isCompleted ? 0 : null);
  }

  void _replay() => _time.forward(from: 0);

  void _seek(double t) {
    _pause();
    _time.value = t;
  }

  void _choose(int route) {
    setState(() => _route = route);
    _replay();
  }

  void _toggleOriginal() {
    _pause();
    setState(() => _showOriginal = !_showOriginal);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_showOriginal)
          widget.original!
        else ...[
          Semantics(
            image: true,
            label: l.animationLabel,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(PgRadius.md),
              child: AspectRatio(
                aspectRatio: kSceneWidth / kSceneHeight,
                child: RepaintBoundary(
                  child: CustomPaint(
                    key: const ValueKey('scene-canvas'),
                    painter: _ScenePainter(widget.scene, _time, _route),
                  ),
                ),
              ),
            ),
          ),
          _controls(l),
          if (_scene.kind == SceneKind.signal)
            AnimatedBuilder(
              animation: _time,
              builder: (context, _) => Text(
                scenePhaseText(l, _scene, _time.value),
                style: context.text.labelLarge,
              ),
            ),
          if (_scene.routes.isNotEmpty) ...[
            const SizedBox(height: PgSpace.xs),
            Wrap(
              spacing: PgSpace.sm,
              children: [
                for (final (i, r) in _scene.routes.indexed)
                  ChoiceChip(
                    label: Text(sceneRouteText(l, r)),
                    selected: i == _route,
                    onSelected: (_) => _choose(i),
                  ),
              ],
            ),
          ],
          if (widget.note.isNotEmpty) ...[
            const SizedBox(height: PgSpace.xs),
            Text(widget.note, style: context.text.bodyMedium),
          ],
        ],
        if (widget.original != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const ValueKey('scene-original'),
              onPressed: _toggleOriginal,
              icon: Icon(
                _showOriginal
                    ? Icons.play_circle_outline_rounded
                    : Icons.image_outlined,
              ),
              label: Text(
                _showOriginal ? l.animationShow : l.animationShowOriginal,
              ),
            ),
          ),
      ],
    );
  }

  Widget _controls(AppLocalizations l) {
    final playing = _time.isAnimating;
    return Row(
      children: [
        IconButton(
          key: const ValueKey('scene-toggle'),
          onPressed: _toggle,
          tooltip: playing ? l.animationPause : l.animationPlay,
          icon: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
        ),
        Expanded(
          child: Semantics(
            label: l.animationTimeline,
            child: AnimatedBuilder(
              animation: _time,
              builder: (context, _) => Slider(
                max: _time.upperBound,
                value: _time.value,
                onChanged: _seek,
              ),
            ),
          ),
        ),
        IconButton(
          key: const ValueKey('scene-replay'),
          onPressed: _replay,
          tooltip: l.animationReplay,
          icon: const Icon(Icons.replay_rounded),
        ),
      ],
    );
  }
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.scene, this.time, this.route) : super(repaint: time);

  final PreparedScene scene;
  final Animation<double> time;
  final int route;

  @override
  void paint(Canvas canvas, Size size) =>
      scene.paint(canvas, size, t: time.value, route: route);

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.scene != scene || old.route != route;
}

/// What happens at [t]: "1 / 2 · Tram + Blue car", or why everyone waits.
String scenePhaseText(AppLocalizations l, Scene scene, double t) {
  final step = scene.stepAt(t);
  final special = switch (scene.phase) {
    ScenePhase.whiteApproaches when step == 2 => l.scenePhaseWhiteApproaches,
    ScenePhase.waitRedAmber when t < 3 => l.scenePhaseWaitRedAmber,
    ScenePhase.waitRed when t < 3 => l.scenePhaseWaitRed,
    ScenePhase.checkBothSignals => l.scenePhaseCheckBothSignals,
    ScenePhase.pedestrianWaits => l.scenePhasePedestrianWaits,
    ScenePhase.exitBlocked => l.scenePhaseExitBlocked,
    _ => null,
  };
  if (special != null) return special;
  final who = {
    for (final c in scene.cars)
      if (c.stage == step) _actor(l, c.actor),
  };
  return l.animationStep(step, scene.steps, who.join(' + '));
}

String _actor(AppLocalizations l, SceneActor a) => switch (a) {
  SceneActor.sedan => l.sceneActorSedan,
  SceneActor.blue => l.sceneActorBlue,
  SceneActor.white => l.sceneActorWhite,
  SceneActor.black => l.sceneActorBlack,
  SceneActor.green => l.sceneActorGreen,
  SceneActor.yellow => l.sceneActorYellow,
  SceneActor.violet => l.sceneActorViolet,
  SceneActor.moto => l.sceneActorMoto,
  SceneActor.truck => l.sceneActorTruck,
  SceneActor.bus => l.sceneActorBus,
  SceneActor.tram => l.sceneActorTram,
  SceneActor.ambulance => l.sceneActorAmbulance,
  SceneActor.person => l.sceneActorPerson,
  SceneActor.cycle => l.sceneActorCycle,
};

String sceneRouteText(AppLocalizations l, SceneRoute r) => switch (r) {
  SceneRoute.straight => l.sceneRouteStraight,
  SceneRoute.left => l.sceneRouteLeft,
  SceneRoute.right => l.sceneRouteRight,
  SceneRoute.uturn => l.sceneRouteUturn,
  SceneRoute.road1 => l.sceneRouteRoad1,
  SceneRoute.road2 => l.sceneRouteRoad2,
  SceneRoute.laneRight => l.sceneRouteLaneRight,
  SceneRoute.laneMiddle => l.sceneRouteLaneMiddle,
  SceneRoute.laneLeft => l.sceneRouteLaneLeft,
};
