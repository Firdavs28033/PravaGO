import 'package:material_ui/material_ui.dart';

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
