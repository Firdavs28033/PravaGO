import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/illustrations/intersection_painter.dart';
import '../../../core/widgets/badges.dart';
import '../../../core/widgets/feature_tile.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/responsive.dart';
import '../../../l10n/gen/app_localizations.dart';

/// Learning hub. All sections are placeholders until content and engines
/// land in later phases, and are marked "Tez kunda".
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = [
      (
        Icons.checklist_rounded,
        context.colors.primary,
        l.learnTopics,
        l.learnTopicsDesc,
      ),
      (
        Icons.signpost_rounded,
        context.pg.errorText,
        l.learnSigns,
        l.learnSignsDesc,
      ),
      (
        Icons.route_rounded,
        context.pg.success,
        l.learnJourney,
        l.learnJourneyDesc,
      ),
      (
        Icons.replay_rounded,
        context.pg.accent,
        l.learnMistakes,
        l.learnMistakesDesc,
      ),
      (Icons.timer_rounded, PgColors.violet, l.learnExam, l.learnExamDesc),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.learnTitle)),
      body: MaxWidth(
        child: ListView(
          padding: const EdgeInsets.all(PgSpace.screen),
          children: [
            Text(l.learnSubtitle, style: context.text.bodyMedium),
            const SizedBox(height: PgSpace.lg),
            Semantics(
              label: l.featureSoonSemantics(l.learnTrafficLab),
              excludeSemantics: true,
              child: PgCard(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const ClipRRect(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(PgRadius.lg),
                      ),
                      child: SizedBox(height: 150, child: IntersectionArt()),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(PgSpace.lg),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.learnTrafficLab,
                                  style: context.text.titleSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  l.learnTrafficLabDesc,
                                  style: context.text.bodySmall?.copyWith(
                                    color: context.pg.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SoonBadge(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: PgSpace.md),
            for (final (icon, color, title, desc) in items) ...[
              FeatureTile(
                icon: icon,
                color: color,
                title: title,
                subtitle: desc,
                layout: Axis.horizontal,
              ),
              const SizedBox(height: PgSpace.md),
            ],
          ],
        ),
      ),
    );
  }
}
