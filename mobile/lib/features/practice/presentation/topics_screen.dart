import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/icon_chip.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/widgets/responsive.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/attempts_repository.dart';
import 'practice_providers.dart';
import 'widgets/content_gate.dart';

/// Topic tests: one card per topic with the learner's progress.
class TopicsScreen extends ConsumerWidget {
  const TopicsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final topics = ref.watch(topicsProvider).value ?? const [];
    final progress = ref.watch(topicProgressProvider).value ?? const {};
    return Scaffold(
      appBar: AppBar(title: Text(l.topicsTitle)),
      body: ContentGate(
        child: MaxWidth(
          child: ListView.separated(
            padding: const EdgeInsets.all(PgSpace.screen),
            itemCount: topics.length,
            separatorBuilder: (_, _) => const SizedBox(height: PgSpace.sm),
            itemBuilder: (context, i) {
              final t = topics[i];
              final p = progress[t.id] ?? TopicProgress.zero;
              final ratio = t.questionCount == 0
                  ? 0.0
                  : p.correct / t.questionCount;
              return PgCard(
                onTap: () =>
                    context.push(Routes.practice('topic', t.id, title: t.name)),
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
                          Text(t.name, style: context.text.titleSmall),
                          const SizedBox(height: 2),
                          Text(
                            p.answered == 0
                                ? l.topicQuestionCount(t.questionCount)
                                : l.topicProgressLabel(
                                    p.correct,
                                    t.questionCount,
                                  ),
                            style: context.text.bodySmall?.copyWith(
                              color: context.pg.mutedText,
                            ),
                          ),
                          const SizedBox(height: PgSpace.sm),
                          PgProgressBar(value: ratio, height: 6),
                        ],
                      ),
                    ),
                    const SizedBox(width: PgSpace.md),
                    Text(
                      '${(ratio * 100).round()}%',
                      style: context.text.labelLarge,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
