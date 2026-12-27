@Tags(['golden'])
library;

import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/app/config/app_config.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/core/db/app_database.dart';
import 'package:pravago/features/account/data/sync_store.dart';
import 'package:pravago/features/account/data/token_store.dart';
import 'package:pravago/features/account/presentation/account_providers.dart';
import 'package:pravago/features/ai_tutor/domain/ai_models.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import '../helpers/ai_samples.dart';
import '../helpers/fake_api.dart';
import '../helpers/pump_app.dart';

/// Phase 6 AI instructor (412 x 915 dp, production flavour, synthetic text).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<void> shoot(
    WidgetTester tester,
    String name, {
    required FakeApi server,
    ThemeModeSetting theme = ThemeModeSetting.light,
    bool signedIn = true,
    AiQuestionContext? about,
    String? message,
  }) async {
    setScreen(tester);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await pumpApp(
      tester,
      settings: AppSettings(
        onboardingDone: true,
        category: LicenceCategory.b,
        themeMode: theme,
      ),
      config: AppConfig.prod(),
      location: Routes.home,
      api: server.dio(),
      tokens: MemoryTokenStore(signedIn ? signIn(server) : null),
      extraOverrides: [syncStoreProvider.overrideWithValue(SyncStore(db))],
    );
    Future<void> settle() async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    final context = tester.element(find.byType(Scaffold).first);
    unawaited(GoRouter.of(context).push(Routes.aiTutor, extra: about));
    await settle();
    if (message != null) {
      await tester.enterText(find.byKey(const ValueKey('ai-input')), message);
      await tester.tap(find.byKey(const ValueKey('ai-send')));
      FocusManager.instance.primaryFocus?.unfocus();
      await settle();
    }
    await expectLater(
      find.byType(PravaGoAppFinder.type),
      matchesGoldenFile('goldens/ai_$name.png'),
    );
  }

  for (final theme in [ThemeModeSetting.light, ThemeModeSetting.dark]) {
    testWidgets('unreviewed AI explanation ${theme.name}', (tester) async {
      await shoot(
        tester,
        'explanation_${theme.name}',
        server: FakeApi()..aiExplanation = (200, explanationJson()),
        theme: theme,
        about: sampleWrong,
      );
    });
  }

  testWidgets('guest sees the reviewed explanation', (tester) async {
    await shoot(
      tester,
      'guest_light',
      server: FakeApi(),
      signedIn: false,
      about: sampleWrong,
    );
  });

  testWidgets('no evidence in the rules', (tester) async {
    await shoot(
      tester,
      'no_evidence_light',
      server: FakeApi()
        ..aiMessage = (
          200,
          messageJson(fallback: 'insufficient_evidence', refs: false),
        ),
      message: 'Ertaga yomgʻir yogʻadimi?',
    );
  });

  testWidgets('AI not connected: matching rules only', (tester) async {
    await shoot(
      tester,
      'not_connected_light',
      server: FakeApi()
        ..aiAvailable = false
        ..aiMessage = (200, messageJson(fallback: 'ai_unavailable')),
      message: 'Teng chorrahada kim birinchi oʻtadi?',
    );
  });
}
