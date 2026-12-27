import '../../../core/db/app_database.dart';

/// Explanations already seen, kept for reading offline (FR-OFF-3). Only
/// texts shared by all learners are stored here, never the learner's own
/// messages.
abstract interface class AiCacheStore {
  Future<String?> read(String key);
  Future<void> write(String key, String payload, DateTime now);
}

class DriftAiCache implements AiCacheStore {
  DriftAiCache(this._db, {this.maxRows = 200});

  final AppDatabase _db;
  final int maxRows;

  @override
  Future<String?> read(String key) async {
    final row = await (_db.select(
      _db.aiCache,
    )..where((t) => t.cacheKey.equals(key))).getSingleOrNull();
    return row?.payload;
  }

  @override
  Future<void> write(String key, String payload, DateTime now) =>
      _db.transaction(() async {
        await _db
            .into(_db.aiCache)
            .insertOnConflictUpdate(
              AiCacheCompanion.insert(
                cacheKey: key,
                payload: payload,
                fetchedAt: now,
              ),
            );
        await _db.customStatement(
          'DELETE FROM ai_cache WHERE cache_key NOT IN '
          '(SELECT cache_key FROM ai_cache ORDER BY fetched_at DESC LIMIT ?)',
          [maxRows],
        );
      });
}

class MemoryAiCache implements AiCacheStore {
  final Map<String, String> rows = {};

  @override
  Future<String?> read(String key) async => rows[key];

  @override
  Future<void> write(String key, String payload, DateTime now) async =>
      rows[key] = payload;
}
