import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/core/db/app_database.dart';
import 'package:pravago/features/account/data/account_api.dart';
import 'package:pravago/features/account/data/sync_service.dart';
import 'package:pravago/features/account/data/sync_store.dart';
import 'package:pravago/features/account/data/token_store.dart';
import 'package:pravago/features/practice/data/attempts_repository.dart';
import 'package:pravago/features/practice/data/saved_questions_repository.dart';
import 'package:pravago/features/practice/domain/content.dart';
import 'package:pravago/features/practice/domain/question_order.dart';

import '../helpers/fake_api.dart';

AttemptRecord attempt(
  int n,
  String question, {
  bool correct = true,
  PracticeMode mode = PracticeMode.marathon,
  String source = 'run-1',
}) => AttemptRecord(
  clientEventId: 'e${n.toString().padLeft(4, '0')}',
  sessionId: 's',
  mode: mode,
  sourceId: source,
  questionId: question,
  revisionId: 'r-$question',
  topicId: 't',
  selectedOptionId: 'o',
  isCorrect: correct,
  packVersion: 3,
  responseMs: 1000,
  answeredAt: DateTime.utc(2026, 12, 20, 10, 0, n),
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  group('attempt queries (Drift and in-memory agree)', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('latestAnswers and runResults', () async {
      for (final repo in <AttemptsRepository>[
        DriftAttemptsRepository(db),
        MemoryAttemptsRepository(),
      ]) {
        await repo.record(attempt(1, 'a', correct: false));
        await repo.record(attempt(2, 'b'));
        await repo.record(attempt(3, 'a', source: 'run-2'));
        await repo.record(attempt(4, 'b', correct: false, source: 'run-2'));
        await repo.record(attempt(5, 'c', mode: PracticeMode.topic));

        final latest = await repo.latestAnswers();
        expect(latest['a']!.correct, isTrue);
        expect(latest['b']!.correct, isFalse);
        expect(
          latest['b']!.at.isAtSameMomentAs(
            DateTime.utc(2026, 12, 20, 10, 0, 4),
          ),
          isTrue,
        );
        expect(await repo.runResults(PracticeMode.marathon, 'run-1'), {
          'a': false,
          'b': true,
        });
      }
    });
  });

  group('short topic test', () {
    test('new first, then wrong, then answered longest ago', () {
      final t = DateTime.utc(2026, 12, 1);
      final picked = pickForTopicTest(
        ['q1', 'q2', 'q3', 'q4', 'q5'],
        {
          'q1': (correct: true, at: t.add(const Duration(days: 2))),
          'q2': (correct: true, at: t),
          'q4': (correct: false, at: t.add(const Duration(days: 5))),
        },
        4,
      );
      expect(picked, ['q3', 'q5', 'q4', 'q2']);
    });

    test('asking for more than there is returns everything', () {
      expect(pickForTopicTest(['a', 'b'], const {}, 10), ['a', 'b']);
    });
  });

  group('marathon', () {
    final ids = [for (var i = 0; i < 120; i++) 'q${i.toString().padLeft(3)}'];

    MarathonState state(Map<String, bool> results, {String? run = 'run-1'}) =>
        MarathonState.compute(runId: run, questionIds: ids, results: results);

    test('legs cover every question exactly once', () {
      final results = <String, bool>{};
      final legs = <int>[];
      while (!state(results).finished) {
        final leg = state(results).nextLeg;
        legs.add(leg.length);
        for (final id in leg) {
          expect(results.containsKey(id), isFalse);
          results[id] = true;
        }
      }
      expect(legs, [50, 50, 20]);
      expect(results.keys.toSet(), ids.toSet());
      expect(state(results).correct, 120);
    });

    test('order is fixed within a run and differs between runs', () {
      expect(state(const {}).remaining, state(const {}).remaining);
      expect(
        state(const {}).remaining,
        isNot(state(const {}, run: 'run-2').remaining),
      );
      // Stopping mid-leg continues with the next question of the same order.
      final order = state(const {}).remaining;
      expect(state({order[0]: true, order[1]: false}).nextLeg.first, order[2]);
    });

    test('questions removed from the bank do not count', () {
      final s = state({'gone': true, ids.first: false});
      expect((s.total, s.answered, s.correct), (120, 1, 0));
    });

    test('not started without a run', () {
      final s = state(const {}, run: null);
      expect((s.started, s.finished, s.total), (false, false, 120));
    });
  });

  group('saved questions', () {
    const q1 = '6b1f8f0e-1111-4a3b-9c1d-000000000001';
    const q2 = '6b1f8f0e-1111-4a3b-9c1d-000000000002';
    var clock = DateTime.utc(2026, 12, 20, 10);

    (AppDatabase, DriftSavedQuestionsRepository) device() {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      return (db, DriftSavedQuestionsRepository(db, clock: () => clock));
    }

    void tick() => clock = clock.add(const Duration(minutes: 1));

    test('newest first; removing works; other keys are ignored', () async {
      final (db, repo) = device();
      await db.writeValue('learning.plan.B', '{}');
      await repo.setSaved(q1, saved: true);
      tick();
      await repo.setSaved(q2, saved: true);
      expect(await repo.ids(), [q2, q1]);
      tick();
      await repo.setSaved(q2, saved: false);
      expect(await repo.ids(), [q1]);
    });

    test('two devices converge, including a removal', () async {
      final server = FakeApi();
      Future<(DriftSavedQuestionsRepository, SyncService)> signedIn() async {
        final (db, repo) = device();
        final tokens = MemoryTokenStore();
        final api = AccountApi(server.dio(), tokens, platform: 'android');
        final login = await api.startTelegramLogin();
        await api.completeTelegramLogin(
          login,
          server.approve(login.authorizationUrl),
          lang: 'uz_latn',
        );
        return (repo, SyncService(api, SyncStore(db), clock: () => clock));
      }

      final (repoA, syncA) = await signedIn();
      final (repoB, syncB) = await signedIn();
      await repoA.setSaved(q1, saved: true);
      tick();
      await repoB.setSaved(q2, saved: true);
      await syncA.run();
      await syncB.run();
      await syncA.run();
      expect(await repoA.ids(), [q2, q1]);
      expect(await repoB.ids(), [q2, q1]);
      tick();
      await repoB.setSaved(q1, saved: false);
      await syncB.run();
      await syncA.run();
      expect(await repoA.ids(), [q2]);
    });
  });
}
