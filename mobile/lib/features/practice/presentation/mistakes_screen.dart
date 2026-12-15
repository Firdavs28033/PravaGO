import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/icon_chip.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/responsive.dart';
import '../../../l10n/gen/app_localizations.dart';
import 'practice_providers.dart';
import 'widgets/content_gate.dart';

/// Questions whose latest answer was wrong. Answering one correctly removes
/// it from the list.
class MistakesScreen extends ConsumerWidget {
  const MistakesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final mistakes = ref.watch(mistakesProvider);
    final items = mistakes.value ?? const [];
    return Scaffold(
      appBar: AppBar(title: Text(l.mistakesTitle)),
      body: ContentGate(
        child: mistakes.isLoading && items.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : items.isEmpty
            ? EmptyState(
                icon: Icons.emoji_events_rounded,
                title: l.mistakesEmptyTitle,
                body: l.mistakesEmptyBody,
              )
            : MaxWidth(
                child: ListView(
                  padding: const EdgeInsets.all(PgSpace.screen),
                  children: [
                    PgCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              IconChip(
                                icon: Icons.replay_rounded,
                                color: context.pg.accent,
                              ),
                              const SizedBox(width: PgSpace.md),
                              Expanded(
                                child: Text(
                                  l.mistakesCount(items.length),
                                  style: context.text.titleSmall,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: PgSpace.sm),
                          Text(
                            l.mistakesHint,
                            style: context.text.bodySmall?.copyWith(
                              color: context.pg.mutedText,
                            ),
                          ),
                          const SizedBox(height: PgSpace.lg),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: context.pg.success,
                            ),
                            onPressed: () => context.push(
                              Routes.practice(
                                'mistakes',
                                'all',
                                title: l.mistakesTitle,
                              ),
                            ),
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: Text(l.mistakesStart),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: PgSpace.md),
                    for (final q in items) ...[
                      PgCard(
                        padding: const EdgeInsets.all(PgSpace.md),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.cancel_rounded,
                              color: context.pg.errorText,
                              size: 20,
                            ),
                            const SizedBox(width: PgSpace.sm),
                            Expanded(
                              child: Text(
                                q.stem,
                                style: context.text.bodyMedium,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: PgSpace.sm),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}
