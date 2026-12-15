import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/widgets/responsive.dart';
import '../../../l10n/gen/app_localizations.dart';
import 'practice_providers.dart';
import 'widgets/content_gate.dart';

/// Tickets for the selected licence category, with the best score so far.
class TicketsScreen extends ConsumerWidget {
  const TicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final tickets = ref.watch(ticketsProvider).value ?? const [];
    final best = ref.watch(bestTicketScoresProvider).value ?? const {};
    return Scaffold(
      appBar: AppBar(title: Text(l.ticketsTitle)),
      body: ContentGate(
        child: MaxWidth(
          child: GridView.builder(
            padding: const EdgeInsets.all(PgSpace.screen),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisExtent: 132,
              crossAxisSpacing: PgSpace.md,
              mainAxisSpacing: PgSpace.md,
            ),
            itemCount: tickets.length,
            itemBuilder: (context, i) {
              final t = tickets[i];
              final score = best[t.id];
              final passed = score != null && score == t.questionCount;
              return PgCard(
                onTap: () => context.push(
                  Routes.practice('ticket', t.id, title: t.name),
                ),
                borderColor: passed ? context.pg.success : null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          score == null
                              ? Icons.description_outlined
                              : Icons.task_alt_rounded,
                          color: score == null
                              ? context.colors.primary
                              : context.pg.success,
                        ),
                        const Spacer(),
                        Text(
                          '${t.questionCount}',
                          style: context.text.labelMedium?.copyWith(
                            color: context.pg.mutedText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: PgSpace.sm),
                    Text(
                      t.name,
                      style: context.text.titleSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Text(
                      score == null
                          ? l.ticketNotStarted
                          : l.ticketBestScore(score, t.questionCount),
                      style: context.text.bodySmall?.copyWith(
                        color: context.pg.mutedText,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: PgSpace.xs),
                    PgProgressBar(
                      value: score == null ? 0 : score / t.questionCount,
                      height: 4,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
