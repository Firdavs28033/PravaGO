import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';

/// Carries the "reduce motion" decision down the tree. True when the user
/// enabled it in settings or the OS asks to disable animations.
class PgMotionScope extends InheritedWidget {
  const PgMotionScope({super.key, required this.reduced, required super.child});

  final bool reduced;

  static bool reducedOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<PgMotionScope>();
    final os = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return os || (scope?.reduced ?? false);
  }

  /// [d], or zero when motion is reduced.
  static Duration duration(BuildContext context, Duration d) =>
      reducedOf(context) ? Duration.zero : d;

  @override
  bool updateShouldNotify(PgMotionScope oldWidget) =>
      oldWidget.reduced != reduced;
}

/// Shakes [child] sideways once when [active] turns true (a wrong answer).
/// Does nothing when motion is reduced.
class PgShake extends StatelessWidget {
  const PgShake({super.key, required this.active, required this.child});

  final bool active;
  final Widget child;

  static const _swings = 3;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    // No begin: a child that is already active when built stays still.
    tween: Tween(end: active ? 1 : 0),
    duration: PgMotionScope.duration(context, PgMotion.screen),
    builder: (context, t, child) => Transform.translate(
      offset: Offset(
        math.sin(t * _swings * 2 * math.pi) * (1 - t) * PgSpace.sm,
        0,
      ),
      child: child,
    ),
    child: child,
  );
}
