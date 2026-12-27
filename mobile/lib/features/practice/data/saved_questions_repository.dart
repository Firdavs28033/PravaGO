import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/db/app_database.dart';
import '../../account/data/sync_store.dart';

/// Questions the learner bookmarked, keyed by the stable question id.
abstract interface class SavedQuestionsRepository {
  /// Most recently saved first.
  Future<List<String>> ids();
  Future<void> setSaved(String questionId, {required bool saved});
}

/// One key-value row per saved question (`saved.<question id>` -> time).
/// Each one syncs as its own last-writer-wins setting, so saving different
/// questions on two devices never conflicts.
class DriftSavedQuestionsRepository implements SavedQuestionsRepository {
  DriftSavedQuestionsRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  static const keyPrefix = 'saved.';

  @override
  Future<List<String>> ids() async {
    final rows =
        await (_db.select(_db.keyValues)
              ..where((t) => t.key.like('$keyPrefix%'))
              ..orderBy([
                (t) => OrderingTerm.desc(t.value),
                (t) => OrderingTerm.asc(t.key),
              ]))
            .get();
    return [for (final r in rows) r.key.substring(keyPrefix.length)];
  }

  @override
  Future<void> setSaved(String questionId, {required bool saved}) =>
      _db.transaction(() async {
        final key = '$keyPrefix$questionId';
        final now = _clock();
        final value = saved ? now.toUtc().toIso8601String() : '';
        if (saved) {
          await _db.writeValue(key, value);
        } else {
          await _db.deleteValue(key);
        }
        await SyncStore(_db).recordSettingChange(
          key: key,
          value: value,
          deleted: !saved,
          at: now,
          clientEventId: const Uuid().v7(),
        );
      });
}

/// In-memory implementation for widget tests and previews.
class MemorySavedQuestionsRepository implements SavedQuestionsRepository {
  final List<String> _ids = [];

  @override
  Future<List<String>> ids() async => [..._ids];

  @override
  Future<void> setSaved(String questionId, {required bool saved}) async {
    _ids.remove(questionId);
    if (saved) _ids.insert(0, questionId);
  }
}
