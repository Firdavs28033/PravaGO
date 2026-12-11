import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/responsive.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_controller.dart';
import 'widgets/choice_card.dart';

/// First-run language picker. Switching applies immediately.
class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final current = ref.watch(settingsControllerProvider).language;
    final controller = ref.read(settingsControllerProvider.notifier);
    return Scaffold(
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
                      const SizedBox(height: PgSpace.xxl),
                      Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(PgRadius.lg),
                          child: Image.asset(
                            'assets/brand/pravago_mark.png',
                            width: 64,
                            height: 64,
                            excludeFromSemantics: true,
                          ),
                        ),
                      ),
                      const SizedBox(height: PgSpace.xl),
                      Semantics(
                        header: true,
                        child: Text(
                          l.languageTitle,
                          textAlign: TextAlign.center,
                          style: context.text.headlineMedium,
                        ),
                      ),
                      const SizedBox(height: PgSpace.sm),
                      Text(
                        l.languageSubtitle,
                        textAlign: TextAlign.center,
                        style: context.text.bodyMedium,
                      ),
                      const SizedBox(height: PgSpace.xxl),
                      for (final lang in AppLanguage.values) ...[
                        ChoiceCard(
                          key: ValueKey('lang-${lang.code}'),
                          leading: Text(
                            _flagText(lang),
                            style: context.text.titleMedium?.copyWith(
                              color: context.colors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          title: _name(l, lang),
                          selected: lang == current,
                          onTap: () => controller.setLanguage(lang),
                        ),
                        const SizedBox(height: PgSpace.md),
                      ],
                    ],
                  ),
                ),
                FilledButton(
                  key: const ValueKey('language-continue'),
                  onPressed: () => context.go(Routes.onboarding),
                  child: Text(l.continueAction),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _flagText(AppLanguage l) => switch (l) {
    AppLanguage.uzLatin => 'Oʻz',
    AppLanguage.uzCyrillic => 'Ўз',
    AppLanguage.russian => 'Ру',
  };

  static String _name(AppLocalizations l, AppLanguage lang) => switch (lang) {
    AppLanguage.uzLatin => l.languageUzLatin,
    AppLanguage.uzCyrillic => l.languageUzCyrillic,
    AppLanguage.russian => l.languageRussian,
  };
}
