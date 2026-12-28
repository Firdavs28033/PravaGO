import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import '../../../core/widgets/section_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../account/presentation/guest_access_provider.dart';
import '../../keywords/presentation/keywords_providers.dart';
import '../../learning/domain/learning_snapshot.dart';
import '../../learning/presentation/learning_providers.dart';

/// Learning hub. Smart learning (plan, review, adaptive practice), topic
/// tests, tickets, signs and mistakes review work offline from the verified
/// content pack; the rest is marked "Tez kunda".
class LearnScreen extends ConsumerWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(learningSnapshotProvider).value;
    final access = ref.watch(guestAccessProvider);
    final hasKeywords = ref.watch(keywordDeckProvider).value != null;
    void practice(String mode, String id, String title) =>
        context.push(Routes.practice(mode, id, title: title));
    // (key, icon, colour, title, subtitle, action); all of them need an account
    final smart = <(String, IconData, Color, String, String, VoidCallback)>[
      (
        'learn-plan',
        Icons.event_note_rounded,
        context.colors.primary,
        l.learnPlan,
        l.learnPlanDesc,
        () => context.go(Routes.plan),
      ),
      (
        'learn-review',
        Icons.update_rounded,
        context.pg.info,
        l.learnReview,
        (s?.dueCount ?? 0) > 0
            ? l.learnReviewDesc(s!.dueQueue.length)
            : l.learnReviewNone,
        () => practice('review', 'queue', l.learnReview),
      ),
      (
        'learn-smart',
        Icons.auto_awesome_rounded,
        PgColors.violet,
        l.learnSmart,
        l.learnSmartDesc,
        () => practice('smart', LearningSnapshot.allTopics, l.learnSmart),
      ),
      (
        'learn-quick',
        Icons.bolt_rounded,
        context.pg.accent,
        l.learnQuick,
        l.learnQuickDesc,
        () => practice('quick', 'all', l.learnQuick),
      ),
      (
        'learn-repeated',
        Icons.psychology_alt_rounded,
        context.pg.errorText,
        l.learnRepeated,
        (s?.repeated.length ?? 0) > 0
            ? l.learnRepeatedDesc(s!.repeated.length)
            : l.learnRepeatedNone,
        () => practice('repeated', 'all', l.learnRepeated),
      ),
      (
        'learn-placement',
        Icons.assignment_turned_in_rounded,
        context.pg.success,
        l.learnPlacement,
        l.learnPlacementDesc,
        () => context.push(Routes.placement),
      ),
    ];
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
        Icons.all_inclusive_rounded,
        context.pg.info,
        l.learnMarathon,
        l.learnMarathonDesc,
        Routes.marathon,
      ),
      (
        Icons.signpost_rounded,
        context.pg.errorText,
        l.learnSigns,
        l.learnSignsDesc,
        Routes.signs,
      ),
      if (hasKeywords)
        (
          Icons.key_rounded,
          PgColors.violet,
          l.learnKeywords,
          l.learnKeywordsDesc,
          Routes.keywords,
        ),
      (
        Icons.replay_rounded,
        context.pg.accent,
        l.learnMistakes,
        l.learnMistakesDesc,
        Routes.mistakes,
      ),
      (
        Icons.bookmark_rounded,
        context.colors.primary,
        l.learnSaved,
        l.learnSavedDesc,
        Routes.saved,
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
      appBar: AppBar(
        title: Text(l.learnTitle),
        actions: [
          IconButton(
            key: const ValueKey('learn-search'),
            icon: const Icon(Icons.search_rounded),
            tooltip: l.searchTitle,
            onPressed: () => context.go(Routes.search),
          ),
          const SizedBox(width: PgSpace.sm),
        ],
      ),
      body: MaxWidth(
        child: ListView(
          padding: const EdgeInsets.all(PgSpace.screen),
          children: [
            Text(l.learnSubtitle, style: context.text.bodyMedium),
            SectionHeader(l.learnSmartSection),
            for (final (key, icon, color, title, desc, onTap) in smart) ...[
              FeatureTile(
                key: ValueKey(key),
                icon: icon,
                color: color,
                title: title,
                subtitle: desc,
                layout: Axis.horizontal,
                soon: false,
                locked: access.limited,
                onTap: onTap,
              ),
              const SizedBox(height: PgSpace.md),
            ],
            SectionHeader(l.learningSection),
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
                locked: route != null && access.isLocked(route),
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
