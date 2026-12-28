import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/icon_chip.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/responsive.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../account/presentation/account_providers.dart';
import '../../practice/presentation/widgets/content_gate.dart';
import '../domain/duel.dart';
import 'arena_providers.dart';
import 'bot_level_sheet.dart';

/// Rating, record and recent duels; the way into a new duel.
class DuelLobbyScreen extends ConsumerWidget {
  const DuelLobbyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final session = ref.watch(authControllerProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.duelTitle)),
      body: ContentGate(
        child: switch (session) {
          AsyncData(value: null) => EmptyState(
            icon: Icons.sports_kabaddi_rounded,
            title: l.duelSignInTitle,
            body: l.duelSignInBody,
            action: Column(
              children: [
                FilledButton(
                  key: const ValueKey('duel-sign-in'),
                  onPressed: () => context.go(Routes.signIn),
                  child: Text(l.accountSignIn),
                ),
                const SizedBox(height: PgSpace.sm),
                const PlayBotButton(),
              ],
            ),
          ),
          AsyncData() => const _Lobby(),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

/// Offers a computer opponent; needs neither an account nor a connection.
class PlayBotButton extends StatelessWidget {
  const PlayBotButton({super.key});

  Future<void> _play(BuildContext context) async {
    final level = await pickBotLevel(context);
    if (level == null || !context.mounted) return;
    await context.push(Routes.botDuel(level.name));
  }

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    key: const ValueKey('duel-bot'),
    onPressed: () => _play(context),
    icon: const Icon(botIcon),
    label: Text(AppLocalizations.of(context).duelBotPlay),
  );
}

class DuelErrorView extends StatelessWidget {
  const DuelErrorView({
    super.key,
    required this.error,
    required this.onRetry,
    this.offerBot = false,
  });

  final Object error;
  final VoidCallback onRetry;
  final bool offerBot;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return EmptyState(
      icon: Icons.cloud_off_rounded,
      title: l.duelTitle,
      body: duelFailureText(l, error),
      action: Column(
        children: [
          FilledButton.tonal(
            key: const ValueKey('duel-retry'),
            onPressed: onRetry,
            child: Text(l.duelRetry),
          ),
          if (offerBot) ...[
            const SizedBox(height: PgSpace.sm),
            const PlayBotButton(),
          ],
        ],
      ),
    );
  }
}

class _Lobby extends ConsumerWidget {
  const _Lobby();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    void reload() => ref
      ..invalidate(duelLobbyProvider)
      ..invalidate(duelHistoryProvider);
    Future<void> open([String? id]) async {
      await context.push(Routes.duel(id));
      if (context.mounted) reload();
    }

    return switch (ref.watch(duelLobbyProvider)) {
      AsyncValue(:final value?) => MaxWidth(
        child: ListView(
          padding: const EdgeInsets.all(PgSpace.screen),
          children: [
            _RatingCard(lobby: value),
            const SizedBox(height: PgSpace.lg),
            FilledButton.icon(
              key: const ValueKey('duel-start'),
              onPressed: () => open(value.currentDuel),
              icon: const Icon(Icons.sports_kabaddi_rounded),
              label: Text(
                value.currentDuel == null ? l.duelStart : l.duelContinue,
              ),
            ),
            const SizedBox(height: PgSpace.sm),
            const PlayBotButton(),
            const SizedBox(height: PgSpace.sm),
            OutlinedButton.icon(
              key: const ValueKey('duel-leaderboard'),
              onPressed: () => context.go(Routes.duelLeaderboard),
              icon: const Icon(Icons.leaderboard_rounded),
              label: Text(l.duelLeaderboard),
            ),
            const SizedBox(height: PgSpace.md),
            Text(
              l.duelRules,
              textAlign: TextAlign.center,
              style: context.text.bodySmall?.copyWith(
                color: context.pg.mutedText,
              ),
            ),
            SectionHeader(l.duelHistory),
            switch (ref.watch(duelHistoryProvider)) {
              AsyncValue(:final value?) when value.isEmpty => Text(
                l.duelHistoryEmpty,
                style: context.text.bodyMedium?.copyWith(
                  color: context.pg.mutedText,
                ),
              ),
              AsyncValue(:final value?) => Column(
                children: [
                  for (final d in value) ...[
                    _HistoryRow(duel: d, onTap: () => open(d.id)),
                    const SizedBox(height: PgSpace.sm),
                  ],
                ],
              ),
              AsyncError(:final error) => Text(duelFailureText(l, error)),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ],
        ),
      ),
      AsyncError(:final error) => DuelErrorView(
        error: error,
        onRetry: reload,
        offerBot: true,
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

class _RatingCard extends ConsumerStatefulWidget {
  const _RatingCard({required this.lobby});

  final Lobby lobby;

  @override
  ConsumerState<_RatingCard> createState() => _RatingCardState();
}

class _RatingCardState extends ConsumerState<_RatingCard> {
  bool _changing = false;

  Future<void> _changeNickname() async {
    setState(() => _changing = true);
    try {
      await ref.read(arenaApiProvider).changeNickname();
      ref.invalidate(duelLobbyProvider);
    } on DuelException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(duelFailureText(AppLocalizations.of(context), e)),
        ),
      );
    } finally {
      if (mounted) setState(() => _changing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lobby = widget.lobby;
    final soft = context.text.bodySmall?.copyWith(
      color: PgColors.surface.withValues(alpha: 0.88),
    );
    return PgCard(
      gradient: PgGradients.hero,
      borderColor: Colors.transparent,
      child: Column(
        children: [
          Row(
            children: [
              // Keeps the name centred opposite the button.
              const SizedBox(width: PgSize.touch),
              Expanded(
                child: Text(
                  lobby.nickname,
                  key: const ValueKey('duel-nickname'),
                  textAlign: TextAlign.center,
                  style: context.text.titleMedium?.copyWith(
                    color: PgColors.surface,
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey('duel-change-nickname'),
                onPressed: _changing ? null : _changeNickname,
                tooltip: l.duelChangeNickname,
                color: PgColors.surface,
                icon: const Icon(Icons.casino_rounded),
              ),
            ],
          ),
          Text(
            '${lobby.rating}',
            key: const ValueKey('duel-rating'),
            style: context.text.displaySmall?.copyWith(
              color: PgColors.surface,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            lobby.rank == null
                ? l.duelRating
                : '${l.duelRating} · ${l.duelRank(lobby.rank!)}',
            style: soft,
          ),
          const SizedBox(height: PgSpace.lg),
          Row(
            children: [
              for (final (label, n) in [
                (l.duelWins, lobby.wins),
                (l.duelDraws, lobby.draws),
                (l.duelLosses, lobby.losses),
              ])
                Expanded(
                  child: MergeSemantics(
                    child: Column(
                      children: [
                        Text(
                          '$n',
                          style: context.text.titleLarge?.copyWith(
                            color: PgColors.surface,
                          ),
                        ),
                        Text(label, textAlign: TextAlign.center, style: soft),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          if (lobby.provisional) ...[
            const SizedBox(height: PgSpace.md),
            Text(l.duelProvisional, textAlign: TextAlign.center, style: soft),
          ],
        ],
      ),
    );
  }
}

/// Icon and colours of an outcome: never colour alone.
(IconData, Color, Color) duelOutcomeStyle(
  BuildContext context,
  DuelOutcome? outcome,
) => switch (outcome) {
  DuelOutcome.win => (
    Icons.emoji_events_rounded,
    context.pg.success,
    context.pg.successText,
  ),
  DuelOutcome.draw => (
    Icons.balance_rounded,
    context.pg.info,
    context.pg.infoText,
  ),
  DuelOutcome.loss => (
    Icons.trending_down_rounded,
    context.pg.errorText,
    context.pg.errorText,
  ),
  null => (
    Icons.hourglass_top_rounded,
    context.pg.accent,
    context.pg.accentText,
  ),
};

String signed(int n) => n > 0 ? '+$n' : (n < 0 ? '−${-n}' : '0');

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.duel, required this.onTap});

  final DuelSummary duel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final r = duel.result;
    final expired = duel.status == DuelStatus.expired;
    final (icon, color, textColor) = duelOutcomeStyle(context, r?.outcome);
    final title = !duel.hasOpponent
        ? l.duelOpponentUnknown
        : duel.opponentNickname ?? l.duelOpponentDeleted;
    final score = duel.opponentCorrect == null
        ? '${duel.correct} : ?'
        : '${duel.correct} : ${duel.opponentCorrect}';
    final change = r?.change;
    return PgCard(
      onTap: onTap,
      padding: const EdgeInsets.all(PgSpace.md),
      child: Row(
        children: [
          IconChip(icon: icon, color: expired ? context.pg.mutedText : color),
          const SizedBox(width: PgSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expired ? l.duelExpired : title,
                  style: context.text.titleSmall,
                ),
                Text(
                  switch (r?.outcome) {
                    DuelOutcome.win => '${l.duelWins} · $score',
                    DuelOutcome.draw => '${l.duelDraws} · $score',
                    DuelOutcome.loss => '${l.duelLosses} · $score',
                    null => score,
                  },
                  style: context.text.bodySmall?.copyWith(
                    color: context.pg.mutedText,
                  ),
                ),
              ],
            ),
          ),
          if (change != null)
            Text(
              signed(change),
              style: context.text.titleMedium?.copyWith(color: textColor),
            ),
        ],
      ),
    );
  }
}
