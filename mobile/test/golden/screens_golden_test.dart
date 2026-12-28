@Tags(['golden'])
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/app/config/app_config.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import '../helpers/pump_app.dart';

/// Golden screenshots at a Galaxy S25 Ultra-like logical size (412 x 915 dp).
/// Regenerate after an approved visual change:
///   flutter test --update-goldens --tags golden
void main() {
  const screens = {
    'language': Routes.language,
    'onboarding': Routes.onboarding,
    'category': Routes.category,
    'home': Routes.home,
    'learn': Routes.learn,
    'stats': Routes.stats,
    'profile': Routes.profile,
    'dev_gallery': Routes.devGallery,
  };

  for (final theme in [ThemeModeSetting.light, ThemeModeSetting.dark]) {
    testWidgets('splash ${theme.name}', (tester) async {
      setScreen(tester);
      await pumpApp(
        tester,
        settings: AppSettings(themeMode: theme),
        config: AppConfig.prod(),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await precacheImages(tester);
      await expectLater(
        find.byType(PravaGoAppFinder.type),
        matchesGoldenFile('goldens/splash_${theme.name}.png'),
      );
      await passSplash(tester);
    });

    screens.forEach((name, route) {
      testWidgets('$name ${theme.name}', (tester) async {
        setScreen(tester);
        await pumpApp(
          tester,
          settings: AppSettings(
            onboardingDone: true,
            category: LicenceCategory.b,
            themeMode: theme,
          ),
          // Captured as the production flavour (no DEV banner); the
          // gallery exists only in dev.
          config: route == Routes.devGallery
              ? AppConfig.dev()
              : AppConfig.prod(),
          location: route,
        );
        await precacheImages(tester);
        await expectLater(
          find.byType(PravaGoAppFinder.type),
          matchesGoldenFile('goldens/${name}_${theme.name}.png'),
        );
      });
    });
  }

  testWidgets('clear progress: settings row and confirmation', (tester) async {
    setScreen(tester);
    await pumpApp(
      tester,
      settings: const AppSettings(
        onboardingDone: true,
        category: LicenceCategory.b,
        themeMode: ThemeModeSetting.light,
      ),
      config: AppConfig.prod(),
      location: Routes.profile,
    );
    final row = find.byKey(const ValueKey('settings-reset-progress'));
    await tester.scrollUntilVisible(row, 200);
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(PravaGoAppFinder.type),
      matchesGoldenFile('goldens/profile_settings_light.png'),
    );
    await tester.tap(row);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(PravaGoAppFinder.type),
      matchesGoldenFile('goldens/profile_reset_light.png'),
    );
  });

  for (final lang in [AppLanguage.uzCyrillic, AppLanguage.russian]) {
    for (final (name, route) in [
      ('home', Routes.home),
      ('profile', Routes.profile),
    ]) {
      testWidgets('$name ${lang.code}', (tester) async {
        setScreen(tester);
        await pumpApp(
          tester,
          settings: AppSettings(
            onboardingDone: true,
            category: LicenceCategory.b,
            themeMode: ThemeModeSetting.light,
            language: lang,
          ),
          config: AppConfig.prod(),
          location: route,
        );
        await precacheImages(tester);
        await expectLater(
          find.byType(PravaGoAppFinder.type),
          matchesGoldenFile('goldens/${name}_${lang.code}.png'),
        );
      });
    }
  }
}
