import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../app/theme/tokens.dart';
import '../../../../core/widgets/badges.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/content.dart';
import '../practice_providers.dart';

/// Bookmark toggle for the question on screen.
class SaveQuestionButton extends ConsumerWidget {
  const SaveQuestionButton({super.key, required this.questionId});

  final String questionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final saved =
        ref.watch(savedQuestionIdsProvider).value?.contains(questionId) ??
        false;
    return IconButton(
      key: const ValueKey('save-question'),
      isSelected: saved,
      icon: const Icon(Icons.bookmark_border_rounded),
      selectedIcon: Icon(Icons.bookmark_rounded, color: context.colors.primary),
      tooltip: saved ? l.savedRemove : l.savedAdd,
      onPressed: () =>
          ref.read(savedQuestionIdsProvider.notifier).toggle(questionId),
    );
  }
}

/// Folded explanations of the wrong options the learner did not choose.
class OtherOptions extends StatelessWidget {
  const OtherOptions({super.key, required this.options});

  final List<AnswerChoice> options;

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
    child: Material(
      type: MaterialType.transparency,
      child: ExpansionTile(
        key: const ValueKey('other-options'),
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: PgSpace.sm),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        title: Text(
          AppLocalizations.of(context).quizOtherOptions,
          style: context.text.labelLarge,
        ),
        children: [
          for (final (i, o) in options.indexed) ...[
            if (i > 0) const SizedBox(height: PgSpace.md),
            Text(o.text, style: context.text.titleSmall),
            const SizedBox(height: PgSpace.xs),
            Text(o.whyIncorrect, style: context.text.bodyMedium),
          ],
        ],
      ),
    ),
  );
}

String _sourceKind(AppLocalizations l, String kind) => switch (kind) {
  'official' => l.sourceKindOfficial,
  'partner' => l.sourceKindPartner,
  'in_house' => l.sourceKindInHouse,
  _ => l.sourceKindSynthetic,
};

String _review(AppLocalizations l, QuestionReview review) => switch (review) {
  QuestionReview.instructor => l.questionReviewInstructor,
  QuestionReview.rulesText => l.questionReviewRulesText,
  QuestionReview.none => l.questionReviewNone,
};

/// Where the question comes from and which rules it is based on
/// (FR-Q-3, FR-Q-4).
Future<void> showQuestionSource(BuildContext context, PracticeQuestion q) {
  final l = AppLocalizations.of(context);
  Widget row(BuildContext context, String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: PgSpace.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.text.bodySmall?.copyWith(color: context.pg.mutedText),
        ),
        const SizedBox(height: 2),
        Text(value, style: context.text.bodyLarge),
      ],
    ),
  );
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          PgSpace.screen,
          0,
          PgSpace.screen,
          PgSpace.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l.questionSourceTitle,
                      style: sheet.text.titleMedium,
                    ),
                  ),
                ),
                if (q.synthetic) const SyntheticBadge(),
              ],
            ),
            const SizedBox(height: PgSpace.lg),
            if (q.source case final s?)
              row(
                sheet,
                l.questionSourceOrigin,
                '${_sourceKind(l, s.kind)}\n${s.name}',
              ),
            if (q.ruleRefs.isNotEmpty)
              row(
                sheet,
                l.questionSourceRules,
                [
                  for (final r in q.ruleRefs)
                    l.questionSourceRule(r.document, r.version, r.clause),
                ].join('\n'),
              ),
            if (!q.synthetic)
              row(sheet, l.questionReviewTitle, _review(l, q.review)),
            row(sheet, l.questionSourceCode, q.publicCode),
          ],
        ),
      ),
    ),
  );
}
