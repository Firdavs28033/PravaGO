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
  late AppDatabase db;
  setUp(() {
    server = FakeApi();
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
      extraOverrides: [syncStoreProvider.overrideWithValue(SyncStore(db))],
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

  testWidgets('sign in with phone and SMS code, then sign out', (tester) async {
    final tokens = await pump(tester);
    await tester.tap(find.byKey(const ValueKey('profile-sign-in')));
    await tester.pumpAndSettle();
    expect(find.text('Hisobga kirish'), findsWidgets);

    // Invalid number: local validation, no request.
    await tester.enterText(find.byKey(const ValueKey('sign-in-phone')), '123');
    await tester.tap(find.byKey(const ValueKey('sign-in-submit')));
    await settle(tester);
    expect(find.byKey(const ValueKey('sign-in-error')), findsOneWidget);
    expect(server.calls, isEmpty);

    await tester.enterText(
      find.byKey(const ValueKey('sign-in-phone')),
      '90 123 45 67',
    );
    await tester.tap(find.byKey(const ValueKey('sign-in-submit')));
    await settle(tester);
    expect(find.byKey(const ValueKey('sign-in-code')), findsOneWidget);
    expect(find.textContaining('+998 90 123 45 67'), findsOneWidget);

    // Wrong code shows an error and keeps the code step.
    await tester.enterText(
      find.byKey(const ValueKey('sign-in-code')),
      '000000',
    );
    await tester.tap(find.byKey(const ValueKey('sign-in-submit')));
    await settle(tester);
    expect(find.text('Kod notoʻgʻri yoki muddati oʻtgan.'), findsOneWidget);

    // A fresh code (the wrong attempt consumed the fake challenge).
    await tester.tap(find.text('Raqamni oʻzgartirish'));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('sign-in-submit')));
    await settle(tester);
    await tester.enterText(
      find.byKey(const ValueKey('sign-in-code')),
      server.sentCodes.last,
    );
    await tester.tap(find.byKey(const ValueKey('sign-in-submit')));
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

  testWidgets('SMS service unavailable is explained', (tester) async {
    server.smsUnavailable = true;
    await pump(tester);
    await tester.tap(find.byKey(const ValueKey('profile-sign-in')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('sign-in-phone')),
      '901234567',
    );
    await tester.tap(find.byKey(const ValueKey('sign-in-submit')));
    await settle(tester);
    expect(find.text('SMS xizmati hozircha ishlamayapti.'), findsOneWidget);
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
    await tester.enterText(
      find.byKey(const ValueKey('sign-in-phone')),
      '901234567',
    );
    await tester.tap(find.byKey(const ValueKey('sign-in-submit')));
    await settle(tester);
    expect(
      find.text('Не удалось подключиться к серверу. Проверьте интернет.'),
      findsOneWidget,
    );
  });

  testWidgets('account deletion asks for an SMS code and signs out', (
    tester,
  ) async {
    // Sign in through the API first so the fake server knows the session.
    final api = server.dio();
    final ch = (await tester.runAsync(
      () => api.post<Map<String, Object?>>(
        'auth/otp/request',
        data: {'phone': '+998901234567'},
      ),
    ))!.data!;
    final tok = (await tester.runAsync(
      () => api.post<Map<String, Object?>>(
        'auth/otp/verify',
        data: {
          'challenge_id': ch['challenge_id'],
          'phone': '+998901234567',
          'code': server.sentCodes.last,
        },
      ),
    ))!.data!;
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
    await tester.tap(find.byKey(const ValueKey('delete-send-code')));
    await settle(tester);
    await tester.enterText(
      find.byKey(const ValueKey('delete-code')),
      server.sentCodes.last,
    );
    await tester.tap(find.byKey(const ValueKey('delete-confirm')));
    await settle(tester);
    expect(tokens.session, isNull);
    expect(find.textContaining('oʻchiriladi'), findsOneWidget);
  });
}
