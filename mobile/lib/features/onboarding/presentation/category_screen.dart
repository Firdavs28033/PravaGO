import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/icon_chip.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/widgets/responsive.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../account/presentation/account_providers.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_controller.dart';
import 'widgets/choice_card.dart';

/// Licence category picker (B and A1 only: the categories with approved
/// exam configs). Finishing it completes onboarding.
class CategoryScreen extends ConsumerWidget {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final selected = ref.watch(
      settingsControllerProvider.select((s) => s.category),
    );
    final controller = ref.read(settingsControllerProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go(Routes.onboarding)),
        title: const SizedBox(
          width: 120,
          child: PgProgressBar(value: 0.66, height: 6),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: MaxWidth(
          child: Padding(
            padding: const EdgeInsets.all(PgSpace.screen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ListView(
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          l.categoryTitle,
                          textAlign: TextAlign.center,
                          style: context.text.headlineMedium,
                        ),
                      ),
                      const SizedBox(height: PgSpace.sm),
                      Text(
                        l.categorySubtitle,
                        textAlign: TextAlign.center,
                        style: context.text.bodyMedium,
                      ),
                      const SizedBox(height: PgSpace.xxl),
                      ChoiceCard(
                        key: const ValueKey('category-B'),
                        leading: IconChip(
                          icon: Icons.directions_car_rounded,
                          color: context.colors.primary,
                        ),
                        title: l.categoryB,
                        subtitle: l.categoryBDesc,
                        selected: selected == LicenceCategory.b,
                        onTap: () => controller.setCategory(LicenceCategory.b),
                      ),
                      const SizedBox(height: PgSpace.md),
                      ChoiceCard(
                        key: const ValueKey('category-A1'),
                        leading: IconChip(
                          icon: Icons.two_wheeler_rounded,
                          color: context.colors.primary,
                        ),
                        title: l.categoryA1,
                        subtitle: l.categoryA1Desc,
                        selected: selected == LicenceCategory.a1,
                        onTap: () => controller.setCategory(LicenceCategory.a1),
                      ),
                      const SizedBox(height: PgSpace.lg),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: context.pg.mutedText,
                          ),
                          const SizedBox(width: PgSpace.sm),
                          Expanded(
                            child: Text(
                              l.categoryMoreSoon,
                              style: context.text.bodySmall?.copyWith(
                                color: context.pg.mutedText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  key: const ValueKey('category-continue'),
                  onPressed: selected == null
                      ? null
                      : () async {
                          await controller.completeOnboarding();
                          // The starting test needs an account; a new guest
                          // goes to Home instead of a lock.
                          final guest =
                              ref.read(appConfigProvider).limitsGuests &&
                              await ref.read(authControllerProvider.future) ==
                                  null;
                          if (!context.mounted) return;
                          context.go(guest ? Routes.home : Routes.placement);
                        },
                  child: Text(l.continueAction),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
