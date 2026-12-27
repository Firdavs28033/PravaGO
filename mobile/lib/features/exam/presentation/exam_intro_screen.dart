import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/icon_chip.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/responsive.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../practice/presentation/widgets/content_gate.dart';
import 'exam_providers.dart';

/// Shows the selected category's exam rules (from its own approved config)
/// and starts a simulation. Without a config, explains why it cannot start.
class ExamIntroScreen extends ConsumerStatefulWidget {
  const ExamIntroScreen({super.key});

  @override
  ConsumerState<ExamIntroScreen> createState() => _ExamIntroScreenState();
}

class _ExamIntroScreenState extends ConsumerState<ExamIntroScreen> {
  bool _confirm = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final config = ref.watch(examConfigProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.examIntroTitle)),
      // The start action stays pinned above the navigation bar so it is
      // always fully visible, however long the rules list gets.
      bottomNavigationBar: config is AsyncData && config.value != null
          ? SafeArea(
              top: false,
              child: Align(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: PgSize.maxContentWidth,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      PgSpace.screen,
                      PgSpace.sm,
                      PgSpace.screen,
                      PgSpace.md,
                    ),
                    child: FilledButton.icon(
                      key: const Key('exam-start'),
                      style: FilledButton.styleFrom(
                        backgroundColor: context.pg.success,
                      ),
                      onPressed: () =>
                          context.push(Routes.examRun(confirm: _confirm)),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(l.examStart),
                    ),
                  ),
                ),
              ),
            )
          : null,
      body: ContentGate(
        child: switch (config) {
          AsyncData(value: null) || AsyncError() => EmptyState(
            icon: Icons.gpp_maybe_rounded,
            title: l.examNoConfigTitle,
            body: l.examNoConfigBody,
          ),
          AsyncData(value: final c?) => MaxWidth(
            child: ListView(
              padding: const EdgeInsets.all(PgSpace.screen),
              children: [
                PgCard(
                  gradient: PgGradients.hero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.timer_rounded,
                        color: PgColors.surface,
                        size: 40,
                      ),
                      const SizedBox(height: PgSpace.md),
                      Text(
                        '${l.examIntroTitle} · ${c.licenseCategory}',
                        style: context.text.titleLarge?.copyWith(
                          color: PgColors.surface,
                        ),
                      ),
                      const SizedBox(height: PgSpace.xs),
                      Text(
                        '${l.examRuleQuestions(c.questionCount)} · '
                        '${l.examRuleTime(c.timeLimit.inMinutes)}',
                        style: context.text.bodyLarge?.copyWith(
                          color: PgColors.surface,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: PgSpace.md),
                for (final (icon, text) in [
                  (Icons.flag_rounded, l.examRulePass(c.minCorrect)),
                  (
                    Icons.cancel_rounded,
                    l.examRuleMistakeLimit(c.maxIncorrect + 1),
                  ),
                  if (c.freeAnswerOrder)
                    (Icons.swap_horiz_rounded, l.examRuleFreeOrder),
                  (Icons.visibility_off_rounded, l.examRuleNoFeedback),
                  if (c.unansweredCountsAsIncorrect)
                    (Icons.help_outline_rounded, l.examRuleUnanswered),
                ]) ...[
                  PgCard(
                    padding: const EdgeInsets.all(PgSpace.md),
                    child: Row(
                      children: [
                        IconChip(icon: icon, color: context.colors.primary),
                        const SizedBox(width: PgSpace.md),
                        Expanded(
                          child: Text(text, style: context.text.bodyMedium),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: PgSpace.sm),
                ],
                PgCard(
                  padding: EdgeInsets.zero,
                  child: SwitchListTile(
                    value: _confirm,
                    onChanged: (v) => setState(() => _confirm = v),
                    title: Text(l.examConfirmToggle),
                    subtitle: Text(l.examConfirmToggleHint),
                  ),
                ),
                const SizedBox(height: PgSpace.md),
                Text(
                  l.examLegalSource(c.legalReference),
                  style: context.text.bodySmall?.copyWith(
                    color: context.pg.mutedText,
                  ),
                ),
              ],
            ),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}
