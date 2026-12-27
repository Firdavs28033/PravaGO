import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/core/db/app_database.dart';
import 'package:pravago/features/account/data/sync_store.dart';

/// Schema 3 (Phase 3/4) -> 4 (Phase 5 outbox) -> 5 (Phase 6 AI cache): existing history is kept and
/// becomes "pending upload".
void main() {
  test(
    'v3 database upgrades to the current version with history pending sync',
    () async {
      const v3 = '''
        CREATE TABLE key_values (key TEXT NOT NULL, value TEXT NOT NULL,
          PRIMARY KEY (key));
        CREATE TABLE attempts (client_event_id TEXT NOT NULL,
          session_id TEXT NOT NULL, mode TEXT NOT NULL,
          source_id TEXT NOT NULL, question_id TEXT NOT NULL,
          revision_id TEXT NOT NULL, topic_id TEXT NOT NULL,
          selected_option_id TEXT NOT NULL,
          is_correct INTEGER NOT NULL CHECK (is_correct IN (0, 1)),
          pack_version INTEGER NOT NULL, response_ms INTEGER NOT NULL,
          answered_at INTEGER NOT NULL, PRIMARY KEY (client_event_id));
        CREATE TABLE exam_sessions (id TEXT NOT NULL,
          config_code TEXT NOT NULL, config_version INTEGER NOT NULL,
          license_category TEXT NOT NULL, pack_version INTEGER NOT NULL,
          question_count INTEGER NOT NULL, min_correct INTEGER NOT NULL,
          correct INTEGER NOT NULL, incorrect INTEGER NOT NULL,
          unanswered INTEGER NOT NULL,
          passed INTEGER NOT NULL CHECK (passed IN (0, 1)),
          end_reason TEXT NOT NULL, elapsed_sec INTEGER NOT NULL,
          started_at INTEGER NOT NULL, finished_at INTEGER NOT NULL,
          PRIMARY KEY (id));
        INSERT INTO attempts VALUES ('a1', 's1', 'topic', 't1', 'q1', 'r1',
          't1', 'o1', 1, 2, 1200, 1765792800);
        INSERT INTO exam_sessions VALUES ('e1', 'theory_b', 1, 'B', 2, 20, 18,
          18, 2, 0, 1, 'submitted', 900, 1765792800, 1765793700);
        PRAGMA user_version = 3;
      ''';
      final db = AppDatabase(
        NativeDatabase.memory(setup: (raw) => raw.execute(v3)),
      );
      final attempts = await db.select(db.attempts).get();
      expect(attempts.single.clientEventId, 'a1');
      expect(attempts.single.syncState, SyncState.pending);
      expect((await db.select(db.examSessions).get()).single.syncState, 0);
      expect(await db.select(db.pendingSettings).get(), isEmpty);
      expect(await SyncStore(db).pendingCount(), 2);
      // Schema 5 (Phase 6): explanations kept for reading offline.
      expect(await db.select(db.aiCache).get(), isEmpty);
      await db.close();
    },
  );
}
