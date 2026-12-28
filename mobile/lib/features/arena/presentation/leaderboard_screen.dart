import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/responsive.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../practice/presentation/widgets/content_gate.dart';
import '../domain/duel.dart';
import 'arena_providers.dart';
import 'duel_lobby_screen.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.duelLeaderboard)),
      body: switch (ref.watch(leaderboardProvider)) {
        AsyncValue(:final value?) when value.rows.isEmpty => EmptyState(
          icon: Icons.leaderboard_rounded,
          title: l.duelLeaderboard,
          body: l.duelLeaderboardEmpty(value.minGames),
        ),
        AsyncValue(:final value?) => _Table(board: value),
        AsyncError(:final error) => DuelErrorView(
          error: error,
          onRetry: () => ref.invalidate(leaderboardProvider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Table extends StatelessWidget {
  const _Table({required this.board});

  final Leaderboard board;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final b = board;
    final listed = b.rows.any((r) => r.isMe);
    return Column(
      children: [
        Expanded(
          child: MaxWidth(
            child: ListView.separated(
              padding: const EdgeInsets.all(PgSpace.screen),
              itemCount: b.rows.length,
              separatorBuilder: (_, _) => const SizedBox(height: PgSpace.sm),
              itemBuilder: (context, i) => _Row(row: b.rows[i]),
            ),
          ),
        ),
        if (!listed)
          SafeArea(
            top: false,
            child: MaxWidth(
              child: Padding(
                padding: const EdgeInsets.all(PgSpace.screen),
                child: b.myRank == null
                    ? Text(
                        l.duelLeaderboardNotYet(b.minGames - b.myGames),
                        textAlign: TextAlign.center,
                      )
                    : _Row(
                        row: LeaderboardRow(
                          rank: b.myRank!,
                          nickname: l.duelYou,
                          rating: b.myRating,
                          games: b.myGames,
                          isMe: true,
                        ),
                      ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.row});

  final LeaderboardRow row;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final primary = context.colors.primary;
    return MergeSemantics(
      child: PgCard(
        padding: const EdgeInsets.symmetric(
          horizontal: PgSpace.lg,
          vertical: PgSpace.md,
        ),
        color: row.isMe ? primary.withValues(alpha: 0.10) : null,
        borderColor: row.isMe ? primary : null,
        child: Row(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: PgSpace.huge),
              child: row.rank <= 3
                  ? Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Icon(
                        Icons.emoji_events_rounded,
                        semanticLabel: '${row.rank}',
                        color: switch (row.rank) {
                          1 => context.pg.accent,
                          2 => PgColors.slate400,
                          _ => context.pg.accentText,
                        },
                      ),
                    )
                  : Text('${row.rank}', style: context.text.titleMedium),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(row.nickname, style: context.text.titleSmall),
                  Text(
                    l.duelGames(row.games),
                    style: context.text.bodySmall?.copyWith(
                      color: context.pg.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            Text('${row.rating}', style: context.text.titleMedium),
          ],
        ),
      ),
    );
  }
}
