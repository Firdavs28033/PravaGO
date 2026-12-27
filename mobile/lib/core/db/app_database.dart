import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Small key-value table for local preferences.
class KeyValues extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// One answered question. Rows are append-only and reference the immutable
/// content revision and option the learner actually saw, so history stays
/// correct after the content is corrected (docs/DATABASE_SCHEMA.md).
class Attempts extends Table {
  /// UUIDv7 generated on the device; idempotency key for a later sync.
  TextColumn get clientEventId => text()();
  TextColumn get sessionId => text()();

  /// `topic`, `ticket` or `mistakes`.
  TextColumn get mode => text()();

  /// Topic or ticket id the session was started from (empty for mistakes).
  TextColumn get sourceId => text()();
  TextColumn get questionId => text()();
  TextColumn get revisionId => text()();
  TextColumn get topicId => text()();
  TextColumn get selectedOptionId => text()();
  BoolColumn get isCorrect => boolean()();
  IntColumn get packVersion => integer()();
  IntColumn get responseMs => integer()();
  DateTimeColumn get answeredAt => dateTime()();

  /// Outbox state: 0 = not uploaded yet, 1 = on the server (uploaded or
  /// pulled from another device), 2 = refused by the server (never retried).
  IntColumn get syncState => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {clientEventId};
}

/// One exam-simulator run. Stores the exact config version used (FR-T-3a)
/// so history stays interpretable after rules change.
class ExamSessions extends Table {
  TextColumn get id => text()(); // UUIDv7
  TextColumn get configCode => text()();
  IntColumn get configVersion => integer()();
  TextColumn get licenseCategory => text()();
  IntColumn get packVersion => integer()();
  IntColumn get questionCount => integer()();
  IntColumn get minCorrect => integer()();
  IntColumn get correct => integer()();
  IntColumn get incorrect => integer()();
  IntColumn get unanswered => integer()();
  BoolColumn get passed => boolean()();

  /// `submitted` or `timeUp`.
  TextColumn get endReason => text()();
  IntColumn get elapsedSec => integer()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime()();

  /// Outbox state, as in [Attempts.syncState].
  IntColumn get syncState => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Latest not-yet-uploaded change of a synced setting (last writer wins on
/// the server, so only the newest local change per key is kept).
class PendingSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  BoolColumn get deleted => boolean()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get clientEventId => text()(); // UUIDv7

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Explanations already seen, for reading offline. Shared texts only; the
/// learner's own AI messages are never stored on the device.
class AiCache extends Table {
  TextColumn get cacheKey => text()();
  TextColumn get payload => text()();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {cacheKey};
}

@DriftDatabase(
  tables: [KeyValues, Attempts, ExamSessions, PendingSettings, AiCache],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'pravago'));

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(attempts);
      if (from < 3) await m.createTable(examSessions);
      if (from < 4) {
        // Tables created above already have the column.
        if (from >= 2) await m.addColumn(attempts, attempts.syncState);
        if (from >= 3) await m.addColumn(examSessions, examSessions.syncState);
        await m.createTable(pendingSettings);
      }
      if (from < 5) await m.createTable(aiCache);
    },
    beforeOpen: (details) async {
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_attempts_question '
        'ON attempts (question_id, answered_at)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_attempts_sync ON attempts (sync_state)',
      );
    },
  );

  Future<String?> readValue(String key) async {
    final row = await (select(
      keyValues,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<Map<String, String>> readAll() async {
    final rows = await select(keyValues).get();
    return {for (final r in rows) r.key: r.value};
  }

  Future<void> writeValue(String key, String value) => into(
    keyValues,
  ).insertOnConflictUpdate(KeyValuesCompanion.insert(key: key, value: value));

  Future<void> deleteValue(String key) =>
      (delete(keyValues)..where((t) => t.key.equals(key))).go();
}
