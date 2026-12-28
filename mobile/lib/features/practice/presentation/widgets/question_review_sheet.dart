import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../app/theme/tokens.dart';
import '../../../../core/widgets/answer_option.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/content.dart';
import 'question_visual.dart';

/// Bottom sheet with one finished question: the learner's answer, the right
/// one and the explanation (after an exam or a duel).
class QuestionReviewSheet extends StatelessWidget {
  const QuestionReviewSheet({
    super.key,
    required this.question,
    required this.selectedId,
    this.showPicture = false,
  });

  final PracticeQuestion question;

  /// Null when the question was not answered.
  final String? selectedId;

  /// Also show the picture of a question that has no animation.
  final bool showPicture;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final q = question;
    AnswerState stateOf(AnswerChoice c) {
      if (c.isCorrect) return AnswerState.correct;
      if (c.id == selectedId) return AnswerState.wrong;
      return AnswerState.neutral;
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          PgSpace.screen,
          0,
          PgSpace.screen,
          PgSpace.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Nothing is animated during the run itself, only in this review.
            if (q.animation != null || showPicture)
              QuestionVisual(question: q, answered: true),
            Text(q.stem, style: context.text.titleMedium),
            const SizedBox(height: PgSpace.md),
            for (final c in q.choices)
              AnswerOption(
                text: c.text,
                state: stateOf(c),
                selected: c.id == selectedId,
              ),
            const SizedBox(height: PgSpace.sm),
            Text(l.quizExplanation, style: context.text.labelLarge),
            const SizedBox(height: PgSpace.xs),
            Text(q.explanation, style: context.text.bodyMedium),
          ],
        ),
      ),
    );
  }
}
