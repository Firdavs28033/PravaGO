import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/core/db/app_database.dart';
import 'package:pravago/features/practice/data/attempts_repository.dart';
import 'package:pravago/features/practice/domain/content.dart';

AttemptRecord _a(
  String id,
  String question, {
  required bool ok,
  int minute = 0,
  String topic = 't1',
  PracticeMode mode = PracticeMode.topic,
  String source = 't1',
  String session = 's1',
}) => AttemptRecord(
  clientEventId: id,
  sessionId: session,
  mode: mode,
  sourceId: source,
  questionId: question,
  revisionId: 'rev-$question',
  topicId: topic,
  selectedOptionId: 'opt-$id',
  isCorrect: ok,
  packVersion: 1,
  responseMs: 1200,
  answeredAt: DateTime.utc(2026, 12, 15, 10, minute),
);

void main() {
  for (final (name, make) in <(String, AttemptsRepository Function())>[
    (
      'drift',
      () => DriftAttemptsRepository(AppDatabase(NativeDatabase.memory())),
    ),
    ('memory', MemoryAttemptsRepository.new),
  ]) {
    group(name, () {
      late AttemptsRepository repo;
      setUp(() => repo = make());

      test('recording is idempotent per client event id', () async {
        await repo.record(_a('e1', 'q1', ok: false));
        await repo.record(_a('e1', 'q1', ok: false));
        expect(await repo.mistakeQuestionIds(), ['q1']);
        expect((await repo.topicProgress())['t1']!.answered, 1);
      });

      test('mistakes follow the latest answer', () async {
        await repo.record(_a('e1', 'q1', ok: false, minute: 1));
        await repo.record(_a('e2', 'q2', ok: false, minute: 2));
        await repo.record(_a('e3', 'q3', ok: true, minute: 3));
        await repo.record(_a('e4', 'q1', ok: true, minute: 4));
        expect(await repo.mistakeQuestionIds(), ['q2']);
        final p = (await repo.topicProgress())['t1']!;
        expect((p.answered, p.correct), (3, 2));
      });

      test('best ticket score is the best session', () async {
        for (var i = 0; i < 5; i++) {
          await repo.record(
            _a(
              'a$i',
              'q$i',
              ok: i < 3,
              mode: PracticeMode.ticket,
              source: 'T1',
            ),
          );
          await repo.record(
            _a(
              'b$i',
              'q$i',
              ok: i < 4,
              minute: 10,
              mode: PracticeMode.ticket,
              source: 'T1',
              session: 's2',
            ),
          );
        }
        expect(await repo.bestTicketScores(), {'T1': 4});
      });
    });
  }

  test('schema v1 databases are upgraded with the attempts table', () async {
    final executor = NativeDatabase.memory(
      setup: (db) {
        db
          ..execute(
            'CREATE TABLE key_values (key TEXT NOT NULL PRIMARY KEY, '
            'value TEXT NOT NULL)',
          )
          ..execute("INSERT INTO key_values VALUES ('settings.language', 'ru')")
          ..execute('PRAGMA user_version = 1');
      },
    );
    final db = AppDatabase(executor);
    addTearDown(db.close);
    expect(await db.readValue('settings.language'), 'ru');
    final repo = DriftAttemptsRepository(db);
    await repo.record(_a('e1', 'q1', ok: false));
    expect(await repo.mistakeQuestionIds(), ['q1']);
    final v = await db.customSelect('PRAGMA user_version').getSingle();
    expect(v.read<int>('user_version'), 2);
  });
}
