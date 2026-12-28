import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/core/db/app_database.dart';
import 'package:pravago/features/account/data/account_api.dart';
import 'package:pravago/features/account/data/sync_service.dart';
import 'package:pravago/features/account/data/sync_store.dart';
import 'package:pravago/features/account/data/token_store.dart';
import 'package:pravago/features/account/domain/auth_models.dart';
import 'package:pravago/features/exam/data/exam_history_repository.dart';
import 'package:pravago/features/exam/domain/exam_session.dart';
import 'package:pravago/features/learning/data/plan_repository.dart';
import 'package:pravago/features/practice/data/attempts_repository.dart';
import 'package:pravago/features/practice/data/saved_questions_repository.dart';
import 'package:pravago/features/practice/domain/content.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import '../helpers/fake_api.dart';

const phone = '+998901234567';

/// One app installation: its own DB, secure store and API client.
class Device {
  Device(FakeApi server)
    : db = AppDatabase(NativeDatabase.memory()),
      tokens = MemoryTokenStore() {
    api = AccountApi(server.dio(), tokens, platform: 'android');
    store = SyncStore(db);
  }

  final AppDatabase db;
  final MemoryTokenStore tokens;
  late final AccountApi api;
  late final SyncStore store;

  SyncService get sync => SyncService(api, store);
  DriftAttemptsRepository get attempts => DriftAttemptsRepository(db);

  Future<void> signIn(FakeApi server) async {
    final login = await api.startTelegramLogin();
    await api.completeTelegramLogin(
      login,
      server.approve(login.authorizationUrl),
      lang: 'uz_latn',
    );
  }

  Future<void> answer(String id, String question, {bool ok = true}) =>
      attempts.record(
        AttemptRecord(
          clientEventId: id,
          sessionId: 's-$id',
          mode: PracticeMode.topic,
          sourceId: 't1',
          questionId: question,
          revisionId: 'rev-$question',
          topicId: 't1',
          selectedOptionId: 'opt-$id',
          isCorrect: ok,
          packVersion: 2,
          responseMs: 1500,
          answeredAt: DateTime.utc(
            2026,
            12,
            15,
            10,
            int.parse(id.substring(1)),
          ),
        ),
      );

  Future<Set<String>> attemptIds() async => {
    for (final a in await attempts.all()) a.clientEventId,
  };
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late FakeApi server;
  setUp(() => server = FakeApi());

  test('offline answers from two devices converge without loss or '
      'duplicates', () async {
    final d1 = Device(server);
    final d2 = Device(server);
    await d1.answer('a1', 'q1');
    await d1.answer('a2', 'q2', ok: false);
    await d2.answer('a3', 'q2');
    await d2.answer('a4', 'q3');
    await d1.signIn(server);
    await d2.signIn(server);

    final r1 = await d1.sync.run();
    final r2 = await d2.sync.run();
    final r1b = await d1.sync.run(); // picks up d2's answers
    expect(r1.uploaded, 2);
    expect(r2.uploaded, 2);
    expect(r2.downloaded, 2);
    expect(r1b.downloaded, 2);
    expect(await d1.attemptIds(), {'a1', 'a2', 'a3', 'a4'});
    expect(await d2.attemptIds(), {'a1', 'a2', 'a3', 'a4'});
    expect(server.eventCount(phone), 4);
    expect(await d1.store.pendingCount(), 0);
    // Nothing new: a repeat sync uploads and downloads nothing.
    final again = await d2.sync.run();
    expect((again.uploaded, again.downloaded), (0, 0));
  });

  test('a sync interrupted by the network is safely retried', () async {
    final d = Device(server);
    await d.signIn(server);
    await d.answer('a1', 'q1');
    server.offline = true;
    await expectLater(
      d.sync.run(),
      throwsA(
        isA<AuthException>().having((e) => e.failure, 'f', AuthFailure.network),
      ),
    );
    expect(await d.store.pendingCount(), 1);
    server.offline = false;
    final r = await d.sync.run();
    expect(r.uploaded, 1);
    expect(server.eventCount(phone), 1);
  });

  test('events the server refuses are kept locally and not resent', () async {
    final d = Device(server);
    await d.signIn(server);
    server.knownRevisions = {'rev-q1'};
    await d.answer('a1', 'q1');
    await d.answer('a2', 'q9'); // unknown to the server
    final r = await d.sync.run();
    expect((r.uploaded, r.refused), (1, 1));
    expect(await d.store.pendingCount(), 0);
    expect(await d.attemptIds(), {'a1', 'a2'}); // local history intact
    final calls = server.calls.where((c) => c == 'POST sync/events').length;
    await d.sync.run();
    expect(server.calls.where((c) => c == 'POST sync/events').length, calls);
  });

  test('expired access token is refreshed once and the call retried', () async {
    final d = Device(server);
    await d.signIn(server);
    final before = d.tokens.session!.refreshToken;
    server.expireAccessTokens();
    await d.answer('a1', 'q1');
    await d.sync.run();
    expect(d.tokens.session!.refreshToken, isNot(before));
    expect(server.calls, contains('POST auth/token/refresh'));
    expect(server.eventCount(phone), 1);
  });

  test('a revoked refresh token signs the device out', () async {
    final d = Device(server);
    await d.signIn(server);
    final stolen = d.tokens.session!.refreshToken;
    // Someone else used the refresh token first (reuse -> family revoked).
    await server.dio().post<Object?>(
      'auth/token/refresh',
      data: {'refresh_token': stolen},
      options: Options(validateStatus: (_) => true),
    );
    await server.dio().post<Object?>(
      'auth/token/refresh',
      data: {'refresh_token': stolen},
      options: Options(validateStatus: (_) => true),
    );
    server.expireAccessTokens();
    await expectLater(
      d.sync.run(),
      throwsA(
        isA<AuthException>().having(
          (e) => e.failure,
          'f',
          AuthFailure.signedOut,
        ),
      ),
    );
    expect(d.tokens.session, isNull);
  });

  test('exam sessions and plan settings sync; settings are last writer '
      'wins', () async {
    final d1 = Device(server);
    final d2 = Device(server);
    await d1.signIn(server);
    await d2.signIn(server);
    final t0 = DateTime.utc(2026, 12, 15, 9);
    await DriftExamHistoryRepository(d1.db).save(
      ExamRecord(
        id: '0193aaaa-0000-7000-8000-000000000001',
        configCode: 'theory_b',
        configVersion: 1,
        licenseCategory: 'B',
        packVersion: 2,
        questionCount: 20,
        minCorrect: 18,
        correct: 19,
        incorrect: 1,
        unanswered: 0,
        passed: true,
        endReason: ExamEndReason.submitted,
        elapsed: const Duration(minutes: 12),
        startedAt: t0,
        finishedAt: t0.add(const Duration(minutes: 12)),
      ),
    );
    final plan1 = DriftPlanRepository(d1.db, clock: () => t0);
    final plan2 = DriftPlanRepository(
      d2.db,
      clock: () => t0.add(const Duration(hours: 1)),
    );
    await plan1.save(
      LicenceCategory.b,
      const PlanSettings(startDay: 20000, dailyMinutes: 15),
    );
    await plan2.save(
      LicenceCategory.b,
      const PlanSettings(startDay: 20000, dailyMinutes: 30),
    );
    await d1.sync.run();
    await d2.sync.run();
    await d1.sync.run();
    final exams2 = await DriftExamHistoryRepository(d2.db).list();
    expect(exams2.single.correct, 19);
    // d2 changed the plan later, so both devices end with 30 minutes.
    expect((await plan1.load(LicenceCategory.b))!.dailyMinutes, 30);
    expect((await plan2.load(LicenceCategory.b))!.dailyMinutes, 30);
  });

  group('progress reset', () {
    final resetAt = DateTime.utc(2026, 12, 15, 11);

    test('clears this device and, through sync, the other one', () async {
      final d1 = Device(server);
      final d2 = Device(server);
      await d1.signIn(server);
      await d2.signIn(server);
      final plan1 = DriftPlanRepository(d1.db, clock: () => DateTime.utc(2026));
      await plan1.save(
        LicenceCategory.b,
        const PlanSettings(startDay: 20000, dailyMinutes: 15),
      );
      final saved = DriftSavedQuestionsRepository(d1.db);
      await saved.setSaved('q1', saved: true);
      await d1.answer('a1', 'q1');
      await d1.sync.run();
      await d2.sync.run();
      await d2.answer('a2', 'q2'); // offline, before the reset

      await d1.store.resetProgress(resetAt, everywhere: true);
      expect(await d1.attemptIds(), isEmpty);
      expect(await plan1.load(LicenceCategory.b), isNull);
      expect(await saved.ids(), ['q1']);

      await d1.sync.run();
      await d2.sync.run();
      expect(await d2.attemptIds(), isEmpty);
      expect(await DriftPlanRepository(d2.db).load(LicenceCategory.b), isNull);
      expect(await DriftSavedQuestionsRepository(d2.db).ids(), ['q1']);

      // The fake server still returns a2: it must not come back here.
      await d1.sync.run();
      expect(await d1.attemptIds(), isEmpty);
    });

    test('answers given after the reset are kept', () async {
      final d1 = Device(server);
      final d2 = Device(server);
      await d1.signIn(server);
      await d2.signIn(server);
      await d1.store.resetProgress(
        DateTime.utc(2026, 12, 15, 10, 5),
        everywhere: true,
      );
      await d2.answer('a4', 'q1'); // 10:04, erased
      await d2.answer('a6', 'q2'); // 10:06, kept
      await d1.sync.run();
      await d2.sync.run();
      await d1.sync.run();
      expect(await d1.attemptIds(), {'a6'});
      expect(await d2.attemptIds(), {'a6'});
    });

    test('covers answers dated after "now" (clock set back)', () async {
      final d = Device(server);
      await d.answer('a9', 'q1');
      await d.store.resetProgress(DateTime.utc(2026), everywhere: true);
      final pending = await d.store.pendingSettings(10);
      expect(
        pending.single.updatedAt.toUtc(),
        DateTime.utc(2026, 12, 15, 10, 9),
      );
    });

    test("a guest's reset never erases an account", () async {
      final other = Device(server);
      await other.signIn(server);
      await other.answer('a1', 'q1');
      await other.sync.run();

      final d = Device(server);
      await d.answer('a2', 'q2');
      await d.store.resetProgress(resetAt, everywhere: false);
      expect(await d.attemptIds(), isEmpty);
      expect(await d.store.pendingCount(), 0);
      await d.signIn(server);
      await d.sync.run();
      expect(await d.attemptIds(), {'a1'});
    });

    test('a reset not uploaded before sign-out is dropped', () async {
      final d = Device(server);
      await d.answer('a1', 'q1');
      await d.store.resetProgress(resetAt, everywhere: true);
      await d.store.reset();
      expect(await d.store.pendingCount(), 0);
    });
  });

  test('sign-out revokes on the server and forgets the session', () async {
    final d = Device(server);
    await d.signIn(server);
    await d.api.signOut();
    expect(d.tokens.session, isNull);
    expect(server.calls, contains('POST auth/logout'));
    await expectLater(d.sync.run(), throwsA(isA<AuthException>()));
  });

  test('sign-out still clears the session when offline', () async {
    final d = Device(server);
    await d.signIn(server);
    server.offline = true;
    await d.api.signOut();
    expect(d.tokens.session, isNull);
  });

  test('a refused deletion confirmation does not sign the user out', () async {
    final d = Device(server);
    await d.signIn(server);
    final login = await d.api.startDeletionReauth();
    final forged = Uri.parse(
      'uz.pravago.app.dev://telegram-login?code=forged&state=${login.state}',
    );
    await expectLater(
      d.api.confirmDeletion(login, forged),
      throwsA(
        isA<AuthException>().having(
          (e) => e.failure,
          'f',
          AuthFailure.loginFailed,
        ),
      ),
    );
    expect(d.tokens.session, isNotNull);
    final again = await d.api.startDeletionReauth();
    final due = await d.api.confirmDeletion(
      again,
      server.approve(again.authorizationUrl),
    );
    expect(due, DateTime.utc(2026, 12, 27, 10));
    expect(d.tokens.session, isNull);
  });

  test('the redirect must belong to this login', () async {
    final d = Device(server);
    final login = await d.api.startTelegramLogin();
    final other = await d.api.startTelegramLogin();
    final redirect = server.approve(other.authorizationUrl);
    expect(
      () => login.codeFrom(redirect),
      throwsA(
        isA<AuthException>().having(
          (e) => e.failure,
          'f',
          AuthFailure.loginFailed,
        ),
      ),
    );
    final declined = Uri.parse(
      'x://telegram-login?error=access_denied&state=${login.state}',
    );
    expect(
      () => login.codeFrom(declined),
      throwsA(
        isA<AuthException>().having(
          (e) => e.failure,
          'f',
          AuthFailure.cancelled,
        ),
      ),
    );
  });

  test('another app holding the redirect cannot finish the login', () async {
    final victim = Device(server);
    final attacker = Device(server);
    final login = await victim.api.startTelegramLogin();
    final redirect = server.approve(login.authorizationUrl);
    // Same state and code, but the attacker does not know the verifier.
    final stolen = TelegramLogin(
      state: login.state,
      authorizationUrl: login.authorizationUrl,
      bindingVerifier: 'A' * 43,
    );
    await expectLater(
      attacker.api.completeTelegramLogin(stolen, redirect, lang: 'uz_latn'),
      throwsA(isA<AuthException>()),
    );
    expect(attacker.tokens.session, isNull);
  });

  test('phone display formatting', () {
    expect(formatUzPhone('+998901234567'), '+998 90 123 45 67');
    expect(formatUzPhone('+447700900123'), '+447700900123');
  });
}
