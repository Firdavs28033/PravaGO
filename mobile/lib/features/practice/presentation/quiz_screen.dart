import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/content/content_providers.dart';
import '../../../core/widgets/answer_option.dart';
import '../../../core/widgets/motion.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/widgets/readiness_ring.dart';
import '../../../core/widgets/responsive.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/content.dart';
import 'practice_providers.dart';
import 'practice_session.dart';
import 'widgets/content_gate.dart';
import 'widgets/question_details.dart';
import 'widgets/question_visual.dart';

PracticeMode? practiceModeFromPath(String? value) => switch (value) {
  'topic' => PracticeMode.topic,
  'ticket' => PracticeMode.ticket,
  'mistakes' => PracticeMode.mistakes,
  'review' => PracticeMode.review,
  'smart' => PracticeMode.smart,
  'quick' => PracticeMode.quick,
  'repeated' => PracticeMode.repeated,
  'placement' => PracticeMode.placement,
  'marathon' => PracticeMode.marathon,
  'saved' => PracticeMode.saved,
  'search' => PracticeMode.search,
  _ => null,
};

/// Full-screen practice run (topic test, ticket or mistakes review) with
/// immediate feedback and the reviewed explanation after each answer.
class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({
    super.key,
    required this.mode,
    required this.sourceId,
    required this.title,
    this.limit,
  });

  final PracticeMode mode;
  final String sourceId;
  final String title;

  /// Number of questions of a short topic test; null = the whole topic.
  final int? limit;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  PracticeSession? _session;
  int _run = 0;

  PracticeSource get _source =>
      (mode: widget.mode, id: widget.sourceId, limit: widget.limit);

  PracticeSession _sessionFor(List<PracticeQuestion> questions) {
    return _session ??= PracticeSession(
      questions: questions,
      mode: widget.mode,
      sourceId: widget.mode == PracticeMode.mistakes ? '' : widget.sourceId,
      packVersion:
          ref.read(contentStateProvider).value?.manifest?.packVersion ?? 0,
      attempts: ref.read(attemptsRepositoryProvider),
      clock: ref.read(nowProvider),
    )..addListener(_onChange);
  }

  void _onChange() {
    if (_session?.finished ?? false) invalidateProgress(ref);
    setState(() {});
  }

  void _answer(String choiceId) {
    final s = _session!;
    if (s.answered) return;
    if (s.current.correct.id == choiceId &&
        ref.read(settingsControllerProvider).haptics) {
      unawaited(HapticFeedback.lightImpact());
    }
    unawaited(s.answer(choiceId));
  }

  void _restart() {
    _session?.removeListener(_onChange);
    _session?.dispose();
    _session = null;
    ref.invalidate(practiceQuestionsProvider(_source));
    setState(() => _run++);
  }

  @override
  void dispose() {
    _session?.removeListener(_onChange);
    _session?.dispose();
    super.dispose();
  }

  void _close() {
    invalidateProgress(ref);
    if (widget.mode == PracticeMode.placement) {
      // The starting test leads straight to building a personal plan.
      context.go(Routes.plan);
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.learn);
    }
  }

  /// Whether leaving now would abandon answers mid-run (they stay saved,
  /// but the run never reaches its result), so the learner is asked first.
  bool get _leaveNeedsConfirm {
    final s = _session;
    return s != null && !s.finished && s.answeredCount > 0;
  }

  Future<void> _askClose() async {
    if (!_leaveNeedsConfirm) return _close();
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.quizLeaveTitle),
        content: Text(l.quizLeaveBody),
        actions: [
          TextButton(
            key: const Key('quiz-leave-cancel'),
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancelAction),
          ),
          FilledButton(
            key: const Key('quiz-leave-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.quizLeaveConfirm),
          ),
        ],
      ),
    );
    if ((ok ?? false) && mounted) _close();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final questions = ref.watch(practiceQuestionsProvider(_source));
    final session = questions.hasValue && questions.value!.isNotEmpty
        ? _sessionFor(questions.value!)
        : null;
    return PopScope(
      canPop: !_leaveNeedsConfirm,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_askClose());
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            tooltip: l.quizClose,
            onPressed: _askClose,
          ),
          title: Text(
            widget.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            if (session != null && !session.finished) ...[
              SaveQuestionButton(questionId: session.current.questionId),
              Padding(
                // Clear of the dev-build corner banner.
                padding: const EdgeInsets.only(right: PgSpace.huge),
                child: Center(
                  child: Semantics(
                    label: l.quizProgressSemantics(
                      session.index + 1,
                      session.total,
                    ),
                    excludeSemantics: true,
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: PgTextScale.control,
                      child: Text(
                        l.quizProgress(session.index + 1, session.total),
                        style: context.text.labelLarge,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        body: ContentGate(
          child: switch (questions) {
            AsyncData(:final value) when value.isEmpty => EmptyState(
              icon: Icons.inbox_rounded,
              title: widget.title,
              body: l.quizEmpty,
            ),
            AsyncData() when session!.finished => _ResultView(
              key: ValueKey('result-$_run'),
              session: session,
              // A finished marathon leg continues from the marathon screen.
              onRetry: widget.mode == PracticeMode.marathon ? null : _restart,
              onDone: _close,
            ),
            AsyncData() => _QuestionView(
              key: ValueKey('q-$_run'),
              session: session!,
              onAnswer: _answer,
            ),
            AsyncError(:final error) => EmptyState(
              icon: Icons.error_outline_rounded,
              title: widget.title,
              body: '$error',
            ),
            _ => const Center(child: CircularProgressIndicator()),
          },
        ),
      ),
    );
  }
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({
    super.key,
    required this.session,
    required this.onAnswer,
  });

  final PracticeSession session;
  final ValueChanged<String> onAnswer;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final q = session.current;
    final selected = session.selectedId;
    final answered = session.answered;
    final correct = answered && selected == q.correct.id;
    final chosen = answered
        ? q.choices.firstWhere((c) => c.id == selected)
        : null;

    AnswerState stateOf(AnswerChoice c) {
      if (!answered) return AnswerState.neutral;
      if (c.isCorrect) return AnswerState.correct;
      if (c.id == selected) return AnswerState.wrong;
      return AnswerState.neutral;
    }

    return Column(
      children: [
        PgProgressBar(
          value: (session.index + (answered ? 1 : 0)) / session.total,
          height: 4,
        ),
        Expanded(
          child: MaxWidth(
            child: AnimatedSwitcher(
              duration: PgMotionScope.duration(context, PgMotion.component),
              child: ListView(
                key: ValueKey(session.index),
                padding: const EdgeInsets.all(PgSpace.screen),
                children: [
                  PgCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        QuestionVisual(question: q, answered: answered),
                        Text(q.stem, style: context.text.titleMedium),
                        const SizedBox(height: PgSpace.md),
                        for (final c in q.choices)
                          PgShake(
                            active: stateOf(c) == AnswerState.wrong,
                            child: AnswerOption(
                              key: ValueKey(c.id),
                              text: c.text,
                              state: stateOf(c),
                              selected: c.id == selected,
                              onTap: answered ? null : () => onAnswer(c.id),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (answered) ...[
                    const SizedBox(height: PgSpace.md),
                    _Feedback(
                      correct: correct,
                      question: q,
                      whyIncorrect: correct ? '' : chosen!.whyIncorrect,
                      others: [
                        for (final c in q.choices)
                          if (!c.isCorrect &&
                              c.id != selected &&
                              c.whyIncorrect.isNotEmpty)
                            c,
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: MaxWidth(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                PgSpace.screen,
                PgSpace.sm,
                PgSpace.screen,
                PgSpace.md,
              ),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: answered ? session.next : null,
                  child: Text(session.isLast ? l.quizFinish : l.quizNext),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({
    required this.correct,
    required this.question,
    required this.whyIncorrect,
    required this.others,
  });

  final bool correct;
  final PracticeQuestion question;
  final String whyIncorrect;

  /// Wrong options the learner did not pick; their explanations are folded.
  final List<AnswerChoice> others;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final color = correct ? context.pg.successText : context.pg.errorText;
    return Semantics(
      liveRegion: true,
      child: PgCard(
        color: (correct ? context.pg.success : context.pg.errorText).withValues(
          alpha: 0.08,
        ),
        borderColor: color,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  color: color,
                ),
                const SizedBox(width: PgSpace.sm),
                Text(
                  correct ? l.quizCorrect : l.quizIncorrect,
                  style: context.text.titleSmall?.copyWith(color: color),
                ),
              ],
            ),
            if (whyIncorrect.isNotEmpty) ...[
              const SizedBox(height: PgSpace.md),
              Text(l.quizWhyIncorrect, style: context.text.labelLarge),
              const SizedBox(height: PgSpace.xs),
              Text(whyIncorrect, style: context.text.bodyMedium),
            ],
            const SizedBox(height: PgSpace.md),
            Text(l.quizExplanation, style: context.text.labelLarge),
            const SizedBox(height: PgSpace.xs),
            Text(question.explanation, style: context.text.bodyMedium),
            if (others.isNotEmpty) ...[
              const SizedBox(height: PgSpace.sm),
              OtherOptions(options: others),
            ],
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const ValueKey('question-source'),
                onPressed: () => showQuestionSource(context, question),
                icon: const Icon(Icons.menu_book_rounded),
                label: Text(l.questionSourceAction),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({
    super.key,
    required this.session,
    required this.onRetry,
    required this.onDone,
  });

  final PracticeSession session;
  final VoidCallback? onRetry;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final total = session.total;
    final correct = session.correctCount;
    final ratio = total == 0 ? 0.0 : correct / total;
    return MaxWidth(
      child: ListView(
        padding: const EdgeInsets.all(PgSpace.screen),
        children: [
          PgCard(
            gradient: PgGradients.hero,
            child: Column(
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l.resultTitle,
                    style: context.text.titleLarge?.copyWith(
                      color: PgColors.surface,
                    ),
                  ),
                ),
                const SizedBox(height: PgSpace.lg),
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: PgColors.surface,
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(PgSpace.sm),
                    child: ReadinessRing(
                      value: ratio,
                      size: 128,
                      caption: l.resultScoreSemantics(correct, total),
                    ),
                  ),
                ),
                const SizedBox(height: PgSpace.lg),
                Text(
                  l.resultScore(correct, total),
                  style: context.text.headlineSmall?.copyWith(
                    color: PgColors.surface,
                  ),
                ),
                const SizedBox(height: PgSpace.xs),
                Text(
                  ratio >= 0.9 ? l.resultGreat : l.resultKeepGoing,
                  style: context.text.bodyMedium?.copyWith(
                    color: PgColors.surface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: PgSpace.md),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.check_circle_rounded,
                  color: context.pg.success,
                  label: l.resultCorrect,
                  value: correct,
                ),
              ),
              const SizedBox(width: PgSpace.md),
              Expanded(
                child: _StatTile(
                  icon: Icons.cancel_rounded,
                  color: context.pg.errorText,
                  label: l.resultIncorrect,
                  value: session.wrongCount,
                ),
              ),
            ],
          ),
          const SizedBox(height: PgSpace.xl),
          if (session.wrongCount > 0 && session.mode != PracticeMode.mistakes)
            Padding(
              padding: const EdgeInsets.only(bottom: PgSpace.sm),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: context.pg.success,
                ),
                onPressed: () => context.pushReplacement(Routes.mistakes),
                icon: const Icon(Icons.replay_rounded),
                label: Text(l.resultReviewMistakes),
              ),
            ),
          if (onRetry != null) ...[
            OutlinedButton(onPressed: onRetry, child: Text(l.resultRetry)),
            const SizedBox(height: PgSpace.sm),
          ],
          FilledButton(onPressed: onDone, child: Text(l.resultDone)),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) => PgCard(
    child: Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: PgSpace.sm),
        Expanded(child: Text(label, style: context.text.bodyMedium)),
        Text('$value', style: context.text.titleMedium),
      ],
    ),
  );
}
