import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/illustrations/intersection_painter.dart';
import '../../../core/illustrations/journey_painter.dart';
import '../../../core/widgets/badges.dart';
import '../../../core/widgets/bar_chart.dart';
import '../../../core/widgets/icon_chip.dart';
import '../../../core/widgets/motion.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/widgets/readiness_ring.dart';
import '../../../core/widgets/responsive.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/synthetic_samples.dart';

/// DEV ONLY: previews reusable components with clearly labelled synthetic
/// data. Registered only by lib/main_dev.dart.
class DevGalleryScreen extends StatelessWidget {
  const DevGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final days = [
      l.dayMon,
      l.dayTue,
      l.dayWed,
      l.dayThu,
      l.dayFri,
      l.daySat,
      l.daySun,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.devGalleryEntry)),
      body: MaxWidth(
        child: ListView(
          padding: const EdgeInsets.all(PgSpace.screen),
          children: [
            PgCard(
              color: context.pg.info.withValues(alpha: 0.10),
              borderColor: context.pg.info,
              child: Row(
                children: [
                  Icon(Icons.science_rounded, color: context.pg.infoText),
                  const SizedBox(width: PgSpace.md),
                  Expanded(
                    child: Text(
                      l.devGalleryBanner,
                      style: context.text.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
            _Section(title: l.galleryQuestion, child: const _QuestionPreview()),
            _Section(
              title: l.galleryReadiness,
              child: PgCard(
                child: Row(
                  children: [
                    ReadinessRing(
                      value: SyntheticSamples.readiness,
                      size: 112,
                      caption: l.statsReadiness,
                    ),
                    const SizedBox(width: PgSpace.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.readinessTitle,
                            style: context.text.titleSmall,
                          ),
                          const SizedBox(height: PgSpace.sm),
                          const PgProgressBar(
                            value: SyntheticSamples.readiness,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _Section(
              title: l.galleryDailyTask,
              child: PgCard(
                child: Row(
                  children: [
                    IconChip(
                      icon: Icons.track_changes_rounded,
                      color: context.pg.accent,
                    ),
                    const SizedBox(width: PgSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            SyntheticSamples.dailyTask,
                            style: context.text.titleSmall,
                          ),
                          Text(
                            SyntheticSamples.dailyTaskMeta,
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton.filled(
                      onPressed: () {},
                      style: IconButton.styleFrom(
                        backgroundColor: context.pg.success,
                        foregroundColor: PgArt.marking,
                      ),
                      icon: const Icon(Icons.play_arrow_rounded),
                      tooltip: l.startAction,
                    ),
                  ],
                ),
              ),
            ),
            _Section(
              title: l.galleryTopics,
              child: Column(
                children: [
                  for (final (name, p) in SyntheticSamples.topics) ...[
                    PgCard(
                      child: Row(
                        children: [
                          IconChip(
                            icon: Icons.menu_book_rounded,
                            color: context.colors.primary,
                          ),
                          const SizedBox(width: PgSpace.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(name, style: context.text.titleSmall),
                                const SizedBox(height: PgSpace.sm),
                                PgProgressBar(value: p, height: 6),
                              ],
                            ),
                          ),
                          const SizedBox(width: PgSpace.md),
                          Text(
                            '${(p * 100).round()}%',
                            style: context.text.labelLarge,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: PgSpace.sm),
                  ],
                ],
              ),
            ),
            _Section(
              title: l.galleryChart,
              child: PgCard(
                child: PgBarChart(
                  values: SyntheticSamples.weekly,
                  labels: days,
                ),
              ),
            ),
            _Section(
              title: l.galleryPremium,
              child: _PremiumPreview(l: l),
            ),
            _Section(
              title: l.galleryMentor,
              child: _MentorPreview(l: l),
            ),
            _Section(
              title: l.galleryTrafficLab,
              child: const _TrafficLabPreview(),
            ),
            _Section(title: l.galleryJourney, child: const _JourneyPreview()),
            const SizedBox(height: PgSpace.xxl),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionHeader(title, trailing: const SyntheticBadge()),
      child,
    ],
  );
}

enum _AnswerState { neutral, correct, wrong }

/// Answer option row: neutral, correct (green) or wrong (red), with an icon
/// as well as colour so state is not conveyed by colour alone.
class _AnswerOption extends StatelessWidget {
  const _AnswerOption({required this.text, required this.state});

  final String text;
  final _AnswerState state;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pg = context.pg;
    final (
      Color? border,
      Color? fill,
      IconData icon,
      Color iconColor,
      String? semantic,
    ) = switch (state) {
      _AnswerState.neutral => (
        null,
        null,
        Icons.radio_button_unchecked_rounded,
        pg.border,
        null,
      ),
      _AnswerState.correct => (
        pg.success,
        pg.success.withValues(alpha: 0.10),
        Icons.check_circle_rounded,
        pg.success,
        l.answerCorrect,
      ),
      _AnswerState.wrong => (
        pg.errorText,
        pg.errorText.withValues(alpha: 0.08),
        Icons.cancel_rounded,
        pg.errorText,
        l.answerWrong,
      ),
    };
    return Semantics(
      label: semantic == null ? text : '$text. $semantic',
      button: true,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: PgSpace.sm),
        child: PgCard(
          onTap: () {},
          color: fill,
          borderColor: border,
          padding: const EdgeInsets.symmetric(
            horizontal: PgSpace.md,
            vertical: PgSpace.md,
          ),
          child: Row(
            children: [
              Icon(icon, color: iconColor),
              const SizedBox(width: PgSpace.md),
              Expanded(child: Text(text, style: context.text.bodyLarge)),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestionPreview extends StatelessWidget {
  const _QuestionPreview();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PgCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(PgRadius.md),
            child: const ExcludeSemantics(
              child: SizedBox(height: 160, child: IntersectionArt()),
            ),
          ),
          const SizedBox(height: PgSpace.md),
          Text(SyntheticSamples.question, style: context.text.titleMedium),
          const SizedBox(height: PgSpace.md),
          for (var i = 0; i < SyntheticSamples.answers.length; i++)
            _AnswerOption(
              text: SyntheticSamples.answers[i],
              state: i == SyntheticSamples.correctIndex
                  ? _AnswerState.correct
                  : i == SyntheticSamples.wrongIndex
                  ? _AnswerState.wrong
                  : _AnswerState.neutral,
            ),
          const SizedBox(height: PgSpace.sm),
          Row(
            children: [
              IconButton.outlined(
                onPressed: () {},
                icon: const Icon(Icons.arrow_back_rounded),
                tooltip: l.backAction,
              ),
              const SizedBox(width: PgSpace.sm),
              IconButton.outlined(
                onPressed: () {},
                icon: const Icon(Icons.bookmark_border_rounded),
                tooltip: l.galleryQuestion,
              ),
              const SizedBox(width: PgSpace.sm),
              Expanded(
                child: FilledButton(
                  onPressed: () {},
                  child: Text(l.nextAction),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PremiumPreview extends StatelessWidget {
  const _PremiumPreview({required this.l});

  final AppLocalizations l;

  @override
  Widget build(BuildContext context) => PgCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(
          Icons.workspace_premium_rounded,
          color: PgColors.accent,
          size: 40,
        ),
        const SizedBox(height: PgSpace.sm),
        Text(
          l.premiumTitle,
          textAlign: TextAlign.center,
          style: context.text.titleLarge,
        ),
        const SizedBox(height: PgSpace.md),
        for (final (i, (name, price)) in SyntheticSamples.plans.indexed) ...[
          PgCard(
            color: i == 1 ? context.pg.success.withValues(alpha: 0.10) : null,
            borderColor: i == 1 ? context.pg.success : null,
            padding: const EdgeInsets.symmetric(
              horizontal: PgSpace.md,
              vertical: PgSpace.md,
            ),
            child: Row(
              children: [
                Icon(
                  i == 1
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: i == 1 ? context.pg.success : context.pg.border,
                ),
                const SizedBox(width: PgSpace.md),
                Expanded(child: Text(name, style: context.text.bodyMedium)),
                Text(price, style: context.text.titleSmall),
              ],
            ),
          ),
          const SizedBox(height: PgSpace.sm),
        ],
        const SizedBox(height: PgSpace.sm),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: PgGradients.brand,
            borderRadius: BorderRadius.circular(PgRadius.md),
          ),
          child: FilledButton.icon(
            onPressed: () {},
            style: FilledButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
            ),
            icon: const Icon(
              Icons.workspace_premium_rounded,
              color: PgColors.warning,
            ),
            label: Text(l.premiumCta),
          ),
        ),
      ],
    ),
  );
}

class _MentorPreview extends StatelessWidget {
  const _MentorPreview({required this.l});

  final AppLocalizations l;

  @override
  Widget build(BuildContext context) => PgCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 260),
            padding: const EdgeInsets.all(PgSpace.md),
            decoration: BoxDecoration(
              color: context.colors.primary,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(PgRadius.lg),
                topRight: Radius.circular(PgRadius.lg),
                bottomLeft: Radius.circular(PgRadius.lg),
                bottomRight: Radius.circular(PgRadius.sm),
              ),
            ),
            child: Text(
              SyntheticSamples.mentorQuestion,
              style: context.text.bodyMedium?.copyWith(color: PgArt.marking),
            ),
          ),
        ),
        const SizedBox(height: PgSpace.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconChip(
              icon: Icons.smart_toy_rounded,
              color: context.colors.primary,
              size: 36,
            ),
            const SizedBox(width: PgSpace.sm),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(PgSpace.md),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(PgRadius.lg),
                ),
                child: Text(
                  SyntheticSamples.mentorAnswer,
                  style: context.text.bodyMedium,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: PgSpace.md),
        TextField(
          enabled: false,
          decoration: InputDecoration(
            hintText: l.mentorInputHint,
            suffixIcon: const Icon(Icons.send_rounded),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(PgRadius.full),
            ),
          ),
        ),
      ],
    ),
  );
}

class _TrafficLabPreview extends StatefulWidget {
  const _TrafficLabPreview();

  @override
  State<_TrafficLabPreview> createState() => _TrafficLabPreviewState();
}

class _TrafficLabPreviewState extends State<_TrafficLabPreview> {
  int _choice = 1;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    const icons = [
      Icons.turn_left_rounded,
      Icons.straight_rounded,
      Icons.turn_right_rounded,
    ];
    return PgCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(PgRadius.md),
            child: ExcludeSemantics(
              child: AspectRatio(
                aspectRatio: 1.3,
                child: TweenAnimationBuilder<double>(
                  key: ValueKey(_choice),
                  tween: Tween(begin: 0, end: 1),
                  duration: PgMotionScope.duration(
                    context,
                    const Duration(milliseconds: 800),
                  ),
                  builder: (context, v, _) => IntersectionArt(arrowProgress: v),
                ),
              ),
            ),
          ),
          const SizedBox(height: PgSpace.md),
          Row(
            children: [
              for (var i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: PgSpace.sm),
                Expanded(
                  child: Semantics(
                    selected: _choice == i,
                    child: OutlinedButton(
                      onPressed: () => setState(() => _choice = i),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(PgSize.button),
                        backgroundColor: _choice == i
                            ? context.pg.success.withValues(alpha: 0.12)
                            : null,
                        side: BorderSide(
                          color: _choice == i
                              ? context.pg.success
                              : context.pg.border,
                          width: _choice == i ? 2 : 1,
                        ),
                      ),
                      child: Icon(
                        icons[i],
                        color: _choice == i
                            ? context.pg.successText
                            : context.pg.mutedText,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: PgSpace.md),
          FilledButton(onPressed: () {}, child: Text(l.checkAction)),
        ],
      ),
    );
  }
}

class _JourneyPreview extends StatelessWidget {
  const _JourneyPreview();

  @override
  Widget build(BuildContext context) {
    const stops = [
      JourneyStop.done,
      JourneyStop.done,
      JourneyStop.current,
      JourneyStop.locked,
    ];
    final pos = JourneyPainter.layout(stops.length);
    return PgCard(
      child: SizedBox(
        height: 300,
        child: LayoutBuilder(
          builder: (context, c) => Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: JourneyPainter(
                    stops: stops,
                    track: context.pg.track,
                    lockedColor: PgColors.slate400,
                  ),
                ),
              ),
              for (var i = 0; i < stops.length; i++)
                Positioned(
                  left: pos[i].dx < 0.5 ? pos[i].dx * c.maxWidth + 30 : null,
                  right: pos[i].dx >= 0.5
                      ? (1 - pos[i].dx) * c.maxWidth + 30
                      : null,
                  top: pos[i].dy * c.maxHeight - 10,
                  child: Text(
                    SyntheticSamples.journeyStops[i],
                    style: context.text.labelMedium,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
