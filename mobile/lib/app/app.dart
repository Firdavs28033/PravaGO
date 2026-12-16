import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/widgets/motion.dart';
import '../features/account/presentation/sync_on_resume.dart';
import '../features/settings/domain/app_settings.dart';
import '../features/settings/presentation/settings_controller.dart';
import '../l10n/gen/app_localizations.dart';
import 'providers.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class PravaGoApp extends ConsumerWidget {
  const PravaGoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final config = ref.watch(appConfigProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(routerProvider),
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: switch (settings.themeMode) {
        ThemeModeSetting.system => ThemeMode.system,
        ThemeModeSetting.light => ThemeMode.light,
        ThemeModeSetting.dark => ThemeMode.dark,
      },
      themeAnimationDuration: settings.reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 200),
      locale: settings.language.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) {
        Widget result = SyncOnResume(
          child: PgMotionScope(reduced: settings.reducedMotion, child: child!),
        );
        if (config.isDev) {
          result = Banner(
            message: 'DEV',
            location: BannerLocation.topEnd,
            color: Theme.of(context).colorScheme.tertiary,
            child: result,
          );
        }
        return result;
      },
    );
  }
}
