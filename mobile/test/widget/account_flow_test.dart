import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/core/db/app_database.dart';
import 'package:pravago/features/account/data/sync_store.dart';
import 'package:pravago/features/account/data/token_store.dart';
import 'package:pravago/features/account/domain/auth_models.dart';
import 'package:pravago/features/account/presentation/account_providers.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import '../helpers/fake_api.dart';
import '../helpers/pump_app.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late FakeApi server;
  late FakeTelegram telegram;
  late AppDatabase db;
  setUp(() {
    server = FakeApi();
    telegram = FakeTelegram(server);
    db = AppDatabase(NativeDatabase.memory());
  });
  tearDown(() => db.close());

  Future<MemoryTokenStore> pump(
    WidgetTester tester, {
    AuthSession? session,
    AppSettings settings = const AppSettings(
      onboardingDone: true,
      category: LicenceCategory.b,
    ),
  }) async {
    setScreen(tester);
    final tokens = MemoryTokenStore(session);
    await pumpApp(
      tester,
      location: Routes.profile,
      settings: settings,
      api: server.dio(),
      tokens: tokens,
      extraOverrides: [
        syncStoreProvider.overrideWithValue(SyncStore(db)),
        telegramAuthenticatorProvider.overrideWithValue(telegram),
      ],
    );
    return tokens;
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('guest sees the sign-in entry and no account section', (
    tester,
  ) async {
    await pump(tester);
    expect(find.byKey(const ValueKey('profile-sign-in')), findsOneWidget);
    expect(find.byKey(const ValueKey('account-sync')), findsNothing);
    expect(find.text('Mehmon'), findsOneWidget);
  });

  testWidgets('sign in with Telegram, then sign out', (tester) async {
    final tokens = await pump(tester);
    await tester.tap(find.byKey(const ValueKey('profile-sign-in')));
    await tester.pumpAndSettle();
    expect(find.text('Hisobga kirish'), findsWidgets);
    expect(find.text('Telegram orqali kirish'), findsOneWidget);
    expect(find.textContaining('SMS kod kerak emas'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('sign-in-telegram')));
    await settle(tester);

    expect(tokens.session?.phone, '+998901234567');
    expect(find.text('+998 90 123 45 67'), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-sign-in')), findsNothing);
    expect(server.calls, contains('GET sync/state')); // synced on sign-in
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('account-sign-out')),
      200,
    );
    expect(find.textContaining('Oxirgi sinxronlash'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('account-sign-out')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sign-out-confirm')));
    await settle(tester);
    expect(tokens.session, isNull);
    expect(server.calls, contains('POST auth/logout'));
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('profile-sign-in')),
      -200,
    );
    expect(find.byKey(const ValueKey('profile-sign-in')), findsOneWidget);
  });

  testWidgets('closing Telegram is silent; declining is explained', (
    tester,
  ) async {
    final tokens = await pump(tester);
    await tester.tap(find.byKey(const ValueKey('profile-sign-in')));
    await tester.pumpAndSettle();

    telegram.closes = true;
    await tester.tap(find.byKey(const ValueKey('sign-in-telegram')));
    await settle(tester);
    expect(find.byKey(const ValueKey('sign-in-error')), findsNothing);

    telegram
      ..closes = false
      ..declines = true;
    await tester.tap(find.byKey(const ValueKey('sign-in-telegram')));
    await settle(tester);
    expect(find.byKey(const ValueKey('sign-in-error')), findsNothing);
    expect(tokens.session, isNull);
    expect(telegram.opened, 2);
  });

  testWidgets('Telegram login unavailable on the server is explained', (
    tester,
  ) async {
    server.telegramUnavailable = true;
    await pump(tester);
    await tester.tap(find.byKey(const ValueKey('profile-sign-in')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sign-in-telegram')));
    await settle(tester);
    expect(
      find.text('Telegram orqali kirish hozircha ishlamayapti.'),
      findsOneWidget,
    );
    expect(telegram.opened, 0);
  });

  testWidgets('offline sign-in attempt shows a network error (ru)', (
    tester,
  ) async {
    server.offline = true;
    await pump(
      tester,
      settings: const AppSettings(
        onboardingDone: true,
        category: LicenceCategory.b,
        language: AppLanguage.russian,
      ),
    );
    await tester.tap(find.byKey(const ValueKey('profile-sign-in')));
    await tester.pumpAndSettle();
    expect(find.text('Войти через Telegram'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sign-in-telegram')));
    await settle(tester);
    expect(
      find.text('Не удалось подключиться к серверу. Проверьте интернет.'),
      findsOneWidget,
    );
  });

  testWidgets('account deletion is confirmed in Telegram and signs out', (
    tester,
  ) async {
    final tok = server.issueSession('+998901234567');
    final tokens = await pump(
      tester,
      session: AuthSession(
        accessToken: tok['access_token']! as String,
        refreshToken: tok['refresh_token']! as String,
        phone: '+998901234567',
      ),
    );
    await settle(tester);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('account-delete')),
      200,
    );
    await tester.tap(find.byKey(const ValueKey('account-delete')));
    await tester.pumpAndSettle();
    expect(find.textContaining('7 kundan keyin'), findsOneWidget);
    expect(find.textContaining('Telegram ochiladi'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('delete-confirm-telegram')));
    await settle(tester);
    expect(telegram.opened, 1);
    expect(tokens.session, isNull);
    expect(find.textContaining('oʻchiriladi'), findsOneWidget);
  });

  testWidgets('account without a shared number shows "Telegram hisobi"', (
    tester,
  ) async {
    final tok = server.issueSession('+998901234567');
    await pump(
      tester,
      session: AuthSession(
        accessToken: tok['access_token']! as String,
        refreshToken: tok['refresh_token']! as String,
        phone: null,
      ),
    );
    await settle(tester);
    expect(find.text('Telegram hisobi'), findsOneWidget);
  });
}
