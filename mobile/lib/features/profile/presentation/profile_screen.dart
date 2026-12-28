import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/config/app_config.dart';
import '../../../app/providers.dart';
import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/badges.dart';
import '../../../core/widgets/feature_tile.dart';
import '../../../core/widgets/icon_chip.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/responsive.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../account/domain/auth_models.dart';
import '../../account/domain/guest_access.dart';
import '../../account/presentation/account_providers.dart';
import '../../account/presentation/account_section.dart';
import '../../account/presentation/guest_access_provider.dart';
import '../../practice/presentation/widgets/content_update.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(settingsControllerProvider);
    final c = ref.read(settingsControllerProvider.notifier);
    final config = ref.watch(appConfigProvider);
    final access = ref.watch(guestAccessProvider);
    final session = ref.watch(authControllerProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l.profileTitle)),
      body: MaxWidth(
        child: ListView(
          padding: const EdgeInsets.all(PgSpace.screen),
          children: [
            PgCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: context.colors.primary.withValues(
                      alpha: 0.14,
                    ),
                    child: Icon(
                      Icons.person_rounded,
                      size: 34,
                      color: context.colors.primary,
                    ),
                  ),
                  const SizedBox(width: PgSpace.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session == null
                              ? l.profileGuest
                              : session.phone == null
                              ? l.profileTelegramAccount
                              : formatUzPhone(session.phone!),
                          key: const ValueKey('profile-identity'),
                          style: context.text.titleLarge,
                        ),
                        const SizedBox(height: PgSpace.xs),
                        Text(
                          session == null
                              ? access.limited
                                    ? l.profileGuestLimitedHint(
                                        GuestAccess.freeTopics,
                                        GuestAccess.freeTickets,
                                      )
                                    : l.profileGuestHint
                              : l.accountSection,
                          style: context.text.bodySmall?.copyWith(
                            color: context.pg.mutedText,
                          ),
                        ),
                        if (session == null) ...[
                          const SizedBox(height: PgSpace.sm),
                          FilledButton.tonal(
                            key: const ValueKey('profile-sign-in'),
                            onPressed: () => context.go(Routes.signIn),
                            child: Text(l.accountSignIn),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: PgSpace.md),
            Semantics(
              label: l.featureSoonSemantics(l.premiumTitle),
              excludeSemantics: true,
              child: PgCard(
                gradient: PgGradients.brand,
                borderColor: Colors.transparent,
                child: Row(
                  children: [
                    const Icon(
                      Icons.workspace_premium_rounded,
                      color: PgColors.warning,
                      size: 32,
                    ),
                    const SizedBox(width: PgSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.premiumTitle,
                            style: context.text.titleSmall?.copyWith(
                              color: PgArt.marking,
                            ),
                          ),
                          Text(
                            l.premiumBody,
                            style: context.text.bodySmall?.copyWith(
                              color: PgArt.marking.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SoonBadgeOnDark(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: PgSpace.md),
            FeatureTile(
              key: const ValueKey('profile-duels'),
              icon: Icons.sports_kabaddi_rounded,
              color: context.pg.accent,
              title: l.duelTitle,
              subtitle: l.duelEntryDesc,
              layout: Axis.horizontal,
              soon: false,
              locked: access.isLocked(Routes.duels),
              onTap: () => context.go(Routes.duels),
            ),
            SectionHeader(l.learnTitle),
            PgCard(
              padding: const EdgeInsets.symmetric(vertical: PgSpace.xs),
              child: ListTile(
                key: const ValueKey('profile-plan'),
                leading: IconChip(
                  icon: Icons.event_note_rounded,
                  color: context.colors.primary,
                ),
                title: Text(l.profilePlanEntry),
                trailing: access.isLocked(Routes.plan)
                    ? Semantics(label: l.lockedLabel, child: const LockMark())
                    : const Icon(Icons.chevron_right_rounded),
                onTap: () => context.go(Routes.plan),
              ),
            ),
            const AccountSection(),
            SectionHeader(l.settingsSection),
            PgCard(
              padding: const EdgeInsets.symmetric(vertical: PgSpace.xs),
              child: Column(
                children: [
                  _SettingTile(
                    key: const ValueKey('settings-language'),
                    icon: Icons.translate_rounded,
                    color: context.colors.primary,
                    title: l.settingsLanguage,
                    value: _languageName(l, s.language),
                    onTap: () => _pick<AppLanguage>(
                      context,
                      title: l.settingsLanguage,
                      values: AppLanguage.values,
                      current: s.language,
                      label: (v) => _languageName(l, v),
                      onSelected: c.setLanguage,
                    ),
                  ),
                  _SettingTile(
                    key: const ValueKey('settings-theme'),
                    icon: Icons.contrast_rounded,
                    color: PgColors.violet,
                    title: l.settingsTheme,
                    value: _themeName(l, s.themeMode),
                    onTap: () => _pick<ThemeModeSetting>(
                      context,
                      title: l.settingsTheme,
                      values: ThemeModeSetting.values,
                      current: s.themeMode,
                      label: (v) => _themeName(l, v),
                      onSelected: c.setThemeMode,
                    ),
                  ),
                  _SettingTile(
                    key: const ValueKey('settings-category'),
                    icon: Icons.directions_car_rounded,
                    color: context.pg.success,
                    title: l.settingsCategory,
                    value: s.category?.code ?? '—',
                    onTap: () => _pick<LicenceCategory>(
                      context,
                      title: l.settingsCategory,
                      values: LicenceCategory.values,
                      current: s.category,
                      label: (v) =>
                          v == LicenceCategory.b ? l.categoryB : l.categoryA1,
                      onSelected: c.setCategory,
                    ),
                  ),
                  SwitchListTile(
                    key: const ValueKey('settings-reduced-motion'),
                    secondary: IconChip(
                      icon: Icons.motion_photos_off_rounded,
                      color: context.pg.info,
                    ),
                    title: Text(l.settingsReducedMotion),
                    subtitle: Text(l.settingsReducedMotionHint),
                    value: s.reducedMotion,
                    onChanged: (v) => c.setReducedMotion(value: v),
                  ),
                  SwitchListTile(
                    key: const ValueKey('settings-haptics'),
                    secondary: IconChip(
                      icon: Icons.vibration_rounded,
                      color: context.pg.accent,
                    ),
                    title: Text(l.settingsHaptics),
                    subtitle: Text(l.settingsHapticsHint),
                    value: s.haptics,
                    onChanged: (v) => c.setHaptics(value: v),
                  ),
                  ListTile(
                    key: const ValueKey('settings-reset-progress'),
                    leading: IconChip(
                      icon: Icons.restart_alt_rounded,
                      color: context.colors.error,
                    ),
                    title: Text(
                      l.resetProgress,
                      style: TextStyle(color: context.colors.error),
                    ),
                    subtitle: Text(l.resetProgressHint),
                    onTap: () => _resetProgress(context, ref),
                  ),
                ],
              ),
            ),
            SectionHeader(l.aboutSection),
            PgCard(
              padding: const EdgeInsets.symmetric(vertical: PgSpace.xs),
              child: Column(
                children: [
                  ListTile(
                    leading: IconChip(
                      icon: Icons.info_outline_rounded,
                      color: context.pg.mutedText,
                    ),
                    title: Text(l.versionLabel(kAppVersion)),
                    subtitle: Text(l.environmentLabel(config.flavor.name)),
                  ),
                  const ContentUpdateTile(),
                  if (config.showsDevGallery)
                    ListTile(
                      key: const ValueKey('open-dev-gallery'),
                      leading: IconChip(
                        icon: Icons.widgets_rounded,
                        color: context.pg.info,
                      ),
                      title: Text(l.devGalleryEntry),
                      subtitle: Text(l.devGalleryEntryHint),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push(Routes.devGallery),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> _resetProgress(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final signedIn = ref.read(authControllerProvider).value != null;
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l.resetProgressTitle),
        content: Text(
          signedIn ? l.resetProgressBodyAccount : l.resetProgressBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(d).pop(false),
            child: Text(l.cancelAction),
          ),
          FilledButton(
            key: const ValueKey('reset-progress-confirm'),
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.error,
            ),
            onPressed: () => Navigator.of(d).pop(true),
            child: Text(l.resetProgressConfirm),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(syncControllerProvider.notifier).resetProgress();
    messenger.showSnackBar(SnackBar(content: Text(l.resetProgressDone)));
  }

  static String _languageName(AppLocalizations l, AppLanguage v) => switch (v) {
    AppLanguage.uzLatin => l.languageUzLatin,
    AppLanguage.uzCyrillic => l.languageUzCyrillic,
    AppLanguage.russian => l.languageRussian,
  };

  static String _themeName(AppLocalizations l, ThemeModeSetting v) =>
      switch (v) {
        ThemeModeSetting.system => l.themeSystem,
        ThemeModeSetting.light => l.themeLight,
        ThemeModeSetting.dark => l.themeDark,
      };

  static Future<void> _pick<T>(
    BuildContext context, {
    required String title,
    required List<T> values,
    required T? current,
    required String Function(T) label,
    required Future<void> Function(T) onSelected,
  }) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: RadioGroup<T>(
        groupValue: current,
        onChanged: (v) {
          if (v == null) return;
          onSelected(v);
          Navigator.of(sheet).pop();
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: PgSpace.sm),
              child: Semantics(
                header: true,
                child: Text(title, style: sheet.text.titleMedium),
              ),
            ),
            for (final v in values)
              RadioListTile<T>(
                key: ValueKey('option-$v'),
                value: v,
                title: Text(label(v)),
              ),
            const SizedBox(height: PgSpace.sm),
          ],
        ),
      ),
    ),
  );
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: IconChip(icon: icon, color: color),
    title: Text(title),
    subtitle: Text(value),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: onTap,
  );
}
