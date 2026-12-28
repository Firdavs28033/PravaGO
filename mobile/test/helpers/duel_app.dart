import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/app/config/app_config.dart';
import 'package:pravago/app/router/app_router.dart';
import 'package:pravago/core/content/content_providers.dart';
import 'package:pravago/core/db/app_database.dart';
import 'package:pravago/features/account/data/sync_store.dart';
import 'package:pravago/features/account/data/token_store.dart';
import 'package:pravago/features/account/domain/auth_models.dart';
import 'package:pravago/features/account/presentation/account_providers.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import 'fake_api.dart';
import 'fake_arena.dart';
import 'pump_app.dart';

/// The app of a signed-in learner at [location], with a scripted opponent.
/// The questions are the first [count] of the dev pack.
Future<(FakeApi, FakeArena)> pumpDuelApp(
  WidgetTester tester, {
  required String location,
  int count = 3,
  AppSettings settings = const AppSettings(
    onboardingDone: true,
    category: LicenceCategory.b,
  ),
  AppConfig? config,
  void Function(FakeArena arena)? prepare,
}) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  final server = FakeApi();
  final t = server.issueSession('+998901234567');
  await pumpApp(
    tester,
    settings: settings,
    config: config,
    api: server.dio(),
    extraOverrides: [syncStoreProvider.overrideWithValue(SyncStore(db))],
    tokens: MemoryTokenStore(
      AuthSession(
        accessToken: t['access_token']! as String,
        refreshToken: t['refresh_token']! as String,
        phone: '+998901234567',
      ),
    ),
  );
  final questions = (await tester.runAsync(() async {
    final repo = (await containerOf(tester)
        .read(contentRepositoryProvider.future))!;
    final ids = await repo.categoryQuestionIds(LicenceCategory.b);
    return repo.questionsByQuestionId(ids.take(count).toList());
  }))!;
  final arena = FakeArena([
    for (final q in questions) (revision: q.revisionId, correct: q.correct.id),
  ]);
  server.arena = arena.handle;
  prepare?.call(arena);
  containerOf(tester).read(routerProvider).go(location);
  await settleDuel(tester);
  return (server, arena);
}

/// Lets database and (fake) network futures finish. A search never settles
/// (polling and a spinner), so frames are pumped one by one.
Future<void> settleDuel(
  WidgetTester tester, [
  Duration step = const Duration(milliseconds: 100),
]) async {
  for (var i = 0; i < 8; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(step);
  }
}
