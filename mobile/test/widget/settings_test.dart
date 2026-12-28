import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/core/db/app_database.dart';
import 'package:pravago/features/account/data/sync_store.dart';
import 'package:pravago/features/account/presentation/account_providers.dart';
import 'package:pravago/features/practice/data/attempts_repository.dart';
import 'package:pravago/features/practice/domain/content.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import '../helpers/pump_app.dart';

Future<void> _choose(WidgetTester tester, String tile, Object option) async {
  await tester.tap(find.byKey(ValueKey(tile)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ValueKey('option-$option')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('runtime language switch: uz Latin → uz Cyrillic → Russian', (
    tester,
  ) async {
    setScreen(tester);
    final repo = await pumpApp(tester, location: Routes.profile);
    expect(find.text('Profil'), findsWidgets);

    await _choose(tester, 'settings-language', AppLanguage.uzCyrillic);
    expect(find.text('Профил'), findsWidgets);
    expect(find.text('Бош саҳифа'), findsOneWidget);
    expect(repo.saved?.language, AppLanguage.uzCyrillic);

    await _choose(tester, 'settings-language', AppLanguage.russian);
    expect(find.text('Профиль'), findsWidgets);
    expect(find.text('Главная'), findsOneWidget);
    expect(repo.saved?.language, AppLanguage.russian);
  });

  testWidgets('theme switch: light → dark → system', (tester) async {
    setScreen(tester);
    final repo = await pumpApp(
      tester,
      settings: const AppSettings(
        onboardingDone: true,
        themeMode: ThemeModeSetting.light,
      ),
      location: Routes.profile,
    );
    Brightness brightness() =>
        Theme.of(tester.element(find.text('Mehmon'))).brightness;
    expect(brightness(), Brightness.light);

    await _choose(tester, 'settings-theme', ThemeModeSetting.dark);
    expect(brightness(), Brightness.dark);
    expect(repo.saved?.themeMode, ThemeModeSetting.dark);

    await _choose(tester, 'settings-theme', ThemeModeSetting.system);
    expect(repo.saved?.themeMode, ThemeModeSetting.system);
  });

  testWidgets('reduced motion toggle persists', (tester) async {
    setScreen(tester);
    final repo = await pumpApp(tester, location: Routes.profile);
    final toggle = find.byKey(const ValueKey('settings-reduced-motion'));
    await tester.scrollUntilVisible(toggle, 200);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(repo.saved?.reducedMotion, isTrue);
  });

  testWidgets('vibration toggle is on by default and persists', (tester) async {
    setScreen(tester);
    final repo = await pumpApp(tester, location: Routes.profile);
    final toggle = find.byKey(const ValueKey('settings-haptics'));
    await tester.scrollUntilVisible(toggle, 200);
    await tester.ensureVisible(toggle);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(repo.saved?.haptics, isFalse);
  });

  testWidgets('clear progress asks first, then erases', (tester) async {
    setScreen(tester);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final attempts = DriftAttemptsRepository(db);
    await attempts.record(
      AttemptRecord(
        clientEventId: 'a1',
        sessionId: 's1',
        mode: PracticeMode.topic,
        sourceId: 't1',
        questionId: 'q1',
        revisionId: 'r1',
        topicId: 't1',
        selectedOptionId: 'o1',
        isCorrect: true,
        packVersion: 1,
        responseMs: 1000,
        answeredAt: testNow,
      ),
    );
    await pumpApp(
      tester,
      location: Routes.profile,
      attempts: attempts,
      extraOverrides: [syncStoreProvider.overrideWithValue(SyncStore(db))],
    );
    final tile = find.byKey(const ValueKey('settings-reset-progress'));
    await tester.scrollUntilVisible(tile, 200);
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bekor qilish'));
    await tester.pumpAndSettle();
    expect(await attempts.all(), hasLength(1));

    await tester.tap(tile);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reset-progress-confirm')));
    await tester.pumpAndSettle();
    expect(await attempts.all(), isEmpty);
    expect(find.text('Progress tozalandi'), findsOneWidget);
  });
}
