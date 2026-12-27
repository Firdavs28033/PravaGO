import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/responsive.dart';
import '../../../l10n/gen/app_localizations.dart';
import 'practice_providers.dart';
import 'widgets/content_gate.dart';
import 'widgets/question_details.dart';

/// Bookmarked questions: practise all of them, open one, or remove it.
class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final saved = ref.watch(savedQuestionsProvider);
    final items = saved.value ?? const [];
    return Scaffold(
      appBar: AppBar(title: Text(l.savedTitle)),
      body: ContentGate(
        child: saved.isLoading && items.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : items.isEmpty
            ? EmptyState(
                icon: Icons.bookmark_border_rounded,
                title: l.savedEmptyTitle,
                body: l.savedEmptyBody,
              )
            : MaxWidth(
                child: ListView.separated(
                  padding: const EdgeInsets.all(PgSpace.screen),
                  itemCount: items.length + 1,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: PgSpace.sm),
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return FilledButton.icon(
                        onPressed: () => context.push(
                          Routes.practice('saved', 'all', title: l.savedTitle),
                        ),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(l.savedStart(items.length)),
                      );
                    }
                    final q = items[i - 1];
                    return PgCard(
                      padding: const EdgeInsets.only(
                        left: PgSpace.lg,
                        top: PgSpace.md,
                        bottom: PgSpace.md,
                      ),
                      onTap: () => context.push(
                        Routes.practice(
                          'search',
                          q.questionId,
                          title: l.savedTitle,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              q.stem,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.bodyMedium,
                            ),
                          ),
                          SaveQuestionButton(questionId: q.questionId),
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
