import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../app/theme/tokens.dart';
import '../../../../core/widgets/badges.dart';
import '../../../../core/widgets/icon_chip.dart';
import '../../../../core/widgets/pg_card.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/ai_models.dart';
import '../ai_chat.dart';

String aiFailureText(AppLocalizations l, AiException e) => switch (e.failure) {
  AiFailure.network => l.errNetwork,
  AiFailure.rateLimited => l.errRateLimited,
  AiFailure.busy => l.aiBusy,
  AiFailure.signedOut => l.aiSignInBody,
  AiFailure.notFound || AiFailure.server => l.errServer,
};

/// The instructor's side of a turn: waiting, failed, or the answer in the
/// reference's "Javob / Tushuntirish / Asos" layout.
class AnswerBubble extends StatelessWidget {
  const AnswerBubble({
    super.key,
    required this.turn,
    required this.about,
    required this.onRetry,
    required this.onReport,
  });

  final AiTurn turn;

  /// Set for the opening explanation, to show option texts.
  final AiQuestionContext? about;
  final VoidCallback onRetry;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    final answer = turn.answer;
    final failure = turn.failure;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: IconChip(
            icon: Icons.smart_toy_rounded,
            color: context.colors.primary,
            size: 32,
          ),
        ),
        const SizedBox(width: PgSpace.sm),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: PgCard(
              child: answer != null
                  ? _Answer(
                      answer: answer,
                      about: about,
                      reported: turn.reported,
                      onReport: onReport,
                    )
                  : failure != null
                  ? _Failed(failure: failure, onRetry: onRetry)
                  : const _Thinking(),
            ),
          ),
        ),
      ],
    );
  }
}

class _Thinking extends StatelessWidget {
  const _Thinking();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const SizedBox.square(
        dimension: 18,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      const SizedBox(width: PgSpace.md),
      Expanded(
        child: Text(
          AppLocalizations.of(context).aiThinking,
          style: context.text.bodyMedium,
        ),
      ),
    ],
  );
}

class _Failed extends StatelessWidget {
  const _Failed({required this.failure, required this.onRetry});

  final AiFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          aiFailureText(l, AiException(failure)),
          style: context.text.bodyMedium?.copyWith(color: context.pg.errorText),
        ),
        if (failure != AiFailure.signedOut)
          TextButton.icon(
            key: const ValueKey('ai-retry'),
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l.aiRetry),
          ),
      ],
    );
  }
}

class _Answer extends StatelessWidget {
  const _Answer({
    required this.answer,
    required this.about,
    required this.reported,
    required this.onReport,
  });

  final AiAnswer answer;
  final AiQuestionContext? about;
  final bool reported;
  final VoidCallback onReport;

  String? _notice(AppLocalizations l) => switch (answer.fallback) {
    AiFallback.insufficientEvidence => l.aiFallbackInsufficient,
    AiFallback.aiUnavailable => l.aiFallbackUnavailable,
    AiFallback.quotaExceeded => l.aiFallbackQuota,
    AiFallback.offline => l.aiFallbackOffline,
    null => null,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final notice = _notice(l);
    final question = about?.question;
    final heading = question?.correct.text ?? answer.answer;
    final optionText = {
      for (final c in question?.choices ?? const []) c.id: c.text,
    };
    final reasons = [
      for (final r in answer.optionReasons)
        if (optionText[r.optionId] case final text?) (text, r.reason),
    ];
    // Quoted rules without an answer are search results, not a basis.
    final searchOnly = answer.source == AiSource.none;
    final children = [
      if (notice != null)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline_rounded,
              size: 20,
              color: context.pg.infoText,
            ),
            const SizedBox(width: PgSpace.sm),
            Expanded(
              child: Text(
                notice,
                key: const ValueKey('ai-notice'),
                style: context.text.bodyMedium,
              ),
            ),
          ],
        ),
      if (!searchOnly)
        Align(
          alignment: Alignment.centerLeft,
          child: ReviewBadge(reviewed: answer.source == AiSource.reviewed),
        ),
      if (heading.isNotEmpty) _Section(l.aiSectionAnswer, heading),
      if (answer.explanation.isNotEmpty)
        _Section(l.aiSectionExplanation, answer.explanation),
      if (reasons.isNotEmpty)
        _Section(
          about?.wrongChoice == null ? l.aiSectionOptions : l.quizWhyIncorrect,
          about?.wrongChoice == null
              ? [for (final (text, why) in reasons) '\n• $text: $why'].join()
              : reasons.first.$2,
        ),
      if (answer.summary.isNotEmpty)
        _Section(l.aiSectionSummary, answer.summary),
      if (answer.refs.isNotEmpty) ...[
        Text(
          searchOnly ? l.aiMatchingRules : '${l.aiSectionBasis}:',
          style: _label(context),
        ),
        for (final r in answer.refs) _RuleRef(r),
      ],
      if (answer.canReport)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const ValueKey('ai-report'),
            onPressed: reported ? null : onReport,
            style: TextButton.styleFrom(
              foregroundColor: context.pg.mutedText,
              textStyle: context.text.labelMedium,
              padding: EdgeInsets.zero,
            ),
            icon: Icon(
              reported ? Icons.check_rounded : Icons.flag_outlined,
              size: 18,
            ),
            label: Text(reported ? l.aiReported : l.aiReport),
          ),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const SizedBox(height: PgSpace.md),
          child,
        ],
      ],
    );
  }
}

TextStyle? _label(BuildContext context) => context.text.bodyMedium?.copyWith(
  color: context.colors.onSurface,
  fontWeight: FontWeight.w600,
);

class _Section extends StatelessWidget {
  const _Section(this.label, this.body);

  final String label;
  final String body;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(text: '$label: ', style: _label(context)),
        TextSpan(text: body),
      ],
    ),
    style: context.text.bodyMedium?.copyWith(color: context.colors.onSurface),
  );
}

/// Quoted clause, like the reference's sign card under "Asos".
class _RuleRef extends StatelessWidget {
  const _RuleRef(this.ref);

  final AiRuleRef ref;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: PgSpace.sm),
    padding: const EdgeInsets.all(PgSpace.md),
    decoration: BoxDecoration(
      border: Border.all(color: context.pg.border),
      borderRadius: BorderRadius.circular(PgRadius.md),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).aiRuleRef(ref.document, ref.clause),
          style: _label(context),
        ),
        if (ref.version.isNotEmpty)
          Text(ref.version, style: context.text.labelMedium),
        const SizedBox(height: PgSpace.xs),
        Text(ref.excerpt, style: context.text.bodyMedium),
      ],
    ),
  );
}
