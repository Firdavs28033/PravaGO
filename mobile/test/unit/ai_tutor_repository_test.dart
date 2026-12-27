import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/core/db/app_database.dart';
import 'package:pravago/features/account/data/account_api.dart';
import 'package:pravago/features/account/data/token_store.dart';
import 'package:pravago/features/ai_tutor/data/ai_cache.dart';
import 'package:pravago/features/ai_tutor/data/ai_tutor_repository.dart';
import 'package:pravago/features/ai_tutor/domain/ai_models.dart';
import 'package:pravago/features/ai_tutor/presentation/ai_chat.dart';

import '../helpers/ai_samples.dart';
import '../helpers/fake_api.dart';

void main() {
  late FakeApi server;
  late MemoryAiCache cache;
  late AiTutorRepository repo;

  setUp(() {
    server = FakeApi();
    cache = MemoryAiCache();
    repo = AiTutorRepository(
      AccountApi(
        server.dio(),
        MemoryTokenStore(signIn(server)),
        platform: 'android',
      ),
      cache,
      clock: () => DateTime.utc(2026, 12, 20),
      busyDelay: Duration.zero,
    );
  });

  Future<(AiAnswer, AiQuota?)> explain([AiQuestionContext c = sampleWrong]) =>
      repo.explain(c, lang: 'uz_latn', idempotencyKey: 'key-1');

  Matcher fails(AiFailure f) =>
      throwsA(isA<AiException>().having((e) => e.failure, 'failure', f));

  test('sends only ids for an explanation and parses the answer', () async {
    server.aiExplanation = (200, explanationJson());
    final (a, quota) = await explain();
    expect(server.aiBodies.single, {
      'question_revision_id': 'rev-1',
      'lang': 'uz_latn',
      'selected_option_id': 'o-2',
    });
    expect(server.aiKeys.single, 'key-1');
    expect(a.source, AiSource.aiUnreviewed);
    expect(a.optionReasons.single.optionId, 'o-2');
    expect(a.refs.single.clause, '3');
    expect(quota!.remaining, 2);
  });

  test('a correct choice asks for the universal explanation', () async {
    server.aiExplanation = (200, explanationJson());
    await explain(
      const AiQuestionContext(
        question: sampleQuestion,
        selectedOptionId: 'o-1',
      ),
    );
    expect(server.aiBodies.single, isNot(contains('selected_option_id')));
  });

  test('static fallback for a question is reviewed text', () async {
    server.aiExplanation = (
      200,
      explanationJson(source: 'static_fallback', fallback: 'quota_exceeded'),
    );
    final (a, _) = await explain();
    expect(a.source, AiSource.reviewed);
    expect(a.fallback, AiFallback.quotaExceeded);
    expect(cache.rows, isEmpty, reason: 'a fallback must not be kept');
  });

  test('an unknown source is never shown as reviewed', () async {
    server.aiExplanation = (200, {...explanationJson(), 'source': 'new_kind'});
    expect((await explain()).$1.source, AiSource.aiUnreviewed);
  });

  test('offline shows the kept copy, else the reviewed pack text', () async {
    server.offline = true;
    final (bundled, _) = await explain();
    expect(bundled.source, AiSource.reviewed);
    expect(bundled.fallback, AiFallback.offline);
    expect(bundled.explanation, sampleQuestion.explanation);

    server
      ..offline = false
      ..aiExplanation = (200, explanationJson());
    await explain();
    expect(cache.rows.values.single, isNot(contains('quota')));
    server.offline = true;
    final (kept, _) = await explain();
    // The label survives the copy: still AI text nobody reviewed.
    expect(kept.source, AiSource.aiUnreviewed);
    expect(kept.fallback, AiFallback.offline);
  });

  test('a revision the server does not know uses the pack text', () async {
    final (a, _) = await explain();
    expect(a.source, AiSource.reviewed);
    expect(a.fallback, isNull);
  });

  test(
    'waits while the same answer is being prepared, then gives up',
    () async {
      server
        ..aiExplanation = (200, explanationJson())
        ..aiBusyTimes = 2;
      expect((await explain()).$1.source, AiSource.aiUnreviewed);
      expect(server.aiKeys, ['key-1', 'key-1', 'key-1']);
      server.aiBusyTimes = 99;
      await expectLater(explain(), fails(AiFailure.busy));
    },
  );

  test('messages: private text is not kept on the device', () async {
    server.aiMessage = (200, messageJson());
    final (a, _) = await repo.ask(
      'Kim oʻtadi?',
      lang: 'ru',
      idempotencyKey: 'k',
    );
    expect(a.answer, 'Ha, yoʻl berasiz.');
    expect(a.canReport, isTrue);
    expect(cache.rows, isEmpty);
  });

  test('errors map to failures; a broken body is a server error', () async {
    Future<void> ask() => repo.ask('x', lang: 'ru', idempotencyKey: 'k');
    server.aiMessage = (429, {'code': 'throttled'});
    await expectLater(ask(), fails(AiFailure.rateLimited));
    server.aiMessage = (500, null);
    await expectLater(ask(), fails(AiFailure.server));
    server.aiMessage = (200, {'source': 'ai_unreviewed'});
    await expectLater(ask(), fails(AiFailure.server));
    server.offline = true;
    await expectLater(ask(), fails(AiFailure.network));
  });

  test('chat: a retry reuses the idempotency key', () async {
    var n = 0;
    final chat = AiChat(
      repository: repo,
      lang: 'uz_latn',
      newId: () => 'turn-${++n}',
    );
    server.aiMessage = (500, null);
    await chat.send('  Savol  ');
    expect(chat.turns.single.failure, AiFailure.server);
    server.aiMessage = (200, messageJson());
    await chat.retry(chat.turns.single);
    expect(chat.turns.single.answer, isNotNull);
    expect(server.aiKeys, ['turn-1', 'turn-1']);
    expect(server.aiBodies.last['message'], 'Savol');
    chat.dispose();
  });

  test('chat: a guest gets local text and no request is made', () async {
    final chat = AiChat(repository: repo, lang: 'uz_latn', about: sampleWrong);
    await chat.explain(signedIn: false);
    expect(chat.turns.single.answer!.source, AiSource.reviewed);
    expect(server.calls, isEmpty);
    chat.dispose();
  });

  test('device cache keeps only the newest rows', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final store = DriftAiCache(db, maxRows: 2);
    for (var i = 0; i < 3; i++) {
      await store.write('k$i', 'v$i', DateTime.utc(2026, 12, 20, i));
    }
    expect(await store.read('k0'), isNull);
    expect(await store.read('k2'), 'v2');
    await store.write('k2', 'new', DateTime.utc(2026, 12, 21));
    expect(await store.read('k2'), 'new');
    await db.close();
  });
}
