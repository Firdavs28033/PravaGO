import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/illustrations/intersection_painter.dart';
import '../../../core/illustrations/journey_painter.dart';
import '../../../core/illustrations/road_scene.dart';
import '../../../core/widgets/badges.dart';
import '../../../core/widgets/motion.dart';
import '../../../core/widgets/responsive.dart';
import '../../../l10n/gen/app_localizations.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;
  static const _count = 3;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page == _count - 1) {
      context.go(Routes.category);
      return;
    }
    final d = PgMotionScope.duration(context, PgMotion.screen);
    if (d == Duration.zero) {
      _controller.jumpToPage(_page + 1);
    } else {
      _controller.nextPage(duration: d, curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pages = [
      _Slide(
        art: const RoadScene(),
        title: l.onboardingTitle1,
        body: l.onboardingBody1,
      ),
      _Slide(
        art: const _ArtFrame(child: IntersectionArt()),
        title: l.onboardingTitle2,
        body: l.onboardingBody2,
        soonNote: l.onboardingSoonNote,
      ),
      _Slide(
        art: _ArtFrame(
          child: CustomPaint(
            painter: JourneyPainter(
              stops: const [
                JourneyStop.done,
                JourneyStop.current,
                JourneyStop.locked,
                JourneyStop.locked,
              ],
              track: context.pg.track,
              lockedColor: PgColors.slate400,
            ),
          ),
        ),
        title: l.onboardingTitle3,
        body: l.onboardingBody3,
        soonNote: l.onboardingSoonNote,
      ),
    ];
    final last = _page == _count - 1;
    return Scaffold(
      body: SafeArea(
        child: MaxWidth(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  PgSpace.screen,
                  PgSpace.sm,
                  PgSpace.sm,
                  0,
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(PgRadius.sm),
                      child: Image.asset(
                        'assets/brand/pravago_mark.png',
                        width: 32,
                        height: 32,
                        excludeFromSemantics: true,
                      ),
                    ),
                    const SizedBox(width: PgSpace.sm),
                    Expanded(
                      child: Text.rich(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Prava',
                              style: TextStyle(color: context.colors.primary),
                            ),
                            TextSpan(
                              text: 'GO',
                              style: TextStyle(color: context.pg.success),
                            ),
                          ],
                        ),
                        style: context.text.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (!last)
                      Flexible(
                        child: TextButton(
                          key: const ValueKey('onboarding-skip'),
                          onPressed: () => context.go(Routes.category),
                          child: Text(
                            l.skipAction,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: pages,
                ),
              ),
              Semantics(
                label: l.onboardingPageSemantics(_page + 1, _count),
                child: ExcludeSemantics(
                  child: _Dots(index: _page, count: _count),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(PgSpace.screen),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const ValueKey('onboarding-next'),
                    onPressed: _next,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            last ? l.startAction : l.nextAction,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: PgSpace.sm),
                        const Icon(Icons.arrow_forward_rounded, size: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({
    required this.art,
    required this.title,
    required this.body,
    this.soonNote,
  });

  final Widget art;
  final String title;
  final String body;
  final String? soonNote;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: PgSpace.screen,
        vertical: PgSpace.lg,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: c.maxHeight - PgSpace.lg * 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: (c.maxHeight * 0.5).clamp(150, 340), child: art),
            const SizedBox(height: PgSpace.xxl),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: context.text.headlineMedium,
              ),
            ),
            const SizedBox(height: PgSpace.md),
            Text(
              body,
              textAlign: TextAlign.center,
              style: context.text.bodyLarge?.copyWith(
                color: context.pg.mutedText,
              ),
            ),
            if (soonNote != null) ...[
              const SizedBox(height: PgSpace.lg),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: PgSpace.sm,
                runSpacing: PgSpace.xs,
                children: [
                  const SoonBadge(),
                  Text(
                    soonNote!,
                    textAlign: TextAlign.center,
                    style: context.text.bodySmall?.copyWith(
                      color: context.pg.mutedText,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _ArtFrame extends StatelessWidget {
  const _ArtFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(PgRadius.xl),
        child: child,
      ),
    ),
  );
}

class _Dots extends StatelessWidget {
  const _Dots({required this.index, required this.count});

  final int index;
  final int count;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var i = 0; i < count; i++)
        AnimatedContainer(
          duration: PgMotionScope.duration(context, PgMotion.component),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: i == index ? 22 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: i == index ? context.colors.primary : context.pg.track,
            borderRadius: BorderRadius.circular(PgRadius.full),
          ),
        ),
    ],
  );
}
