import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/keyword_card.dart';

/// A full keyword card: topic, large key, meaning, memory hook and the rule
/// it is based on. [lang] is the `AppLanguage.code` to show.
class KeywordCardView extends StatelessWidget {
  const KeywordCardView({
    super.key,
    required this.card,
    required this.lang,
    this.known = false,
  });

  final KeywordCard card;
  final String lang;
  final bool known;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PgCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(card.title[lang]!, style: context.text.bodyMedium),
              ),
              if (known) ...[
                const SizedBox(width: PgSpace.sm),
                Icon(
                  Icons.check_circle_rounded,
                  size: PgSpace.xl,
                  color: context.pg.success,
                  semanticLabel: l.keywordsKnown,
                ),
              ],
            ],
          ),
          const SizedBox(height: PgSpace.xs),
          Text(
            card.keyText[lang]!,
            style: context.text.titleLarge?.copyWith(
              color: context.colors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: PgSpace.sm),
          Text(card.body[lang]!, style: context.text.bodyLarge),
          const SizedBox(height: PgSpace.md),
          _Hook(text: card.hook[lang]!),
          const SizedBox(height: PgSpace.sm),
          Text(
            [
              if (card.clauses.isNotEmpty)
                l.keywordsClause(card.clauses.join(', ')),
              if (card.annexes.isNotEmpty)
                l.keywordsAnnex(card.annexes.join(', ')),
            ].join(' · '),
            style: context.text.bodySmall?.copyWith(
              color: context.pg.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}

class _Hook extends StatelessWidget {
  const _Hook({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(PgSpace.md),
    decoration: BoxDecoration(
      color: context.pg.accent.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(PgRadius.md),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Icon(
            Icons.lightbulb_rounded,
            size: PgSpace.xl,
            color: context.pg.accent,
          ),
        ),
        const SizedBox(width: PgSpace.sm),
        Expanded(child: Text(text, style: context.text.titleSmall)),
      ],
    ),
  );
}
