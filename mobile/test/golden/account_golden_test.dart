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
  }) async {
    setScreen(tester);
    final server = FakeApi();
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
      ),
      config: AppConfig.prod(),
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

  testWidgets('sign in code step light', (tester) async {
    await pump(tester, ThemeModeSetting.light, Routes.signIn);
    await tester.enterText(
      find.byKey(const ValueKey('sign-in-phone')),
      '90 123 45 67',
    );
    await tester.tap(find.byKey(const ValueKey('sign-in-submit')));
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
    }
    await tester.pump(const Duration(seconds: 15)); // resend countdown 45 s
    await expectLater(
      find.byType(PravaGoAppFinder.type),
      matchesGoldenFile('goldens/sign_in_code_light.png'),
    );
  });
}
