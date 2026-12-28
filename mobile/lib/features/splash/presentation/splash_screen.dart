import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/motion.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../settings/presentation/settings_controller.dart';

/// Brand splash. Settings are already loaded in bootstrap, so this only
/// holds the brand for a moment and routes to onboarding or home.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({
    super.key,
    this.hold = const Duration(milliseconds: 900),
  });

  final Duration hold;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer ??= Timer(PgMotionScope.duration(context, widget.hold), _go);
  }

  void _go() {
    if (!mounted) return;
    final done = ref.read(settingsControllerProvider).onboardingDone;
    context.go(done ? Routes.home : Routes.language);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: PgGradients.hero),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(PgSpace.xxl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(PgRadius.xl),
                    child: Image.asset(
                      'assets/brand/pravago_mark.png',
                      width: 112,
                      height: 112,
                      semanticLabel: l.appName,
                    ),
                  ),
                  const SizedBox(height: PgSpace.xl),
                  _Wordmark(style: context.text.headlineMedium),
                  const SizedBox(height: PgSpace.sm),
                  Text(
                    l.appTagline,
                    textAlign: TextAlign.center,
                    style: context.text.bodyLarge?.copyWith(
                      color: PgArt.marking.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Prava" in white + "GO" in brand green, as in the reference wordmark.
class _Wordmark extends StatelessWidget {
  const _Wordmark({this.style});

  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = (style ?? const TextStyle()).copyWith(
      fontSize: 40,
      fontWeight: FontWeight.w700,
      color: PgArt.marking,
    );
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: 'Prava', style: base),
          TextSpan(
            text: 'GO',
            style: base.copyWith(color: PgColors.successOnDark),
          ),
        ],
      ),
    );
  }
}
