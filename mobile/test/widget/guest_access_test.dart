import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/app/config/app_config.dart';
import 'package:pravago/app/router/app_router.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/core/db/app_database.dart';
import 'package:pravago/core/widgets/badges.dart';
import 'package:pravago/features/account/data/sync_store.dart';
import 'package:pravago/features/account/data/token_store.dart';
import 'package:pravago/features/account/domain/auth_models.dart';
import 'package:pravago/features/account/presentation/account_providers.dart';
import 'package:pravago/features/account/presentation/guest_access_provider.dart';
import 'package:pravago/features/account/presentation/locked_screen.dart';
import 'package:pravago/features/exam/presentation/exam_screen.dart';
import 'package:pravago/features/home/presentation/home_screen.dart';
import 'package:pravago/features/practice/presentation/practice_providers.dart';
import 'package:pravago/features/practice/presentation/quiz_screen.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import '../helpers/fake_api.dart';
import '../helpers/pump_app.dart';

/// Guest limits (PO decision 2026-12-28), on the synthetic dev pack.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final limited = AppConfig(
    flavor: Flavor.dev,
    apiBaseUrl: 'http://10.0.2.2:8000/api/v1/',
  );

  late FakeApi server;
  late AppDatabase db;
  setUp(() {
    server = FakeApi();
    db = AppDatabase(NativeDatabase.memory());
  });
  tearDown(() => db.close());

  AuthSession session() {
    final t = server.issueSession('+998901234567');
    return AuthSession(
      accessToken: t['access_token']! as String,
      refreshToken: t['refresh_token']! as String,
      phone: '+998901234567',
    );
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
    }
  }

  Future<void> pump(
    WidgetTester tester,
    String location, {
    AuthSession? signedIn,
    AppConfig? config,
    AppSettings settings = const AppSettings(
      onboardingDone: true,
      category: LicenceCategory.b,
    ),
  }) async {
    setScreen(tester);
    await pumpApp(
      tester,
      location: location,
      config: config ?? limited,
      settings: settings,
      api: server.dio(),
      tokens: MemoryTokenStore(signedIn),
      extraOverrides: [
        syncStoreProvider.overrideWithValue(SyncStore(db)),
        telegramAuthenticatorProvider.overrideWithValue(FakeTelegram(server)),
      ],
    );
    await settle(tester);
  }

  Future<void> go(WidgetTester tester, String location) async {
    containerOf(tester).read(routerProvider).go(location);
    await settle(tester);
  }

  testWidgets('guest: free topics and tickets open, the rest is locked', (
    tester,
  ) async {
    await pump(tester, Routes.topics);
    final c = containerOf(tester);
    final topics = c.read(topicsProvider).value!;
    final tickets = (await tester.runAsync(
      () => c.read(ticketsProvider.future),
    ))!;
    final access = c.read(guestAccessProvider);
    expect(access.freeTopicIds, topics.take(3).map((t) => t.id).toSet());
    expect(access.freeTicketIds, tickets.take(3).map((t) => t.id).toSet());

    await go(tester, Routes.practice('topic', topics.first.id, title: 'x'));
    expect(find.byType(QuizScreen), findsOneWidget);
    await go(tester, Routes.practice('ticket', tickets.first.id, title: 'x'));
    expect(find.byType(QuizScreen), findsOneWidget);

    for (final location in [
      Routes.practice('topic', 'not-free', title: 'x'),
      Routes.practice('ticket', 'not-free', title: 'x'),
      Routes.practice('quick', 'all', title: 'x'),
      Routes.exam,
      Routes.examRun(confirm: false),
      Routes.plan,
      Routes.placement,
      Routes.marathon,
      Routes.mistakes,
      Routes.saved,
      Routes.search,
      Routes.signs,
      Routes.keywords,
      Routes.duels,
      Routes.duelLeaderboard,
      Routes.duel(),
      Routes.botDuel('easy'),
      Routes.keywordDrill(null),
    ]) {
      await go(tester, location);
      expect(find.byType(LockedScreen), findsOneWidget, reason: location);
      expect(find.byType(QuizScreen), findsNothing, reason: location);
      expect(find.byType(ExamScreen), findsNothing, reason: location);
    }
  });

  testWidgets('a tapped lock leads to Profil; signing in opens everything', (
    tester,
  ) async {
    await pump(tester, Routes.learn);
    expect(find.byType(LockMark), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('learn-quick')));
    await settle(tester);
    expect(find.text('Hisobga kiring'), findsOneWidget);
    expect(find.textContaining('3 ta mavzu va 3 ta bilet'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('locked-open-profile')));
    await settle(tester);
    expect(find.textContaining('barcha boʻlimlar ochiladi'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('profile-sign-in')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('sign-in-telegram')));
    await settle(tester);

    await go(tester, Routes.learn);
    expect(find.byType(LockedScreen), findsNothing);
    expect(find.byType(LockMark), findsNothing);
    await go(tester, Routes.examRun(confirm: false));
    expect(find.byType(ExamScreen), findsOneWidget);
  });

  testWidgets('signed in and offline: nothing is locked', (tester) async {
    final s = session();
    server.offline = true;
    await pump(tester, Routes.examRun(confirm: false), signedIn: s);
    expect(find.byType(ExamScreen), findsOneWidget);
    await go(tester, Routes.topics);
    expect(find.byType(LockMark), findsNothing);
  });

  testWidgets('a session that ends during an exam does not stop the exam', (
    tester,
  ) async {
    await pump(tester, Routes.examRun(confirm: false), signedIn: session());
    await tester.runAsync(
      () =>
          containerOf(tester)
              .read(authControllerProvider.notifier)
              .markSignedOut(),
    );
    await settle(tester);
    expect(find.byType(ExamScreen), findsOneWidget);
    await go(tester, Routes.exam);
    expect(find.byType(LockedScreen), findsOneWidget);
  });

  testWidgets('a new guest lands on Home, not on the locked starting test', (
    tester,
  ) async {
    await pump(
      tester,
      Routes.category,
      settings: const AppSettings(category: LicenceCategory.b),
    );
    await tester.tap(find.byKey(const ValueKey('category-continue')));
    await settle(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('without guest limits (dev default) a guest sees no locks', (
    tester,
  ) async {
    await pump(tester, Routes.learn, config: AppConfig.dev());
    expect(find.byType(LockMark), findsNothing);
    await go(tester, Routes.exam);
    expect(find.byType(LockedScreen), findsNothing);
  });
}
