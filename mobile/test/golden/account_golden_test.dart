@Tags(['golden'])
library;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/app/config/app_config.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/core/db/app_database.dart';
import 'package:pravago/features/account/data/sync_store.dart';
import 'package:pravago/features/account/data/token_store.dart';
import 'package:pravago/features/account/domain/auth_models.dart';
import 'package:pravago/features/account/presentation/account_providers.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import '../helpers/fake_api.dart';
import '../helpers/pump_app.dart';

/// Phase 5 account screens (412 x 915 dp, production flavour).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<void> pump(
    WidgetTester tester,
    ThemeModeSetting theme,
    String route, {
    bool signedIn = false,
    bool telegramUnavailable = false,
    AppConfig? config,
    AppLanguage language = AppLanguage.uzLatin,
  }) async {
    setScreen(tester);
    final server = FakeApi()..telegramUnavailable = telegramUnavailable;
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    AuthSession? session;
    if (signedIn) {
      final t = server.issueSession('+998901234567');
      session = AuthSession(
        accessToken: t['access_token']! as String,
        refreshToken: t['refresh_token']! as String,
        phone: '+998901234567',
      );
    }
    await pumpApp(
      tester,
      settings: AppSettings(
        onboardingDone: true,
        category: LicenceCategory.b,
        themeMode: theme,
        language: language,
      ),
      config: config ?? AppConfig.prod(),
      location: route,
      api: server.dio(),
      tokens: MemoryTokenStore(session),
      extraOverrides: [syncStoreProvider.overrideWithValue(SyncStore(db))],
    );
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
    }
    await precacheImages(tester);
  }

  for (final theme in [ThemeModeSetting.light, ThemeModeSetting.dark]) {
    testWidgets('sign in ${theme.name}', (tester) async {
      await pump(tester, theme, Routes.signIn);
      await expectLater(
        find.byType(PravaGoAppFinder.type),
        matchesGoldenFile('goldens/sign_in_${theme.name}.png'),
      );
    });

    testWidgets('profile signed in ${theme.name}', (tester) async {
      await pump(tester, theme, Routes.profile, signedIn: true);
      await expectLater(
        find.byType(PravaGoAppFinder.type),
        matchesGoldenFile('goldens/profile_signed_in_${theme.name}.png'),
      );
    });
  }

  testWidgets('sign in unavailable light', (tester) async {
    await pump(
      tester,
      ThemeModeSetting.light,
      Routes.signIn,
      telegramUnavailable: true,
    );
    await tester.tap(find.byKey(const ValueKey('sign-in-telegram')));
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
    }
    await expectLater(
      find.byType(PravaGoAppFinder.type),
      matchesGoldenFile('goldens/sign_in_unavailable_light.png'),
    );
  });

  // Guest limits with real pack content: the dev flavour, limits on.
  final limited = AppConfig(
    flavor: Flavor.dev,
    apiBaseUrl: 'http://10.0.2.2:8000/api/v1/',
  );
  for (final (name, route, theme, language) in [
    ('home', Routes.home, ThemeModeSetting.light, AppLanguage.uzLatin),
    ('learn', Routes.learn, ThemeModeSetting.light, AppLanguage.uzLatin),
    ('topics', Routes.topics, ThemeModeSetting.light, AppLanguage.uzLatin),
    ('tickets', Routes.tickets, ThemeModeSetting.light, AppLanguage.uzLatin),
    ('locked', Routes.exam, ThemeModeSetting.light, AppLanguage.uzLatin),
    ('locked_dark', Routes.exam, ThemeModeSetting.dark, AppLanguage.uzLatin),
    ('locked_ru', Routes.exam, ThemeModeSetting.light, AppLanguage.russian),
  ]) {
    testWidgets('guest $name', (tester) async {
      await pump(tester, theme, route, config: limited, language: language);
      await expectLater(
        find.byType(PravaGoAppFinder.type),
        matchesGoldenFile('goldens/guest_$name.png'),
      );
    });
  }
}
