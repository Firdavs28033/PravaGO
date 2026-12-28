import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/icon_chip.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/responsive.dart';
import '../../../l10n/gen/app_localizations.dart';

/// "Boshlangʻich test" screen from the design reference: shown once after
/// choosing a category (and available from the learning hub). Skippable.
class PlacementIntroScreen extends StatelessWidget {
  const PlacementIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final rows = [
      (Icons.schedule_rounded, context.colors.primary, l.placementTime),
      (Icons.checklist_rounded, context.pg.success, l.placementCount),
      (Icons.auto_awesome_rounded, context.pg.accent, l.placementOutcome),
    ];
    return Scaffold(
      body: SafeArea(
        child: MaxWidth(
          child: Padding(
            padding: const EdgeInsets.all(PgSpace.screen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: IconChip(
                              icon: Icons.assignment_turned_in_rounded,
                              color: context.colors.primary,
                              size: 88,
                            ),
                          ),
                          const SizedBox(height: PgSpace.xxl),
                          Semantics(
                            header: true,
                            child: MediaQuery.withClampedTextScaling(
                              maxScaleFactor: PgTextScale.title,
                              child: Text(
                                l.learnPlacement,
                                textAlign: TextAlign.center,
                                style: context.text.headlineMedium,
                              ),
                            ),
                          ),
                          const SizedBox(height: PgSpace.sm),
                          Text(
                            l.learnPlacementDesc,
                            textAlign: TextAlign.center,
                            style: context.text.bodyMedium?.copyWith(
                              color: context.pg.mutedText,
                            ),
                          ),
                          const SizedBox(height: PgSpace.xxl),
                          for (final (icon, color, text) in rows)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: PgSpace.sm,
                              ),
                              child: PgCard(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: PgSpace.lg,
                                  vertical: PgSpace.md,
                                ),
                                child: Row(
                                  children: [
                                    Icon(icon, color: color),
                                    const SizedBox(width: PgSpace.md),
                                    Expanded(
                                      child: Text(
                                        text,
                                        style: context.text.bodyMedium,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                FilledButton(
                  key: const ValueKey('placement-start'),
                  onPressed: () => context.go(
                    Routes.practice(
                      'placement',
                      'start',
                      title: l.learnPlacement,
                    ),
                  ),
                  child: Text(l.placementStart),
                ),
                const SizedBox(height: PgSpace.sm),
                TextButton(
                  key: const ValueKey('placement-later'),
                  onPressed: () => context.go(Routes.home),
                  child: Text(l.placementLater),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
