import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/illustrations/car_painter.dart';
import '../../../core/widgets/feature_tile.dart';
import '../../../core/widgets/gradient_header.dart';
import '../../../core/widgets/icon_chip.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/widgets/responsive.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../learning/domain/learning_snapshot.dart';
import '../../learning/presentation/learning_providers.dart';
import '../../learning/presentation/plan_screen.dart';
import '../../learning/presentation/plan_texts.dart';
import '../../settings/presentation/settings_controller.dart';
import '../../stats/presentation/stats_providers.dart';

/// Home dashboard. Readiness is the learning estimate from
/// [learningStatsProvider] (always labelled as such, D-DS-3); features that
/// do not exist yet are marked "Tez kunda".
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final category = ref.watch(
      settingsControllerProvider.select((s) => s.category),
    );
    final onHero = context.text.bodyMedium?.copyWith(color: PgArt.marking);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: GradientHeader(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                l.homeGreeting,
                                style: context.text.headlineMedium?.copyWith(
                                  color: PgArt.marking,
                                ),
                              ),
                            ),
                            const SizedBox(height: PgSpace.xs),
                            Text(
                              category == null
                                  ? l.homeNoCategory
                                  : l.homeCategoryLine(category.code),
                              style: onHero,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: PgSpace.md),
                      const ExcludeSemantics(
                        child: SizedBox(
                          width: 92,
                          height: 64,
                          child: CustomPaint(painter: CarPainter()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: PgSpace.xl),
                  MaxWidth(
                    child: _ReadinessCard(
                      l: l,
                      readiness: ref
                          .watch(learningStatsProvider)
                          .value
                          ?.readiness,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: MaxWidth(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  PgSpace.screen,
                  PgSpace.lg,
                  PgSpace.screen,
                  PgSpace.xxl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _FeatureGrid(l: l),
                    SectionHeader(l.dailyTaskTitle),
                    _DailyTaskCard(
                      snapshot: ref.watch(learningSnapshotProvider).value,
                    ),
                    const SizedBox(height: PgSpace.lg),
                    PgCard(
                      color: context.colors.primary.withValues(alpha: 0.08),
                      borderColor: context.colors.primary.withValues(
                        alpha: 0.25,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.construction_rounded,
                            color: context.colors.primary,
                          ),
                          const SizedBox(width: PgSpace.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.foundationNoticeTitle,
                                  style: context.text.titleSmall,
                                ),
                                const SizedBox(height: PgSpace.xs),
                                Text(
                                  l.foundationNoticeBody,
                                  style: context.text.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadinessCard extends StatelessWidget {
  const _ReadinessCard({required this.l, required this.readiness});

  final AppLocalizations l;

  /// Learning estimate (0..1) or null while not enough data.
  final double? readiness;

  @override
  Widget build(BuildContext context) => PgCard(
    key: const ValueKey('home-readiness'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(l.readinessTitle, style: context.text.titleSmall),
            ),
            Icon(
              Icons.emoji_events_rounded,
              color: context.pg.accent,
              size: 28,
            ),
          ],
        ),
        const SizedBox(height: PgSpace.xs),
        Semantics(
          label: l.readinessTitle,
          value: readiness == null
              ? l.readinessNotYet
              : '${(readiness! * 100).round()}%. ${l.readinessEstimateLabel}',
          excludeSemantics: true,
          child: Text(
            readiness == null
                ? l.readinessNotYet
                : '${(readiness! * 100).round()}%',
            style: context.text.headlineMedium?.copyWith(
              color: readiness == null
                  ? context.pg.mutedText
                  : context.colors.primary,
            ),
          ),
        ),
        const SizedBox(height: PgSpace.md),
        PgProgressBar(value: readiness),
        const SizedBox(height: PgSpace.sm),
        Text(
          l.readinessEstimateLabel,
          key: const ValueKey('home-readiness-estimate'),
          style: context.text.bodySmall?.copyWith(
            color: context.pg.mutedText,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: PgSpace.xs),
        Text(
          l.readinessExplain,
          style: context.text.bodySmall?.copyWith(color: context.pg.mutedText),
        ),
      ],
    ),
  );
}

class _FeatureGrid extends StatelessWidget {
  const _FeatureGrid({required this.l});

  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    final c = context.colors.primary;
    final tiles = [
      FeatureTile(
        icon: Icons.checklist_rounded,
        color: c,
        title: l.featureTests,
        subtitle: l.featureTestsDesc,
        soon: false,
        onTap: () => context.go(Routes.topics),
      ),
      FeatureTile(
        icon: Icons.style_rounded,
        color: PgColors.violet,
        title: l.featureTickets,
        subtitle: l.featureTicketsDesc,
        soon: false,
        onTap: () => context.go(Routes.tickets),
      ),
      FeatureTile(
        icon: Icons.timer_rounded,
        color: context.pg.accent,
        title: l.featureExam,
        subtitle: l.featureExamDesc,
        soon: false,
        onTap: () => context.go(Routes.exam),
      ),
      FeatureTile(
        icon: Icons.smart_toy_rounded,
        color: context.pg.info,
        title: l.featureMentor,
        subtitle: l.featureMentorDesc,
        soon: false,
        onTap: () => context.push(Routes.aiTutor),
      ),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        // Two columns normally; one column on very narrow screens / large text.
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final cols = box.maxWidth < 300 || textScale > 1.6 ? 1 : 2;
        const gap = PgSpace.md;
        final w = (box.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [for (final t in tiles) SizedBox(width: w, child: t)],
        );
      },
    );
  }
}

/// "Bugungi vazifa": the next unfinished task of today's plan, or an
/// invitation to build a plan (design reference, home screen).
class _DailyTaskCard extends StatelessWidget {
  const _DailyTaskCard({required this.snapshot});

  final LearningSnapshot? snapshot;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = snapshot;
    Widget row({
      required IconData icon,
      required Color color,
      required String title,
      String? subtitle,
      VoidCallback? onPlay,
    }) => PgCard(
      key: const ValueKey('home-daily-task'),
      child: Row(
        children: [
          IconChip(icon: icon, color: color),
          const SizedBox(width: PgSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleSmall),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: context.text.bodySmall?.copyWith(
                      color: context.pg.mutedText,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onPlay != null) ...[
            const SizedBox(width: PgSpace.sm),
            PlayButton(
              semanticLabel: l.dailyTaskStartSemantics(title),
              onPressed: onPlay,
            ),
          ],
        ],
      ),
    );

    if (s == null) {
      return row(
        icon: Icons.flag_rounded,
        color: context.pg.accent,
        title: l.dailyTaskEmpty,
      );
    }
    if (!s.hasPlan || s.planEnded) {
      return row(
        icon: Icons.event_note_rounded,
        color: context.colors.primary,
        title: l.dailyTaskCreatePlan,
        subtitle: l.dailyTaskCreatePlanDesc,
        onPlay: () => context.go(Routes.plan),
      );
    }
    final next = s.nextTask;
    if (next == null) {
      return row(
        icon: Icons.check_circle_rounded,
        color: context.pg.success,
        title: l.planAllDoneToday,
      );
    }
    final task = next.$2;
    return row(
      icon: taskIcon(task),
      color: taskColor(context, task),
      title: taskTitle(l, task, s),
      subtitle: l.taskMinutes(task.minutes),
      onPlay: () => openTask(context, task, s),
    );
  }
}
