import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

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

  /// Setting whose change time is the cut-off of the last progress reset.
  static const resetKey = 'progress.reset';
  static const _planPrefix = 'learning.plan.';
  static const _marathonPrefix = 'practice.marathon.';
  static const _updatedPrefix = 'sync.updated.';

  /// Settings that sync across devices (allow-listed on the server too).
  static bool isSyncedSetting(String key) =>
      key == resetKey ||
      key.startsWith(_planPrefix) ||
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
  /// A reset that was not uploaded is dropped, so that it can never erase the
  /// history of another account.
  Future<void> reset() async {
    await _db.deleteValue(cursorKey);
    await _db.deleteValue(lastSyncKey);
    await _db.deleteValue('$_updatedPrefix$resetKey');
    await (_db.delete(
      _db.pendingSettings,
    )..where((t) => t.key.equals(resetKey))).go();
  }

  /// Clears answers, exam results, study plans and marathon runs on this
  /// device. Saved questions and app settings stay.
  ///
  /// With [everywhere] (signed in) the reset is also queued for upload: the
  /// server and the learner's other devices then erase the same history. For
  /// a guest nothing is queued, so signing in later brings the account's
  /// history back instead of erasing it.
  Future<void> resetProgress(DateTime now, {required bool everywhere}) =>
      _db.transaction(() async {
        // An answer "from the future" (the clock was set back) is covered too.
        final last = await _latestActivity();
        final at = last != null && last.isAfter(now) ? last : now;
        await _db.delete(_db.attempts).go();
        await _db.delete(_db.examSessions).go();
        await _deleteKeys(_marathonPrefix);
        final plans = await (_db.select(
          _db.keyValues,
        )..where((t) => t.key.like('$_planPrefix%'))).get();
        await _deleteKeys(_planPrefix);
        if (everywhere) {
          for (final key in [for (final p in plans) p.key, resetKey]) {
            await recordSettingChange(
              key: key,
              value: '',
              deleted: key != resetKey,
              at: at,
              clientEventId: const Uuid().v7(),
            );
          }
        } else {
          await _deleteKeys('$_updatedPrefix$_planPrefix');
          await (_db.delete(
            _db.pendingSettings,
          )..where((t) => t.key.like('$_planPrefix%'))).go();
        }
      });

  Future<void> _deleteKeys(String prefix) =>
      (_db.delete(_db.keyValues)..where((t) => t.key.like('$prefix%'))).go();

  Future<DateTime?> _latestActivity() async {
    final a = _db.attempts.answeredAt.max();
    final e = _db.examSessions.finishedAt.max();
    final answered = await (_db.selectOnly(
      _db.attempts,
    )..addColumns([a])).map((r) => r.read(a)).getSingle();
    final finished = await (_db.selectOnly(
      _db.examSessions,
    )..addColumns([e])).map((r) => r.read(e)).getSingle();
    if (answered == null) return finished;
    if (finished == null) return answered;
    return answered.isAfter(finished) ? answered : finished;
  }

  /// Whether something that happened at [time] was erased by a reset.
  Future<bool> _erased(DateTime time) async {
    final raw = await _db.readValue('$_updatedPrefix$resetKey');
    final at = raw == null ? null : DateTime.tryParse(raw);
    return at != null && !time.isAfter(at);
  }

  /// A reset made on another device: erase what it covers here.
  Future<void> _applyRemoteReset(DateTime at) async {
    await (_db.delete(
      _db.attempts,
    )..where((t) => t.answeredAt.isSmallerOrEqualValue(at))).go();
    await (_db.delete(
      _db.examSessions,
    )..where((t) => t.finishedAt.isSmallerOrEqualValue(at))).go();
    await _deleteKeys(_marathonPrefix);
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
    final answeredAt = DateTime.parse(p['answered_at']! as String).toUtc();
    if (await _erased(answeredAt)) return false;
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
            answeredAt: answeredAt,
            syncState: const Value(SyncState.synced),
          ),
          mode: InsertMode.insertOrIgnore,
        );
    return true;
  }

  Future<bool> insertRemoteExam(Map<String, Object?> p) async {
    final id = p['id']! as String;
    final finishedAt = DateTime.parse(p['finished_at']! as String).toUtc();
    if (await _erased(finishedAt)) return false;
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
            finishedAt: finishedAt,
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
      if (key == resetKey) {
        await _applyRemoteReset(remoteAt);
      } else if (p['deleted'] == true) {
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
