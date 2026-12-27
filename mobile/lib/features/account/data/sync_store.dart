import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../practice/data/saved_questions_repository.dart';
import '../../practice/domain/content.dart';

/// Outbox states stored in `attempts.sync_state` / `exam_sessions.sync_state`.
abstract final class SyncState {
  static const pending = 0;
  static const synced = 1;
  static const rejected = 2;
}

/// Local side of sync: pending outbox events, remote events from other
/// devices, and the pull cursor. Settings use last-writer-wins by the time
/// of the change (`sync.updated.<key>` holds the local change time).
class SyncStore {
  SyncStore(this._db);

  final AppDatabase _db;

  static const cursorKey = 'sync.cursor';
  static const lastSyncKey = 'sync.last_at';
  static const _updatedPrefix = 'sync.updated.';

  /// Settings that sync across devices (allow-listed on the server too).
  static bool isSyncedSetting(String key) =>
      key.startsWith('learning.plan.') ||
      key.startsWith(DriftSavedQuestionsRepository.keyPrefix);

  Future<int> cursor() async =>
      int.tryParse(await _db.readValue(cursorKey) ?? '') ?? 0;

  Future<void> setCursor(int value) => _db.writeValue(cursorKey, '$value');

  Future<DateTime?> lastSyncAt() async {
    final v = await _db.readValue(lastSyncKey);
    return v == null ? null : DateTime.tryParse(v);
  }

  Future<void> setLastSyncAt(DateTime at) =>
      _db.writeValue(lastSyncKey, at.toUtc().toIso8601String());

  /// Forget the cursor (sign-out): the next account pulls from the start.
  Future<void> reset() async {
    await _db.deleteValue(cursorKey);
    await _db.deleteValue(lastSyncKey);
  }

  Future<int> pendingCount() async {
    final a = await (_db.select(
      _db.attempts,
    )..where((t) => t.syncState.equals(SyncState.pending))).get();
    final e = await (_db.select(
      _db.examSessions,
    )..where((t) => t.syncState.equals(SyncState.pending))).get();
    final s = await _db.select(_db.pendingSettings).get();
    return a.length + e.length + s.length;
  }

  Future<List<Attempt>> pendingAttempts(int limit) =>
      (_db.select(_db.attempts)
            ..where((t) => t.syncState.equals(SyncState.pending))
            ..orderBy([(t) => OrderingTerm.asc(t.answeredAt)])
            ..limit(limit))
          .get();

  Future<List<ExamSession>> pendingExams(int limit) =>
      (_db.select(_db.examSessions)
            ..where((t) => t.syncState.equals(SyncState.pending))
            ..orderBy([(t) => OrderingTerm.asc(t.finishedAt)])
            ..limit(limit))
          .get();

  Future<List<PendingSetting>> pendingSettings(int limit) =>
      (_db.select(_db.pendingSettings)..limit(limit)).get();

  /// Applies the server's per-event verdicts.
  Future<void> markResults(Map<String, int> stateById) =>
      _db.transaction(() async {
        for (final MapEntry(key: id, value: state) in stateById.entries) {
          await (_db.update(_db.attempts)
                ..where((t) => t.clientEventId.equals(id)))
              .write(AttemptsCompanion(syncState: Value(state)));
          await (_db.update(_db.examSessions)..where((t) => t.id.equals(id)))
              .write(ExamSessionsCompanion(syncState: Value(state)));
          await (_db.delete(
            _db.pendingSettings,
          )..where((t) => t.clientEventId.equals(id))).go();
        }
      });

  /// Records a local change of a synced setting for upload.
  Future<void> recordSettingChange({
    required String key,
    required String value,
    required bool deleted,
    required DateTime at,
    required String clientEventId,
  }) async {
    await _db
        .into(_db.pendingSettings)
        .insertOnConflictUpdate(
          PendingSettingsCompanion.insert(
            key: key,
            value: value,
            deleted: deleted,
            updatedAt: at.toUtc(),
            clientEventId: clientEventId,
          ),
        );
    await _db.writeValue('$_updatedPrefix$key', at.toUtc().toIso8601String());
  }

  /// Inserts an answer made on another device (no-op if already present).
  Future<bool> insertRemoteAttempt(
    String clientEventId,
    Map<String, Object?> p, {
    required bool isCorrect,
  }) async {
    final mode = PracticeMode.values.asNameMap()[p['mode']];
    if (mode == null) return false;
    final exists = await (_db.select(
      _db.attempts,
    )..where((t) => t.clientEventId.equals(clientEventId))).getSingleOrNull();
    if (exists != null) return false;
    await _db
        .into(_db.attempts)
        .insert(
          AttemptsCompanion.insert(
            clientEventId: clientEventId,
            sessionId: p['session_id']! as String,
            mode: mode.name,
            sourceId: p['source_id']! as String,
            questionId: p['question_id']! as String,
            revisionId: p['revision_id']! as String,
            topicId: p['topic_id']! as String,
            selectedOptionId: (p['selected_option_id'] as String?) ?? '',
            isCorrect: isCorrect,
            packVersion: p['pack_version']! as int,
            responseMs: p['response_ms']! as int,
            answeredAt: DateTime.parse(p['answered_at']! as String).toUtc(),
            syncState: const Value(SyncState.synced),
          ),
          mode: InsertMode.insertOrIgnore,
        );
    return true;
  }

  Future<bool> insertRemoteExam(Map<String, Object?> p) async {
    final id = p['id']! as String;
    final exists = await (_db.select(
      _db.examSessions,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (exists != null) return false;
    await _db
        .into(_db.examSessions)
        .insert(
          ExamSessionsCompanion.insert(
            id: id,
            configCode: p['config_code']! as String,
            configVersion: p['config_version']! as int,
            licenseCategory: p['license_category']! as String,
            packVersion: p['pack_version']! as int,
            questionCount: p['question_count']! as int,
            minCorrect: p['min_correct']! as int,
            correct: p['correct']! as int,
            incorrect: p['incorrect']! as int,
            unanswered: p['unanswered']! as int,
            passed: (p['correct']! as int) >= (p['min_correct']! as int),
            endReason: p['end_reason']! as String,
            elapsedSec: p['elapsed_sec']! as int,
            startedAt: DateTime.parse(p['started_at']! as String).toUtc(),
            finishedAt: DateTime.parse(p['finished_at']! as String).toUtc(),
            syncState: const Value(SyncState.synced),
          ),
          mode: InsertMode.insertOrIgnore,
        );
    return true;
  }

  /// Applies a setting from the server if it is newer than the local one.
  Future<bool> applyRemoteSetting(Map<String, Object?> p) async {
    final key = p['key'];
    if (key is! String || !isSyncedSetting(key)) return false;
    final remoteAt = DateTime.parse(p['updated_at']! as String).toUtc();
    final localRaw = await _db.readValue('$_updatedPrefix$key');
    final localAt = localRaw == null ? null : DateTime.tryParse(localRaw);
    if (localAt != null && !remoteAt.isAfter(localAt)) return false;
    await _db.transaction(() async {
      if (p['deleted'] == true) {
        await _db.deleteValue(key);
      } else {
        await _db.writeValue(key, p['value']! as String);
      }
      await _db.writeValue('$_updatedPrefix$key', remoteAt.toIso8601String());
      await (_db.delete(
        _db.pendingSettings,
      )..where((t) => t.key.equals(key))).go();
    });
    return true;
  }
}
