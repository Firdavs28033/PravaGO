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

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [KeyValues, Attempts, ExamSessions])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'pravago'));

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(attempts);
      if (from < 3) await m.createTable(examSessions);
    },
    beforeOpen: (details) async {
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_attempts_question '
        'ON attempts (question_id, answered_at)',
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
