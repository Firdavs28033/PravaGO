import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/badges.dart';
import '../../../core/widgets/icon_chip.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/widgets/responsive.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../account/presentation/guest_access_provider.dart';
import '../data/attempts_repository.dart';
import '../domain/content.dart';
import 'practice_providers.dart';
import 'widgets/content_gate.dart';

const _lengths = [10, 20];

/// Asks how long the test should be (FR-T-1), unless the topic is so small
/// that there is nothing to choose. A [locked] topic goes straight to the
/// router, which shows the sign-in hint.
Future<void> startTopicTest(
  BuildContext context,
  TopicInfo topic, {
  bool locked = false,
}) async {
  final options = [
    for (final n in _lengths)
      if (!locked && n < topic.questionCount) n,
  ];
  int? limit;
  if (options.isNotEmpty) {
    final l = AppLocalizations.of(context);
    // 0 = every question; null = dismissed.
    final picked = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: PgSpace.screen),
              child: Semantics(
                header: true,
                child: Text(
                  l.topicLengthTitle,
                  textAlign: TextAlign.center,
                  style: sheet.text.titleMedium,
                ),
              ),
            ),
            const SizedBox(height: PgSpace.sm),
            for (final n in [...options, 0])
              ListTile(
                key: ValueKey('topic-length-$n'),
                leading: Icon(
                  n == 0 ? Icons.all_inclusive_rounded : Icons.bolt_rounded,
                  color: sheet.colors.primary,
                ),
                title: Text(
                  n == 0
                      ? l.topicLengthAll(topic.questionCount)
                      : l.topicLengthCount(n),
                ),
                onTap: () => Navigator.of(sheet).pop(n),
              ),
            const SizedBox(height: PgSpace.sm),
          ],
        ),
      ),
    );
    if (picked == null || !context.mounted) return;
    limit = picked == 0 ? null : picked;
  }
  await context.push(
    Routes.practice('topic', topic.id, title: topic.name, limit: limit),
  );
}

/// Topic tests: one card per topic with the learner's progress.
class TopicsScreen extends ConsumerWidget {
  const TopicsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final topics = ref.watch(topicsProvider).value ?? const [];
    final access = ref.watch(guestAccessProvider);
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
              final locked = access.isTopicLocked(t.id);
              final p = progress[t.id] ?? TopicProgress.zero;
              final ratio = t.questionCount == 0
                  ? 0.0
                  : p.correct / t.questionCount;
              return PgCard(
                onTap: () => startTopicTest(context, t, locked: locked),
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
                    if (locked)
                      Semantics(label: l.lockedLabel, child: const LockMark())
                    else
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
