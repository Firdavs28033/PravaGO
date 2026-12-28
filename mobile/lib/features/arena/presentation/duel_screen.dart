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
import '../../../core/widgets/responsive.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../account/presentation/account_providers.dart';
import '../../exam/presentation/exam_screen.dart' show formatDuration;
import '../../practice/data/content_repository.dart';
import '../../practice/domain/content.dart';
import '../../practice/presentation/widgets/content_gate.dart';
import '../../practice/presentation/widgets/question_review_sheet.dart';
import '../../practice/presentation/widgets/question_visual.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/bot_duel.dart';
import '../domain/duel.dart';
import 'arena_providers.dart';
import 'bot_level_sheet.dart';
import 'duel_lobby_screen.dart';
import 'duel_runner.dart';

/// One duel from the search to the result.
class DuelScreen extends ConsumerStatefulWidget {
  const DuelScreen({super.key, this.duelId, this.bot});

  /// Null = look for a new opponent.
  final String? duelId;

  /// Play against this computer opponent instead.
  final DuelBotLevel? bot;

  @override
  ConsumerState<DuelScreen> createState() => _DuelScreenState();
}

class _DuelScreenState extends ConsumerState<DuelScreen>
    with WidgetsBindingObserver {
  DuelRunner? _runner;
  Timer? _second;
  late DuelBotLevel? _bot = widget.bot;
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_open(widget.duelId));
    // Clock and countdown on screen; the real clock is the server's.
    _second = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (_runner?.state?.playing ?? false) setState(() {});
    });
  }

  Future<void> _open(String? id) async {
    final content = await ref.read(contentStateProvider.future);
    final repo = await ref.read(contentRepositoryProvider.future);
    final bot = _bot;
    final session = bot != null
        ? null
        : await ref.read(authControllerProvider.future);
    if (!mounted) return;
    final manifest = content.manifest;
    if (bot == null && session == null) return context.go(Routes.duels);
    if (repo == null || manifest == null) return; // ContentGate explains
    final backend = bot == null
        ? ref.read(arenaApiProvider)
        : await _botDuel(bot, repo);
    if (!mounted) return;
    final runner = DuelRunner(
      api: backend,
      channel: manifest.channel,
      packVersion: manifest.packVersion,
      loadQuestions: repo.questionsByRevisionId,
      clock: ref.read(nowProvider),
    )..addListener(_onChange);
    _runner?.dispose();
    setState(() => _runner = runner);
    await runner.open(id);
  }

  Future<BotDuel> _botDuel(DuelBotLevel level, ContentRepository repo) async {
    final random = ref.read(botRandomProvider)();
    final clock = ref.read(nowProvider);
    final ids = await repo.categoryQuestionIds(
      ref.read(settingsControllerProvider).category ?? LicenceCategory.b,
    );
    final questions = await repo.questionsByQuestionId(
      (ids..shuffle(random)).take(BotDuel.questionCount).toList(),
    );
    return BotDuel(
      level: level,
      questions: questions,
      clock: clock,
      random: random,
    );
  }

  /// From an unsuccessful search to a computer opponent.
  Future<void> _switchToBot() async {
    final runner = _runner!;
    _picking = true;
    final level = await pickBotLevel(context);
    _picking = false;
    if (level == null || !mounted) return;
    // A real opponent turned up while the learner was choosing.
    if (runner.state?.status != DuelStatus.waiting) return;
    final matched = await runner.resign();
    if (matched || !mounted) return;
    _bot = level;
    await _open(null);
  }

  void _onChange() {
    if (!mounted) return;
    if (_picking && _runner?.state?.status != DuelStatus.waiting) {
      _picking = false;
      Navigator.of(context).pop();
    }
    if (_runner?.error == DuelFailure.signedOut) {
      unawaited(ref.read(authControllerProvider.notifier).markSignedOut());
      context.go(Routes.duels);
      return;
    }
    setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_runner?.refresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _second?.cancel();
    _runner?.dispose();
    super.dispose();
  }

  void _close() => context.canPop() ? context.pop() : context.go(Routes.duels);

  Future<void> _askClose() async {
    final runner = _runner;
    final s = runner?.state;
    if (s == null) return _close();
    if (s.status == DuelStatus.waiting) {
      await runner!.resign();
      if (!mounted) return;
      // Matched at the very last moment: stay in that duel's result.
      if (runner.state!.status != DuelStatus.waiting) return;
      return _close();
    }
    if (s.me.finished) return _close();
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.duelLeaveTitle),
        content: Text(
          s.bot != null
              ? l.duelLeaveBotBody
              : s.opponent == null
              ? l.duelLeaveAloneBody
              : l.duelLeaveBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancelAction),
          ),
          FilledButton(
            key: const ValueKey('duel-leave-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.duelLeaveConfirm),
          ),
        ],
      ),
    );
    if (!(ok ?? false) || !mounted) return;
    final left = await runner!.resign();
    if (!left && mounted) _close();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final runner = _runner;
    final s = runner?.state;
    return PopScope(
      canPop: s == null || s.me.finished,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_askClose());
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            key: const ValueKey('duel-close'),
            icon: const Icon(Icons.close_rounded),
            tooltip: l.duelLeaveConfirm,
            onPressed: _askClose,
          ),
          title: Text(l.duelTitle),
        ),
        body: ContentGate(
          child: Column(
            children: [
              if (runner?.reconnecting ?? false)
                ContentNotice(
                  icon: Icons.wifi_off_rounded,
                  color: context.pg.errorText,
                  text: l.duelReconnecting,
                ),
              Expanded(child: _body(runner, s)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(DuelRunner? runner, DuelState? s) {
    if (runner?.error case final error?) {
      return DuelErrorView(
        error: DuelException(error),
        onRetry: () =>
            unawaited(s == null ? _open(widget.duelId) : runner!.refresh()),
      );
    }
    if (runner == null || s == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (s.status == DuelStatus.waiting) {
      return _Searching(runner: runner, onBot: _switchToBot);
    }
    if (s.playing && runner.question != null) {
      return runner.startsIn > Duration.zero
          ? _Countdown(runner: runner)
          : _Play(runner: runner);
    }
    return _Outcome(
      runner: runner,
      onAgain: () => unawaited(_open(null)),
      onClose: _close,
    );
  }
}

class _Searching extends StatelessWidget {
  const _Searching({required this.runner, required this.onBot});

  /// By then a waiting opponent would normally have been found.
  static const _offerAfter = Duration(seconds: 12);

  final DuelRunner runner;
  final VoidCallback onBot;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = runner.state!;
    final offer = s.waited >= _offerAfter;
    final still = PgMotionScope.reducedOf(context);
    return Center(
      child: MaxWidth(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(PgSpace.xxl),
          children: [
            _Versus(state: s),
            const SizedBox(height: PgSpace.xxl),
            Semantics(
              liveRegion: true,
              child: Text(
                l.duelSearching,
                textAlign: TextAlign.center,
                style: context.text.titleLarge,
              ),
            ),
            const SizedBox(height: PgSpace.sm),
            Text(
              offer ? l.duelNobody : l.duelSearchingBody,
              textAlign: TextAlign.center,
              style: context.text.bodyMedium?.copyWith(
                color: context.pg.mutedText,
              ),
            ),
            const SizedBox(height: PgSpace.xl),
            if (offer) ...[
              FilledButton(
                key: const ValueKey('duel-play-now'),
                onPressed: runner.startAlone,
                child: Text(l.duelPlayNow),
              ),
              const SizedBox(height: PgSpace.sm),
              OutlinedButton.icon(
                key: const ValueKey('duel-search-bot'),
                onPressed: onBot,
                icon: const Icon(botIcon),
                label: Text(l.duelBotPlay),
              ),
            ] else if (!still)
              const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}

String opponentName(AppLocalizations l, DuelState s) {
  if (s.bot case final bot?) return botName(l, bot);
  final o = s.opponent;
  if (o == null) return l.duelOpponentUnknown;
  return o.nickname ?? l.duelOpponentDeleted;
}

/// The two players side by side.
class _Versus extends StatelessWidget {
  const _Versus({required this.state, this.onDark = false});

  final DuelState state;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fg = onDark ? PgColors.surface : context.colors.onSurface;
    Widget side(String name, int? rating, IconData icon) => Expanded(
      child: MergeSemantics(
        child: Column(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: onDark
                  ? PgColors.surface.withValues(alpha: 0.18)
                  : context.colors.primary.withValues(alpha: 0.14),
              child: Icon(
                icon,
                size: 32,
                color: onDark ? PgColors.surface : context.colors.primary,
              ),
            ),
            const SizedBox(height: PgSpace.sm),
            Text(
              name,
              textAlign: TextAlign.center,
              style: context.text.titleSmall?.copyWith(color: fg),
            ),
            if (rating != null)
              Text(
                '$rating',
                style: context.text.bodyMedium?.copyWith(color: fg),
              ),
          ],
        ),
      ),
    );
    final o = state.opponent;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        side(l.duelYou, state.me.rating, Icons.person_rounded),
        Padding(
          padding: const EdgeInsets.only(top: PgSpace.lg),
          child: Icon(Icons.bolt_rounded, size: 32, color: context.pg.accent),
        ),
        if (o == null)
          side(
            state.status == DuelStatus.waiting
                ? l.duelOpponent
                : l.duelOpponentUnknown,
            null,
            Icons.question_mark_rounded,
          )
        else
          side(
            opponentName(l, state),
            o.rating,
            state.bot == null ? Icons.person_rounded : botIcon,
          ),
      ],
    );
  }
}

class _Countdown extends StatelessWidget {
  const _Countdown({required this.runner});

  final DuelRunner runner;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final seconds = (runner.startsIn.inMilliseconds / 1000).ceil();
    return Center(
      child: MaxWidth(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(PgSpace.xxl),
          children: [
            _Versus(state: runner.state!),
            const SizedBox(height: PgSpace.xxl),
            Semantics(
              label: l.duelStartsIn(seconds),
              liveRegion: true,
              excludeSemantics: true,
              child: Text(
                '$seconds',
                textAlign: TextAlign.center,
                style: context.text.displayLarge?.copyWith(
                  color: context.colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Play extends ConsumerWidget {
  const _Play({required this.runner});

  final DuelRunner runner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = runner.question!;
    final selected = runner.selectedId;
    AnswerState stateOf(AnswerChoice c) {
      if (selected == null) return AnswerState.neutral;
      if (c.isCorrect) return AnswerState.correct;
      return c.id == selected ? AnswerState.wrong : AnswerState.neutral;
    }

    void answer(AnswerChoice c) {
      if (c.isCorrect && ref.read(settingsControllerProvider).haptics) {
        unawaited(HapticFeedback.lightImpact());
      }
      runner.answer(c.id);
    }

    return Column(
      children: [
        _ScoreBar(runner: runner),
        Expanded(
          child: MaxWidth(
            child: ListView(
              // A new question starts at the top.
              key: ValueKey(q.revisionId),
              padding: const EdgeInsets.all(PgSpace.screen),
              children: [
                PgCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      QuestionVisual(question: q, answered: false),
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
                            onTap: selected == null ? () => answer(c) : null,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ScoreBar extends StatelessWidget {
  const _ScoreBar({required this.runner});

  final DuelRunner runner;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = runner.state!;
    final o = s.opponent;
    final left = runner.remaining;
    final short = left < const Duration(seconds: 30);
    final time = formatDuration(left);

    Widget side({
      required String name,
      required int? answered,
      required int? correct,
      required CrossAxisAlignment align,
    }) => Expanded(
      child: Semantics(
        label: answered == null || correct == null
            ? name
            : l.duelScoreSemantics(name, answered, correct),
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: align,
          children: [
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelMedium,
            ),
            Text(
              correct == null ? '?' : '$correct',
              style: context.text.titleLarge,
            ),
            const SizedBox(height: PgSpace.xs),
            PgProgressBar(
              value: (answered ?? 0) / s.questionCount,
              height: PgSpace.xs,
            ),
          ],
        ),
      ),
    );

    return MaxWidth(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          PgSpace.screen,
          PgSpace.sm,
          PgSpace.screen,
          PgSpace.xs,
        ),
        child: Row(
          children: [
            side(
              name: l.duelYou,
              answered: s.me.answered,
              correct: s.me.correct,
              align: CrossAxisAlignment.start,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: PgSpace.lg),
              child: Semantics(
                label: l.duelTimeLeft(time),
                excludeSemantics: true,
                child: Column(
                  children: [
                    Text(
                      time,
                      key: const ValueKey('duel-clock'),
                      style: context.text.titleLarge?.copyWith(
                        color: short ? context.pg.errorText : null,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      l.quizProgress(s.position! + 1, s.questionCount),
                      style: context.text.bodySmall?.copyWith(
                        color: context.pg.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            side(
              name: opponentName(l, s),
              answered: o?.answered,
              correct: o?.correct,
              align: CrossAxisAlignment.end,
            ),
          ],
        ),
      ),
    );
  }
}

class _Outcome extends StatelessWidget {
  const _Outcome({
    required this.runner,
    required this.onAgain,
    required this.onClose,
  });

  final DuelRunner runner;
  final VoidCallback onAgain;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = runner.state!;
    final r = s.result;
    final o = s.opponent;
    final light = context.text.bodyMedium?.copyWith(color: PgColors.surface);
    final (title, note) = switch ((r, s.status)) {
      (final r?, _) => (
        switch (r.outcome) {
          DuelOutcome.win => l.duelWin,
          DuelOutcome.draw => l.duelDraw,
          DuelOutcome.loss => l.duelLoss,
        },
        switch (r) {
          _ when o?.resigned ?? false => l.duelOpponentResigned,
          DuelResult(rated: false, unratedReason: 'suspicious') =>
            l.duelNotRatedFast,
          DuelResult(rated: false) when s.bot != null => l.duelNotRatedBot,
          DuelResult(rated: false) => l.duelNotRated,
          _ => null,
        },
      ),
      (_, DuelStatus.expired) => (l.duelExpired, null),
      (_, DuelStatus.open) => (l.duelWaitOpen, l.duelWaitOpenBody),
      _ => (l.duelWaitLive, null),
    };
    return MaxWidth(
      child: ListView(
        padding: const EdgeInsets.all(PgSpace.screen),
        children: [
          PgCard(
            gradient: PgGradients.hero,
            borderColor: Colors.transparent,
            child: Column(
              children: [
                Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(
                    title,
                    key: const ValueKey('duel-outcome'),
                    textAlign: TextAlign.center,
                    style: context.text.headlineSmall?.copyWith(
                      color: PgColors.surface,
                    ),
                  ),
                ),
                const SizedBox(height: PgSpace.lg),
                _Versus(state: s, onDark: true),
                const SizedBox(height: PgSpace.md),
                Text(
                  '${s.me.correct ?? 0} : ${o?.correct ?? '?'}',
                  key: const ValueKey('duel-score'),
                  style: context.text.displaySmall?.copyWith(
                    color: PgColors.surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (o?.timeMs != null)
                  Text(
                    '${formatDuration(Duration(milliseconds: s.me.timeMs!))}'
                    ' : '
                    '${formatDuration(Duration(milliseconds: o!.timeMs!))}',
                    style: light,
                  ),
                if (r?.change case final change?) ...[
                  const SizedBox(height: PgSpace.md),
                  Text(
                    '${l.duelRatingChange(r!.ratingBefore!, r.ratingAfter!)}'
                    ' (${signed(change)})',
                    key: const ValueKey('duel-rating-change'),
                    textAlign: TextAlign.center,
                    style: context.text.titleMedium?.copyWith(
                      color: PgColors.surface,
                    ),
                  ),
                ],
                if (note != null) ...[
                  const SizedBox(height: PgSpace.md),
                  Text(note, textAlign: TextAlign.center, style: light),
                ],
              ],
            ),
          ),
          if (s.review.isNotEmpty) ...[
            const SizedBox(height: PgSpace.md),
            PgCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.duelReview, style: context.text.titleSmall),
                  const SizedBox(height: PgSpace.md),
                  Wrap(
                    spacing: PgSpace.sm,
                    runSpacing: PgSpace.sm,
                    children: [
                      for (final (i, item) in s.review.indexed)
                        _ReviewChip(
                          number: i + 1,
                          item: item,
                          question: runner.reviewed[item.revisionId],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: PgSpace.lg),
          FilledButton(
            key: const ValueKey('duel-again'),
            onPressed: onAgain,
            child: Text(l.duelAgain),
          ),
          const SizedBox(height: PgSpace.sm),
          OutlinedButton(
            key: const ValueKey('duel-done'),
            onPressed: onClose,
            child: Text(l.resultDone),
          ),
        ],
      ),
    );
  }
}

class _ReviewChip extends StatelessWidget {
  const _ReviewChip({
    required this.number,
    required this.item,
    required this.question,
  });

  final int number;
  final ReviewItem item;

  /// Null when a newer content pack no longer has the question.
  final PracticeQuestion? question;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (color, icon, label) = item.optionId == null
        ? (context.pg.mutedText, Icons.remove_rounded, l.examUnanswered)
        : item.isCorrect
        ? (context.pg.success, Icons.check_rounded, l.resultCorrect)
        : (context.pg.errorText, Icons.close_rounded, l.resultIncorrect);
    final q = question;
    return Semantics(
      label: '${l.examQuestionNavSemantics(number)}: $label',
      button: q != null,
      excludeSemantics: true,
      child: InkWell(
        onTap: q == null
            ? null
            : () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                useSafeArea: true,
                builder: (_) => QuestionReviewSheet(
                  question: q,
                  selectedId: item.optionId,
                  showPicture: true,
                ),
              ),
        borderRadius: BorderRadius.circular(PgRadius.md),
        child: Container(
          width: PgSize.touch,
          height: PgSize.touch,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(PgRadius.md),
            border: Border.all(color: color),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: color),
              Text('$number', style: context.text.labelLarge),
            ],
          ),
        ),
      ),
    );
  }
}
