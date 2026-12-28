import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/bar_chart.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/widgets/readiness_ring.dart';
import '../../../core/widgets/responsive.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../exam/data/exam_history_repository.dart';
import '../../exam/presentation/exam_screen.dart'
    show examEndNote, formatDuration;
import '../../learning/domain/learning_engine.dart';
import '../domain/learning_stats.dart';
import 'stats_providers.dart';

/// Statistics with three tabs: Umumiy (overview), Mavzular (topic mastery)
/// and Dinamika (last 7 days + simulation history). Every number comes from
/// [LearningStats]; definitions are in docs/STATISTICS.md.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final stats = ref.watch(learningStatsProvider);
    final data = stats.value ?? _empty;
    final largeText =
        MediaQuery.textScalerOf(context).scale(1) > PgTextScale.control;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.statsTitle),
          bottom: TabBar(
            // Large text scrolls instead of being cut.
            isScrollable: largeText,
            tabAlignment: largeText ? TabAlignment.start : null,
            tabs: [
              Tab(text: l.statsTabOverview),
              Tab(text: l.statsTabTopics),
              Tab(text: l.statsTabTrend),
            ],
          ),
        ),
        body: MaxWidth(
          child: TabBarView(
            children: [
              _Overview(stats: data),
              _Topics(stats: data),
              _Trend(stats: data, now: ref.watch(nowProvider)()),
            ],
          ),
        ),
      ),
    );
  }
}

const _empty = LearningStats(
  answered: 0,
  correct: 0,
  distinctAnswered: 0,
  topics: [],
  daily: [0, 0, 0, 0, 0, 0, 0],
  dailyAccuracy: [null, null, null, null, null, null, null],
  exams: [],
);

String _pct(double v) => '${(v * 100).round()}%';

class _Overview extends StatelessWidget {
  const _Overview({required this.stats});

  final LearningStats stats;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final accuracy = stats.accuracy;
    return ListView(
      padding: const EdgeInsets.all(PgSpace.screen),
      children: [
        PgCard(
          child: Column(
            children: [
              ReadinessRing(
                key: const ValueKey('stats-readiness'),
                value: stats.readiness,
                size: 132,
                caption: l.statsReadiness,
              ),
              const SizedBox(height: PgSpace.md),
              Text(
                l.readinessEstimateLabel,
                key: const ValueKey('readiness-estimate-label'),
                style: context.text.bodySmall?.copyWith(
                  color: context.pg.mutedText,
                ),
                textAlign: TextAlign.center,
              ),
              if (stats.estimate?.low != null) ...[
                const SizedBox(height: PgSpace.xs),
                Text(
                  l.readinessRange(
                    (stats.estimate!.low! * 100).round(),
                    (stats.estimate!.high! * 100).round(),
                  ),
                  key: const ValueKey('readiness-range'),
                  style: context.text.bodySmall?.copyWith(
                    color: context.pg.mutedText,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              if (stats.readiness == null) ...[
                const SizedBox(height: PgSpace.md),
                Text(
                  stats.isEmpty ? l.statsEmptyTitle : l.readinessNotYet,
                  style: context.text.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: PgSpace.xs),
                Text(
                  stats.isEmpty
                      ? l.statsEmptyBody
                      : stats.estimate?.state == ReadinessState.needExam
                      ? l.readinessNeedExam
                      : l.readinessNeedAnswers(
                          LearningConfig.v1.minAnswers,
                          stats.estimate?.answers ?? stats.answered,
                        ),
                  style: context.text.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: PgSpace.md),
        Row(
          children: [
            Expanded(
              child: _Metric(
                value: '${stats.answered}',
                label: l.statsAnswered,
                color: context.colors.onSurface,
              ),
            ),
            const SizedBox(width: PgSpace.sm),
            Expanded(
              child: _Metric(
                value: '${stats.correct}',
                label: l.statsCorrect,
                color: context.pg.successText,
              ),
            ),
            const SizedBox(width: PgSpace.sm),
            Expanded(
              child: _Metric(
                value: '${stats.wrong}',
                label: l.statsWrong,
                color: context.pg.errorText,
              ),
            ),
          ],
        ),
        const SizedBox(height: PgSpace.sm),
        Row(
          children: [
            Expanded(
              child: _Metric(
                value: accuracy == null ? '—' : _pct(accuracy),
                label: l.statsAccuracy,
                color: context.colors.primary,
              ),
            ),
            const SizedBox(width: PgSpace.sm),
            Expanded(
              flex: 2,
              child: Semantics(
                container: true,
                child: PgCard(
                  padding: const EdgeInsets.all(PgSpace.md),
                  child: Row(
                    children: [
                      Icon(Icons.timer_rounded, color: context.pg.accent),
                      const SizedBox(width: PgSpace.sm),
                      Expanded(
                        child: Text(
                          l.statsExamsPassed(
                            stats.examsPassed,
                            stats.exams.length,
                          ),
                          style: context.text.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: PgSpace.md),
        Text(
          l.statsDistinct(stats.distinctAnswered),
          style: context.text.bodySmall?.copyWith(color: context.pg.mutedText),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _Topics extends StatelessWidget {
  const _Topics({required this.stats});

  final LearningStats stats;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (stats.topics.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(PgSpace.screen),
          child: Text(
            l.statsEmptyBody,
            style: context.text.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(PgSpace.screen),
      itemCount: stats.topics.length,
      separatorBuilder: (_, _) => const SizedBox(height: PgSpace.sm),
      itemBuilder: (context, i) {
        final t = stats.topics[i];
        final value = t.answered == 0 ? null : t.mastery;
        final shown = value == null ? l.statsTopicNoData : _pct(value);
        return Semantics(
          label: t.name,
          value: shown,
          excludeSemantics: true,
          child: PgCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(t.name, style: context.text.titleSmall),
                    ),
                    const SizedBox(width: PgSpace.sm),
                    Text(
                      shown,
                      style: context.text.bodySmall?.copyWith(
                        color: value == null
                            ? context.pg.mutedText
                            : context.colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: PgSpace.sm),
                PgProgressBar(value: value),
                const SizedBox(height: PgSpace.xs),
                Text(
                  '${t.correct} / ${t.questionCount}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.pg.mutedText,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Trend extends StatelessWidget {
  const _Trend({required this.stats, required this.now});

  final LearningStats stats;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final names = [
      l.dayMon,
      l.dayTue,
      l.dayWed,
      l.dayThu,
      l.dayFri,
      l.daySat,
      l.daySun,
    ];
    // Oldest first, ending today, so the labels follow the real weekdays.
    final labels = [
      for (var i = 6; i >= 0; i--)
        names[now.subtract(Duration(days: i)).weekday - 1],
    ];
    final total = stats.daily.fold(0, (s, v) => s + v);
    final peak = stats.daily.fold(0, (m, v) => v > m ? v : m);
    return ListView(
      padding: const EdgeInsets.all(PgSpace.screen),
      children: [
        SectionHeader(l.statsWeekly),
        PgCard(
          child: PgBarChart(
            values: [for (final v in stats.daily) peak == 0 ? 0.0 : v / peak],
            labels: labels,
            valueLabels: [for (final v in stats.daily) v == 0 ? '' : '$v'],
            semanticLabel: '${l.statsWeekly}: $total',
          ),
        ),
        SectionHeader(l.statsDailyAccuracy),
        PgCard(
          child: PgBarChart(
            values: [for (final v in stats.dailyAccuracy) v ?? 0.0],
            labels: labels,
            valueLabels: [
              for (final v in stats.dailyAccuracy) v == null ? '' : _pct(v),
            ],
            semanticLabel: [
              for (var i = 0; i < 7; i++)
                '${labels[i]} ${stats.dailyAccuracy[i] == null ? '—' : _pct(stats.dailyAccuracy[i]!)}',
            ].join(', '),
          ),
        ),
        SectionHeader(l.examHistoryTitle),
        if (stats.exams.isEmpty)
          PgCard(
            child: Text(
              l.examHistoryEmpty,
              style: context.text.bodyMedium?.copyWith(
                color: context.pg.mutedText,
              ),
            ),
          )
        else
          for (final e in stats.exams) _ExamRow(record: e),
      ],
    );
  }
}

class _ExamRow extends StatelessWidget {
  const _ExamRow({required this.record});

  final ExamRecord record;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final color = record.passed ? context.pg.successText : context.pg.errorText;
    final local = record.finishedAt.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    final date =
        '${two(local.day)}.${two(local.month)}.${local.year} '
        '${two(local.hour)}:${two(local.minute)}';
    final note = examEndNote(l, record.endReason, record.incorrect);
    return Padding(
      padding: const EdgeInsets.only(bottom: PgSpace.sm),
      child: PgCard(
        child: Row(
          children: [
            Icon(
              record.passed ? Icons.check_circle_rounded : Icons.cancel_rounded,
              color: color,
            ),
            const SizedBox(width: PgSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.passed ? l.examPassed : l.examFailed,
                    style: context.text.titleSmall?.copyWith(color: color),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$date · ${formatDuration(record.elapsed)}'
                    '${note == null ? '' : ' · $note'}',
                    style: context.text.bodySmall?.copyWith(
                      color: context.pg.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${record.correct}/${record.questionCount}',
              style: context.text.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    value: value,
    excludeSemantics: true,
    child: PgCard(
      padding: const EdgeInsets.symmetric(
        vertical: PgSpace.md,
        horizontal: PgSpace.sm,
      ),
      child: Column(
        children: [
          Text(
            value,
            style: context.text.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall?.copyWith(
              color: context.pg.mutedText,
            ),
          ),
        ],
      ),
    ),
  );
}
