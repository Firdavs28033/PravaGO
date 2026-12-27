import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/icon_chip.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/widgets/responsive.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/question_order.dart';
import 'practice_providers.dart';
import 'widgets/content_gate.dart';

/// Marathon: every question of the category once, in legs. Progress is kept
/// after each answer, so the learner can stop and continue at any time.
class MarathonScreen extends ConsumerWidget {
  const MarathonScreen({super.key});

  Future<void> _run(BuildContext context, WidgetRef ref, String? runId) async {
    final title = AppLocalizations.of(context).marathonTitle;
    final id = runId ?? await startMarathon(ref);
    if (!context.mounted) return;
    await context.push(Routes.practice('marathon', id, title: title));
  }

  Future<void> _restart(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.marathonRestartTitle),
        content: Text(l.marathonRestartBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancelAction),
          ),
          FilledButton(
            key: const ValueKey('marathon-restart-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.marathonRestart),
          ),
        ],
      ),
    );
    if (ok ?? false) await startMarathon(ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(marathonProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l.marathonTitle)),
      body: ContentGate(
        child: state == null
            ? const Center(child: CircularProgressIndicator())
            : MaxWidth(
                child: ListView(
                  padding: const EdgeInsets.all(PgSpace.screen),
                  children: [
                    PgCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              IconChip(
                                icon: state.finished
                                    ? Icons.emoji_events_rounded
                                    : Icons.all_inclusive_rounded,
                                color: state.finished
                                    ? context.pg.success
                                    : context.colors.primary,
                              ),
                              const SizedBox(width: PgSpace.md),
                              Expanded(
                                child: Text(
                                  state.finished
                                      ? l.marathonFinished
                                      : l.marathonProgress(
                                          state.answered,
                                          state.total,
                                        ),
                                  style: context.text.titleSmall,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: PgSpace.md),
                          PgProgressBar(
                            value: state.total == 0
                                ? 0
                                : state.answered / state.total,
                          ),
                          if (state.started) ...[
                            const SizedBox(height: PgSpace.sm),
                            Text(
                              l.marathonScore(state.correct, state.answered),
                              style: context.text.bodyMedium,
                            ),
                          ],
                          const SizedBox(height: PgSpace.md),
                          Text(
                            l.marathonHint(MarathonState.legSize),
                            style: context.text.bodySmall?.copyWith(
                              color: context.pg.mutedText,
                            ),
                          ),
                          const SizedBox(height: PgSpace.lg),
                          if (!state.finished)
                            FilledButton.icon(
                              key: const ValueKey('marathon-start'),
                              onPressed: state.total == 0
                                  ? null
                                  : () => _run(context, ref, state.runId),
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: Text(
                                state.started
                                    ? l.marathonContinue
                                    : l.marathonStart,
                              ),
                            ),
                          if (state.started) ...[
                            const SizedBox(height: PgSpace.sm),
                            OutlinedButton(
                              key: const ValueKey('marathon-restart'),
                              onPressed: () => _restart(context, ref),
                              child: Text(l.marathonRestart),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
