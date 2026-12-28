import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/badges.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/widgets/readiness_ring.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../account/presentation/guest_access_provider.dart';
import '../../practice/data/attempts_repository.dart';
import '../../practice/domain/content.dart';
import '../../practice/presentation/practice_providers.dart';
import '../../practice/presentation/topics_screen.dart';

/// Home → "Mavzular": the share of all questions whose latest answer was
/// correct, then the same share per topic. Hidden while no content is loaded.
///
/// This is plain progress, not the readiness estimate at the top of Home.
class HomeTopics extends ConsumerWidget {
  const HomeTopics({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final topics = ref.watch(topicsProvider).value ?? const <TopicInfo>[];
    final total = topics.fold(0, (s, t) => s + t.questionCount);
    if (total == 0) return const SizedBox.shrink();
    final access = ref.watch(guestAccessProvider);
    final progress = ref.watch(topicProgressProvider).value ?? const {};
    // A smaller new pack may hold fewer questions than were once answered.
    int correctIn(TopicInfo t) => (progress[t.id] ?? TopicProgress.zero).correct
        .clamp(0, t.questionCount);
    final correct = topics.fold(0, (s, t) => s + correctIn(t));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l.topicsTitle),
        PgCard(
          padding: const EdgeInsets.symmetric(vertical: PgSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: PgSpace.lg),
                child: Row(
                  children: [
                    ReadinessRing(
                      key: const ValueKey('home-overall-ring'),
                      value: correct / total,
                      size: 88,
                    ),
                    const SizedBox(width: PgSpace.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.homeOverallProgress,
                            style: context.text.titleSmall,
                          ),
                          const SizedBox(height: PgSpace.xs),
                          Text(
                            l.topicProgressLabel(correct, total),
                            style: context.text.bodySmall?.copyWith(
                              color: context.pg.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: PgSpace.md),
              for (final t in topics)
                _TopicRow(
                  topic: t,
                  ratio: _ratio(correctIn(t), t),
                  locked: access.isTopicLocked(t.id),
                ),
            ],
          ),
        ),
      ],
    );
  }

  static double _ratio(int correct, TopicInfo t) =>
      t.questionCount == 0 ? 0 : correct / t.questionCount;
}

class _TopicRow extends StatelessWidget {
  const _TopicRow({
    required this.topic,
    required this.ratio,
    required this.locked,
  });

  final TopicInfo topic;
  final double ratio;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final percent = '${(ratio * 100).round()}%';
    void start() => startTopicTest(context, topic, locked: locked);
    return Semantics(
      label: topic.name,
      value: locked ? AppLocalizations.of(context).lockedLabel : percent,
      button: true,
      excludeSemantics: true,
      onTap: start,
      child: InkWell(
        key: ValueKey('home-topic-${topic.id}'),
        onTap: start,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: PgSize.touch),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: PgSpace.lg,
              vertical: PgSpace.sm,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(topic.name, style: context.text.bodyMedium),
                    ),
                    const SizedBox(width: PgSpace.md),
                    if (locked)
                      const LockMark()
                    else
                      Text(percent, style: context.text.labelLarge),
                  ],
                ),
                const SizedBox(height: PgSpace.xs),
                PgProgressBar(value: ratio, height: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
