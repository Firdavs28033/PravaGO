import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/bar_chart.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/readiness_ring.dart';
import '../../../core/widgets/responsive.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/gen/app_localizations.dart';

/// Statistics. With no answered questions yet, every number is a real zero
/// and the readiness ring stays unassessed.
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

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
      appBar: AppBar(title: Text(l.statsTitle)),
      body: MaxWidth(
        child: ListView(
          padding: const EdgeInsets.all(PgSpace.screen),
          children: [
            PgCard(
              child: Column(
                children: [
                  ReadinessRing(
                    value: null,
                    size: 132,
                    caption: l.statsReadiness,
                  ),
                  const SizedBox(height: PgSpace.lg),
                  Text(
                    l.statsEmptyTitle,
                    style: context.text.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: PgSpace.xs),
                  Text(
                    l.statsEmptyBody,
                    style: context.text.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: PgSpace.md),
            Row(
              children: [
                Expanded(
                  child: _Metric(
                    value: '0',
                    label: l.statsAnswered,
                    color: context.colors.onSurface,
                  ),
                ),
                const SizedBox(width: PgSpace.sm),
                Expanded(
                  child: _Metric(
                    value: '0',
                    label: l.statsCorrect,
                    color: context.pg.successText,
                  ),
                ),
                const SizedBox(width: PgSpace.sm),
                Expanded(
                  child: _Metric(
                    value: '0',
                    label: l.statsWrong,
                    color: context.pg.errorText,
                  ),
                ),
              ],
            ),
            SectionHeader(l.statsWeekly),
            PgCard(
              child: PgBarChart(
                values: const [0, 0, 0, 0, 0, 0, 0],
                labels: days,
                semanticLabel: '${l.statsWeekly}: 0',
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
