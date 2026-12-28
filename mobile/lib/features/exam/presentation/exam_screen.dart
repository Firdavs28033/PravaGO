import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../app/providers.dart';
import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/content/content_providers.dart';
import '../../../core/widgets/answer_option.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/readiness_ring.dart';
import '../../../core/widgets/responsive.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../practice/data/attempts_repository.dart';
import '../../practice/domain/content.dart';
import '../../practice/presentation/practice_providers.dart';
import '../../practice/presentation/widgets/content_gate.dart';
import '../../practice/presentation/widgets/question_image.dart';
import '../../practice/presentation/widgets/question_visual.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/exam_history_repository.dart';
import '../domain/exam_session.dart';
import 'exam_providers.dart';

/// Seed for drawing exam questions; tests override it for stable goldens.
final examRandomProvider = Provider<Random Function()>((ref) => Random.new);

String formatDuration(Duration d) {
  final m = d.inMinutes;
  final s = d.inSeconds % 60;
  return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}

/// Why the exam ended before the learner submitted it, or null.
String? examEndNote(AppLocalizations l, ExamEndReason reason, int incorrect) =>
    switch (reason) {
      ExamEndReason.submitted => null,
      ExamEndReason.timeUp => l.examTimeUp,
      ExamEndReason.mistakeLimit => l.examStoppedByMistakes(incorrect),
    };

/// Full-screen exam simulation driven by the category's ExamConfig.
class ExamScreen extends ConsumerStatefulWidget {
  const ExamScreen({super.key, required this.confirmAnswers});

  final bool confirmAnswers;

  @override
  ConsumerState<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends ConsumerState<ExamScreen>
    with WidgetsBindingObserver {
  ExamSession? _session;
  Timer? _timer;
  bool _saved = false;
  bool _notEnough = false;
  bool _noConfig = false;
  int _run = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_start());
  }

  Future<void> _start() async {
    final config = await ref.read(examConfigProvider.future);
    final repo = await ref.read(contentRepositoryProvider.future);
    if (!mounted || repo == null) return;
    if (config == null) {
      // No approved config for this category: never borrow another one's.
      setState(() => _noConfig = true);
      return;
    }
    final questions = await repo.examQuestions(
      ref.read(settingsControllerProvider).category ?? LicenceCategory.b,
      config.questionCount,
      random: ref.read(examRandomProvider)(),
      blueprint: config.blueprint,
    );
    if (!mounted) return;
    if (questions.length < config.questionCount) {
      setState(() => _notEnough = true);
      return;
    }
    final session = ExamSession(
      config: config,
      questions: questions,
      confirmAnswers: widget.confirmAnswers,
      clock: ref.read(nowProvider),
    )..addListener(_onChange);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => session.tick());
    setState(() => _session = session);
  }

  void _onChange() {
    final s = _session!;
    if (s.finished) {
      _timer?.cancel();
      if (!_saved) {
        _saved = true;
        unawaited(_save(s));
      }
    }
    setState(() {});
  }

  Future<void> _save(ExamSession s) async {
    final r = s.result!;
    final id = const Uuid().v7();
    final packVersion =
        ref.read(contentStateProvider).value?.manifest?.packVersion ?? 0;
    final attempts = ref.read(attemptsRepositoryProvider);
    for (var i = 0; i < s.questions.length; i++) {
      final o = r.perQuestion[i];
      if (o.selectedId == null) continue;
      await attempts.record(
        AttemptRecord(
          clientEventId: const Uuid().v7(),
          sessionId: id,
          mode: PracticeMode.exam,
          sourceId: r.config.id,
          questionId: o.question.questionId,
          revisionId: o.question.revisionId,
          topicId: o.question.topicId,
          selectedOptionId: o.selectedId!,
          isCorrect: o.outcome == Outcome.correct,
          packVersion: packVersion,
          responseMs: o.timeSpent.inMilliseconds,
          answeredAt: (s.answeredAtOf(i) ?? s.startedAt).toUtc(),
        ),
      );
    }
    await ref
        .read(examHistoryRepositoryProvider)
        .save(
          ExamRecord(
            id: id,
            configCode: r.config.code,
            configVersion: r.config.version,
            licenseCategory: r.config.licenseCategory,
            packVersion: packVersion,
            questionCount: r.total,
            minCorrect: r.config.minCorrect,
            correct: r.correct,
            incorrect: r.incorrect,
            unanswered: r.unanswered,
            passed: r.passed,
            endReason: r.reason,
            elapsed: r.elapsed,
            startedAt: s.startedAt.toUtc(),
            finishedAt: s.startedAt.add(r.elapsed).toUtc(),
          ),
        );
    if (mounted) invalidateProgress(ref);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The deadline is wall-clock based; re-check it when the app returns.
    if (state == AppLifecycleState.resumed) _session?.tick();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _session?.removeListener(_onChange);
    _session?.dispose();
    super.dispose();
  }

  void _restart() {
    _timer?.cancel();
    _session?.removeListener(_onChange);
    _session?.dispose();
    setState(() {
      _session = null;
      _saved = false;
      _run++;
    });
    unawaited(_start());
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.learn);
    }
  }

  Future<void> _askFinish() async {
    final s = _session;
    if (s == null || s.finished) return _leave();
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.examFinishTitle),
        content: Text(l.examFinishBody(s.questions.length - s.answeredCount)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.continueAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.examFinishConfirm),
          ),
        ],
      ),
    );
    if (ok ?? false) s.submit();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = _session;
    final finished = s?.finished ?? false;
    return PopScope(
      canPop: s == null || finished,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_askFinish());
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            // After the exam ends this button only closes the screen.
            tooltip: finished || s == null ? l.closeAction : l.examFinish,
            onPressed: finished || s == null ? _leave : _askFinish,
          ),
          title: Text(
            l.examScreenTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            if (s != null && !finished) _TimerChip(remaining: s.remaining),
            const SizedBox(width: PgSpace.huge),
          ],
        ),
        body: ContentGate(
          child: _noConfig
              ? EmptyState(
                  icon: Icons.gpp_maybe_rounded,
                  title: l.examNoConfigTitle,
                  body: l.examNoConfigBody,
                )
              : _notEnough
              ? EmptyState(
                  icon: Icons.inbox_rounded,
                  title: l.examNotEnoughQuestions,
                  body: l.examNoConfigBody,
                )
              : s == null
              ? const Center(child: CircularProgressIndicator())
              : finished
              ? _ExamResultView(
                  key: ValueKey('r$_run'),
                  result: s.result!,
                  onRetry: _restart,
                  onDone: _leave,
                )
              : _ExamQuestionView(
                  key: ValueKey('q$_run'),
                  session: s,
                  onFinish: _askFinish,
                ),
        ),
      ),
    );
  }
}

class _TimerChip extends StatelessWidget {
  const _TimerChip({required this.remaining});

  final Duration remaining;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final low = remaining.inSeconds <= 60;
    final color = low ? context.pg.errorText : context.colors.primary;
    return Semantics(
      label: l.examTimeLeftSemantics(
        remaining.inMinutes,
        remaining.inSeconds % 60,
      ),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: PgSpace.md,
          vertical: PgSpace.xs,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(PgRadius.full),
        ),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: PgTextScale.control,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.timer_outlined, size: 18, color: color),
              const SizedBox(width: PgSpace.xs),
              Text(
                formatDuration(remaining),
                style: context.text.labelLarge?.copyWith(
                  color: color,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExamQuestionView extends StatelessWidget {
  const _ExamQuestionView({
    super.key,
    required this.session,
    required this.onFinish,
  });

  final ExamSession session;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    // Leaves room for whole words in the bottom buttons on 320 dp phones.
    const tight = EdgeInsets.symmetric(horizontal: PgSpace.sm);
    final l = AppLocalizations.of(context);
    final s = session;
    final q = s.current;
    final answered = s.isAnswered(s.index);
    final chosen = s.answerAt(s.index) ?? s.pendingId;
    final next = s.nextUnanswered();
    return Column(
      children: [
        SizedBox(
          height: 56,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: PgSpace.screen,
              vertical: PgSpace.sm,
            ),
            itemCount: s.questions.length,
            separatorBuilder: (_, _) => const SizedBox(width: PgSpace.xs),
            itemBuilder: (context, i) => _NavChip(
              number: i + 1,
              current: i == s.index,
              answered: s.isAnswered(i),
              onTap: s.config.freeAnswerOrder ? () => s.goTo(i) : null,
            ),
          ),
        ),
        Expanded(
          child: MaxWidth(
            child: ListView(
              key: ValueKey(s.index),
              padding: const EdgeInsets.fromLTRB(
                PgSpace.screen,
                PgSpace.xs,
                PgSpace.screen,
                PgSpace.screen,
              ),
              children: [
                PgCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (q.media case final media?) ...[
                        QuestionImage(media: media),
                        const SizedBox(height: PgSpace.md),
                      ],
                      Text(q.stem, style: context.text.titleMedium),
                      const SizedBox(height: PgSpace.md),
                      for (final c in q.choices)
                        AnswerOption(
                          key: ValueKey(c.id),
                          text: c.text,
                          // No right/wrong feedback during the exam.
                          state: AnswerState.neutral,
                          selected: c.id == chosen,
                          highlighted: c.id == chosen,
                          onTap: answered ? null : () => s.select(c.id),
                        ),
                    ],
                  ),
                ),
              ],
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
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: PgTextScale.compact,
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(padding: tight),
                        onPressed: onFinish,
                        child: Text(
                          l.examFinishConfirm,
                          maxLines: 2,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    const SizedBox(width: PgSpace.sm),
                    Expanded(
                      flex: 3,
                      child: s.confirmAnswers && !answered
                          ? FilledButton(
                              style: FilledButton.styleFrom(padding: tight),
                              onPressed: s.pendingId == null ? null : s.confirm,
                              child: Text(
                                l.examConfirm,
                                maxLines: 2,
                                textAlign: TextAlign.center,
                              ),
                            )
                          : FilledButton(
                              style: FilledButton.styleFrom(padding: tight),
                              onPressed: next == null
                                  ? onFinish
                                  : () => s.goTo(next),
                              // Two lines rather than a cut label on large
                              // font sizes.
                              child: Text(
                                next == null
                                    ? l.examFinish
                                    : l.examNextUnanswered,
                                maxLines: 2,
                                textAlign: TextAlign.center,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NavChip extends StatelessWidget {
  const _NavChip({
    required this.number,
    required this.current,
    required this.answered,
    this.onTap,
  });

  final int number;
  final bool current;
  final bool answered;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final primary = context.colors.primary;
    return Semantics(
      label: answered
          ? l.examQuestionNavAnswered(number)
          : l.examQuestionNavSemantics(number),
      selected: current,
      button: onTap != null,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(PgRadius.md),
        child: Container(
          width: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: answered ? primary : context.pg.card,
            borderRadius: BorderRadius.circular(PgRadius.md),
            border: Border.all(
              // Accent ring marks the current question, answered or not.
              color: current ? context.pg.accent : context.pg.border,
              width: current ? 2.5 : 1,
            ),
          ),
          child: Text(
            '$number',
            style: context.text.labelLarge?.copyWith(
              color: answered ? PgColors.surface : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _ExamResultView extends StatelessWidget {
  const _ExamResultView({
    super.key,
    required this.result,
    required this.onRetry,
    required this.onDone,
  });

  final ExamResult result;
  final VoidCallback onRetry;
  final VoidCallback onDone;

  Future<void> _review(BuildContext context, QuestionOutcome o) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (context) => _ReviewSheet(outcome: o),
      );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final r = result;
    return MaxWidth(
      child: ListView(
        padding: const EdgeInsets.all(PgSpace.screen),
        children: [
          PgCard(
            gradient: r.passed ? PgGradients.success : PgGradients.hero,
            child: Column(
              children: [
                Icon(
                  r.passed ? Icons.emoji_events_rounded : Icons.replay_rounded,
                  color: PgColors.surface,
                  size: 40,
                ),
                const SizedBox(height: PgSpace.sm),
                Semantics(
                  header: true,
                  child: Text(
                    r.passed ? l.examPassed : l.examFailed,
                    style: context.text.titleLarge?.copyWith(
                      color: PgColors.surface,
                    ),
                  ),
                ),
                if (examEndNote(l, r.reason, r.incorrect) case final note?) ...[
                  const SizedBox(height: PgSpace.xs),
                  Text(
                    note,
                    textAlign: TextAlign.center,
                    style: context.text.bodyMedium?.copyWith(
                      color: PgColors.surface,
                    ),
                  ),
                ],
                const SizedBox(height: PgSpace.lg),
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: PgColors.surface,
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(PgSpace.sm),
                    child: ReadinessRing(value: r.correct / r.total, size: 120),
                  ),
                ),
                const SizedBox(height: PgSpace.md),
                Text(
                  l.examResultLine(r.correct, r.total, r.config.minCorrect),
                  style: context.text.titleMedium?.copyWith(
                    color: PgColors.surface,
                  ),
                ),
                const SizedBox(height: PgSpace.xs),
                Text(
                  l.examTimeUsed(formatDuration(r.elapsed)),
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
              for (final (icon, color, label, n) in [
                (
                  Icons.check_circle_rounded,
                  context.pg.success,
                  l.resultCorrect,
                  r.correct,
                ),
                (
                  Icons.cancel_rounded,
                  context.pg.errorText,
                  l.resultIncorrect,
                  r.incorrect,
                ),
                (
                  Icons.help_outline_rounded,
                  context.pg.mutedText,
                  l.examUnanswered,
                  r.unanswered,
                ),
              ]) ...[
                Expanded(
                  child: PgCard(
                    padding: const EdgeInsets.all(PgSpace.md),
                    child: Column(
                      children: [
                        Icon(icon, color: color),
                        const SizedBox(height: PgSpace.xs),
                        Text('$n', style: context.text.titleMedium),
                        Text(
                          label,
                          style: context.text.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
                if (label != l.examUnanswered)
                  const SizedBox(width: PgSpace.sm),
              ],
            ],
          ),
          const SizedBox(height: PgSpace.md),
          PgCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.examPerQuestion, style: context.text.titleSmall),
                const SizedBox(height: PgSpace.md),
                Wrap(
                  spacing: PgSpace.sm,
                  runSpacing: PgSpace.sm,
                  children: [
                    for (final (i, o) in r.perQuestion.indexed)
                      _OutcomeChip(
                        number: i + 1,
                        outcome: o,
                        onTap: () => _review(context, o),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (r.incorrect > 0) ...[
            SectionHeader(l.examWrongTitle),
            for (final (i, o) in r.perQuestion.indexed)
              if (o.outcome == Outcome.incorrect)
                _WrongQuestion(
                  number: i + 1,
                  outcome: o,
                  onTap: () => _review(context, o),
                ),
          ],
          const SizedBox(height: PgSpace.md),
          Text(
            l.examSimulationNote,
            textAlign: TextAlign.center,
            style: context.text.bodySmall?.copyWith(
              color: context.pg.mutedText,
            ),
          ),
          const SizedBox(height: PgSpace.lg),
          OutlinedButton(onPressed: onRetry, child: Text(l.resultRetry)),
          const SizedBox(height: PgSpace.sm),
          FilledButton(onPressed: onDone, child: Text(l.resultDone)),
        ],
      ),
    );
  }
}

/// One wrong question on the result screen; opens its answer review.
class _WrongQuestion extends StatelessWidget {
  const _WrongQuestion({
    required this.number,
    required this.outcome,
    required this.onTap,
  });

  final int number;
  final QuestionOutcome outcome;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: PgSpace.sm),
    child: PgCard(
      key: ValueKey('exam-wrong-$number'),
      padding: const EdgeInsets.all(PgSpace.md),
      onTap: onTap,
      child: Row(
        children: [
          Icon(Icons.cancel_rounded, color: context.pg.errorText, size: 20),
          const SizedBox(width: PgSpace.sm),
          Expanded(
            child: Text(
              '$number. ${outcome.question.stem}',
              style: context.text.bodyMedium,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: PgSpace.sm),
          Icon(Icons.chevron_right_rounded, color: context.pg.mutedText),
        ],
      ),
    ),
  );
}

class _OutcomeChip extends StatelessWidget {
  const _OutcomeChip({
    required this.number,
    required this.outcome,
    required this.onTap,
  });

  final int number;
  final QuestionOutcome outcome;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (color, icon, label) = switch (outcome.outcome) {
      Outcome.correct => (
        context.pg.success,
        Icons.check_rounded,
        l.resultCorrect,
      ),
      Outcome.incorrect => (
        context.pg.errorText,
        Icons.close_rounded,
        l.resultIncorrect,
      ),
      Outcome.unanswered => (
        context.pg.mutedText,
        Icons.remove_rounded,
        l.examUnanswered,
      ),
    };
    return Semantics(
      label:
          '${l.examQuestionNavSemantics(number)}: $label, '
          '${formatDuration(outcome.timeSpent)}',
      button: true,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(PgRadius.md),
        child: Container(
          constraints: const BoxConstraints(minWidth: 56),
          padding: const EdgeInsets.symmetric(vertical: PgSpace.xs),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(PgRadius.md),
            border: Border.all(color: color),
          ),
          child: Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 14, color: color),
                  Text('$number', style: context.text.labelLarge),
                ],
              ),
              Text(
                formatDuration(outcome.timeSpent),
                style: context.text.labelSmall?.copyWith(
                  color: context.pg.mutedText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewSheet extends StatelessWidget {
  const _ReviewSheet({required this.outcome});

  final QuestionOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final q = outcome.question;
    AnswerState stateOf(AnswerChoice c) {
      if (c.isCorrect) return AnswerState.correct;
      if (c.id == outcome.selectedId) return AnswerState.wrong;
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
            // Nothing is animated during the exam itself, only in this review.
            if (q.animation != null)
              QuestionVisual(question: q, answered: true),
            Text(q.stem, style: context.text.titleMedium),
            const SizedBox(height: PgSpace.md),
            for (final c in q.choices)
              AnswerOption(
                text: c.text,
                state: stateOf(c),
                selected: c.id == outcome.selectedId,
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
