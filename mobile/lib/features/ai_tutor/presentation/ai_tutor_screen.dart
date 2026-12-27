import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/icon_chip.dart';
import '../../../core/widgets/motion.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/responsive.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../account/presentation/account_providers.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/ai_models.dart';
import 'ai_chat.dart';
import 'ai_providers.dart';
import 'widgets/answer_bubble.dart';
import 'widgets/report_sheet.dart';

/// "AI instruktor" chat (design reference, second row, first screen).
/// Opened from Home, or from a question's feedback with [about].
class AiTutorScreen extends ConsumerStatefulWidget {
  const AiTutorScreen({super.key, this.about});

  final AiQuestionContext? about;

  @override
  ConsumerState<AiTutorScreen> createState() => _AiTutorScreenState();
}

class _AiTutorScreenState extends ConsumerState<AiTutorScreen> {
  final _input = TextEditingController();
  final _lastTurn = GlobalKey();
  AiChat? _chat;
  bool _signedIn = false;
  int _shown = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  Future<void> _open() async {
    final session = await ref.read(authControllerProvider.future);
    if (!mounted) return;
    final chat = AiChat(
      repository: ref.read(aiTutorRepositoryProvider),
      lang: apiLang(ref.read(settingsControllerProvider).language),
      about: widget.about,
      onSignedOut: _onSignedOut,
    )..addListener(_onChange);
    setState(() {
      _signedIn = session != null;
      _chat = chat;
    });
    if (_signedIn) unawaited(chat.loadQuota());
    if (widget.about != null) unawaited(chat.explain(signedIn: _signedIn));
  }

  void _onSignedOut() {
    if (!mounted) return;
    setState(() => _signedIn = false);
    unawaited(ref.read(authControllerProvider.notifier).markSignedOut());
  }

  void _onChange() {
    if (!mounted) return;
    setState(() {});
    final n = _chat!.turns.length;
    if (n == _shown) return;
    _shown = n;
    // Bring the new question to the top, so its answer is read from the
    // start and not from the end.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _lastTurn.currentContext;
      if (target == null || n == 1) return;
      unawaited(
        Scrollable.ensureVisible(
          target,
          duration: PgMotionScope.duration(context, PgMotion.component),
        ),
      );
    });
  }

  void _send() {
    final chat = _chat;
    if (chat == null || chat.busy || _input.text.trim().isEmpty) return;
    final text = _input.text;
    _input.clear();
    unawaited(chat.send(text));
  }

  Future<void> _report(AiTurn turn) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await showReportSheet(context);
    if (result == null) return;
    try {
      await _chat!.report(turn, result.reason, result.comment);
      messenger.showSnackBar(SnackBar(content: Text(l.aiReportDone)));
    } on AiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(aiFailureText(l, e))));
    }
  }

  @override
  void dispose() {
    _chat
      ?..removeListener(_onChange)
      ..dispose();
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final chat = _chat;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(Routes.home),
        ),
        title: Text(l.featureMentor),
      ),
      body: chat == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(PgSpace.screen),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: MaxWidth(child: _conversation(l, chat)),
                  ),
                ),
                if (_signedIn)
                  _InputBar(controller: _input, chat: chat, onSend: _send),
              ],
            ),
    );
  }

  Widget _conversation(AppLocalizations l, AiChat chat) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (widget.about case final about?)
        _QuestionCard(about: about)
      else
        const _Intro(),
      if (_signedIn && !chat.aiAvailable) ...[
        const SizedBox(height: PgSpace.md),
        _Notice(
          key: const ValueKey('ai-not-connected'),
          text: l.aiNotConnected,
        ),
      ],
      for (final (i, turn) in chat.turns.indexed) ...[
        const SizedBox(height: PgSpace.lg),
        _UserBubble(
          key: i == chat.turns.length - 1 ? _lastTurn : null,
          text:
              turn.text ??
              (widget.about!.wrongChoice == null
                  ? l.aiAskWhyCorrect
                  : l.aiAskWhyWrong),
        ),
        const SizedBox(height: PgSpace.md),
        AnswerBubble(
          turn: turn,
          about: turn.text == null ? widget.about : null,
          onRetry: () => chat.retry(turn),
          onReport: () => _report(turn),
        ),
      ],
      if (!_signedIn) ...[
        const SizedBox(height: PgSpace.lg),
        const _SignInCard(),
      ],
    ],
  );
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.about});

  final AiQuestionContext about;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PgCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.aiAboutQuestion, style: context.text.labelMedium),
          const SizedBox(height: PgSpace.xs),
          Text(
            about.question.stem,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleSmall,
          ),
        ],
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        const SizedBox(height: PgSpace.lg),
        IconChip(
          icon: Icons.smart_toy_rounded,
          color: context.colors.primary,
          size: 72,
        ),
        const SizedBox(height: PgSpace.lg),
        Semantics(
          header: true,
          child: Text(
            l.aiIntroTitle,
            textAlign: TextAlign.center,
            style: context.text.titleMedium,
          ),
        ),
        const SizedBox(height: PgSpace.sm),
        Text(
          l.aiIntroBody,
          textAlign: TextAlign.center,
          style: context.text.bodyMedium,
        ),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => PgCard(
    // Opaque, so the card's shadow does not show through.
    color: Color.alphaBlend(
      context.pg.info.withValues(alpha: 0.08),
      context.pg.card,
    ),
    borderColor: context.pg.infoText,
    padding: const EdgeInsets.all(PgSpace.md),
    child: Row(
      children: [
        Icon(Icons.info_outline_rounded, color: context.pg.infoText),
        const SizedBox(width: PgSpace.sm),
        Expanded(
          child: Text(
            text,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurface,
            ),
          ),
        ),
      ],
    ),
  );
}

class _UserBubble extends StatelessWidget {
  const _UserBubble({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: Padding(
      padding: const EdgeInsets.only(left: PgSpace.huge),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: PgColors.primary,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(PgRadius.lg),
            topRight: Radius.circular(PgRadius.lg),
            bottomLeft: Radius.circular(PgRadius.lg),
            bottomRight: Radius.circular(PgSpace.xs),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: PgSpace.lg,
            vertical: PgSpace.md,
          ),
          child: Text(
            text,
            style: context.text.bodyMedium?.copyWith(color: PgColors.surface),
          ),
        ),
      ),
    ),
  );
}

class _SignInCard extends StatelessWidget {
  const _SignInCard();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PgCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.aiSignInBody,
            textAlign: TextAlign.center,
            style: context.text.bodyMedium,
          ),
          const SizedBox(height: PgSpace.md),
          FilledButton(
            key: const ValueKey('ai-sign-in'),
            onPressed: () => context.push(Routes.signIn),
            child: Text(l.signInTitle),
          ),
        ],
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.controller,
    required this.chat,
    required this.onSend,
  });

  final TextEditingController controller;
  final AiChat chat;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final quota = chat.quota;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(PgRadius.xl),
      borderSide: BorderSide(color: context.pg.border),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.pg.card,
        border: Border(top: BorderSide(color: context.pg.border)),
      ),
      child: SafeArea(
        top: false,
        child: MaxWidth(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              PgSpace.screen,
              PgSpace.md,
              PgSpace.sm,
              PgSpace.sm,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        key: const ValueKey('ai-input'),
                        controller: controller,
                        minLines: 1,
                        maxLines: 4,
                        maxLength: AiChat.maxMessageLength,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => onSend(),
                        style: context.text.bodyLarge,
                        decoration: InputDecoration(
                          hintText: l.aiInputHint,
                          hintStyle: context.text.bodyLarge?.copyWith(
                            color: context.pg.mutedText,
                          ),
                          counterText: '',
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: PgSpace.lg,
                            vertical: PgSpace.md,
                          ),
                          enabledBorder: border,
                          border: border,
                        ),
                      ),
                    ),
                    const SizedBox(width: PgSpace.xs),
                    IconButton.filled(
                      key: const ValueKey('ai-send'),
                      tooltip: l.aiSend,
                      constraints: const BoxConstraints.tightFor(
                        width: PgSize.touch,
                        height: PgSize.touch,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: PgColors.primary,
                        foregroundColor: PgColors.surface,
                      ),
                      onPressed: chat.busy ? null : onSend,
                      icon: const Icon(Icons.send_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: PgSpace.xs),
                if (quota != null && chat.aiAvailable)
                  Text(
                    l.aiQuota(quota.remaining, quota.limit),
                    key: const ValueKey('ai-quota'),
                    style: context.text.labelMedium,
                  ),
                Text(
                  l.aiPrivacyNote,
                  style: context.text.bodySmall?.copyWith(
                    color: context.pg.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
