import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/core/db/app_database.dart';
import 'package:pravago/features/exam/data/exam_history_repository.dart';
import 'package:pravago/features/exam/domain/exam_session.dart';

ExamRecord _r(
  String id,
  int minute, {
  ExamEndReason endReason = ExamEndReason.submitted,
}) => ExamRecord(
  id: id,
  configCode: 'theory_b',
  configVersion: 1,
  licenseCategory: 'B',
  packVersion: 2,
  questionCount: 20,
  minCorrect: 18,
  correct: 18,
  incorrect: 1,
  unanswered: 1,
  passed: true,
  endReason: endReason,
  elapsed: const Duration(seconds: 1500),
  startedAt: DateTime.utc(2026, 12, 15, 9),
  finishedAt: DateTime.utc(2026, 12, 15, 9, minute),
);

void main() {
  for (final (name, make) in <(String, ExamHistoryRepository Function())>[
    (
      'drift',
      () => DriftExamHistoryRepository(AppDatabase(NativeDatabase.memory())),
    ),
    ('memory', MemoryExamHistoryRepository.new),
  ]) {
    test('$name: saves once and lists newest first', () async {
      final repo = make();
      await repo.save(_r('a', 10));
      await repo.save(_r('b', 30, endReason: ExamEndReason.timeUp));
      await repo.save(_r('a', 10)); // idempotent
      await repo.save(_r('c', 5, endReason: ExamEndReason.mistakeLimit));
      final list = await repo.list();
      expect([for (final r in list) r.id], ['b', 'a', 'c']);
      expect(list.last.endReason, ExamEndReason.mistakeLimit);
      final b = list.first;
      expect(b.endReason, ExamEndReason.timeUp);
      expect(b.elapsed, const Duration(seconds: 1500));
      expect(
        (b.correct, b.incorrect, b.unanswered, b.passed),
        (18, 1, 1, true),
      );
      expect(b.score, 0.9);
      expect(b.configCode, 'theory_b');
      expect(
        b.finishedAt.isAtSameMomentAs(DateTime.utc(2026, 12, 15, 9, 30)),
        isTrue,
      );
    });
  }

  test(
    'schema v2 databases are upgraded with the exam sessions table',
    () async {
      final dir = Directory.systemTemp.createTempSync('pg_db_v2');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/app.sqlite');

      // Build a genuine v2 database: current schema minus exam_sessions
      // and minus the schema-4 outbox additions.
      final fresh = AppDatabase(NativeDatabase(file));
      await fresh.writeValue('settings.language', 'ru');
      await fresh.customStatement('DROP TABLE exam_sessions');
      await fresh.customStatement('DROP TABLE pending_settings');
      await fresh.customStatement('DROP INDEX idx_attempts_sync');
      await fresh.customStatement(
        'ALTER TABLE attempts DROP COLUMN sync_state',
      );
      await fresh.customStatement('PRAGMA user_version = 2');
      await fresh.close();

      final db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);
      expect(await db.readValue('settings.language'), 'ru');
      final repo = DriftExamHistoryRepository(db);
      await repo.save(_r('a', 5));
      expect((await repo.list()).single.id, 'a');
      final v = await db.customSelect('PRAGMA user_version').getSingle();
      expect(v.read<int>('user_version'), 4);
    },
  );
}
