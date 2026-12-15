import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/illustrations/intersection_painter.dart';
import '../../../core/widgets/badges.dart';
import '../../../core/widgets/feature_tile.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/responsive.dart';
import '../../../l10n/gen/app_localizations.dart';

/// Learning hub. Topic tests, tickets, signs and mistakes review work
/// offline from the verified content pack; the rest is marked "Tez kunda".
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // (icon, colour, title, subtitle, route or null when not built yet)
    final items = <(IconData, Color, String, String, String?)>[
      (
        Icons.checklist_rounded,
        context.colors.primary,
        l.learnTopics,
        l.learnTopicsDesc,
        Routes.topics,
      ),
      (
        Icons.style_rounded,
        PgColors.violet,
        l.learnTickets,
        l.learnTicketsDesc,
        Routes.tickets,
      ),
      (
        Icons.signpost_rounded,
        context.pg.errorText,
        l.learnSigns,
        l.learnSignsDesc,
        Routes.signs,
      ),
      (
        Icons.replay_rounded,
        context.pg.accent,
        l.learnMistakes,
        l.learnMistakesDesc,
        Routes.mistakes,
      ),
      (
        Icons.route_rounded,
        context.pg.success,
        l.learnJourney,
        l.learnJourneyDesc,
        null,
      ),
      (
        Icons.timer_rounded,
        PgColors.violet,
        l.learnExam,
        l.learnExamDesc,
        Routes.exam,
      ),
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
            for (final (icon, color, title, desc, route) in items) ...[
              FeatureTile(
                icon: icon,
                color: color,
                title: title,
                subtitle: desc,
                layout: Axis.horizontal,
                soon: route == null,
                onTap: route == null ? null : () => context.go(route),
              ),
              const SizedBox(height: PgSpace.md),
            ],
          ],
        ),
      ),
    );
  }
}
