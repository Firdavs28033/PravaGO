import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../../l10n/gen/app_localizations.dart';
import 'pg_card.dart';

enum AnswerState { neutral, correct, wrong }

/// Answer option row: neutral, correct (green) or wrong (red), with an icon
/// as well as colour so state is not conveyed by colour alone.
class AnswerOption extends StatelessWidget {
  const AnswerOption({
    super.key,
    required this.text,
    required this.state,
    this.onTap,
    this.selected = false,
    this.highlighted = false,
  });

  final String text;
  final AnswerState state;

  /// Null once the question is answered (options become read-only).
  final VoidCallback? onTap;

  /// The learner's own choice (adds "selected" to the announcement).
  final bool selected;

  /// Neutral state chosen without revealing correctness (exam mode):
  /// primary border and a filled radio icon.
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pg = context.pg;
    final (
      Color? border,
      Color? fill,
      IconData icon,
      Color iconColor,
      String? semantic,
    ) = switch (state) {
      AnswerState.neutral when highlighted => (
        context.colors.primary,
        context.colors.primary.withValues(alpha: 0.08),
        Icons.radio_button_checked_rounded,
        context.colors.primary,
        null,
      ),
      AnswerState.neutral => (
        null,
        null,
        Icons.radio_button_unchecked_rounded,
        pg.border,
        null,
      ),
      AnswerState.correct => (
        pg.success,
        pg.success.withValues(alpha: 0.10),
        Icons.check_circle_rounded,
        pg.success,
        l.answerCorrect,
      ),
      AnswerState.wrong => (
        pg.errorText,
        pg.errorText.withValues(alpha: 0.08),
        Icons.cancel_rounded,
        pg.errorText,
        l.answerWrong,
      ),
    };
    return Semantics(
      label: semantic == null ? text : '$text. $semantic',
      button: onTap != null,
      selected: selected,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: PgSpace.sm),
        child: PgCard(
          onTap: onTap,
          color: fill,
          borderColor: border,
          padding: const EdgeInsets.symmetric(
            horizontal: PgSpace.md,
            vertical: PgSpace.md,
          ),
          child: Row(
            children: [
              Icon(icon, color: iconColor),
              const SizedBox(width: PgSpace.md),
              Expanded(child: Text(text, style: context.text.bodyLarge)),
            ],
          ),
        ),
      ),
    );
  }
}
