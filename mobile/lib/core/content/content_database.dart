import 'package:drift/drift.dart';

/// Read-only Drift handle on a verified content pack (SQLite file built by
/// `backend/apps/content/services/pack_builder.py`).
///
/// The pack defines its own schema and sets `PRAGMA user_version` to its
/// schema version, so Drift never runs a migration and never writes to it.
/// Queries are plain SQL against the pack schema (no generated tables).
class ContentDatabase extends GeneratedDatabase {
  ContentDatabase(super.executor);

  /// Pack schema versions this app can read (mirrors PackVerifier).
  static const packSchemaVersion = 2;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  int get schemaVersion => packSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async =>
        throw StateError('Content packs are never created on the device'),
    onUpgrade: (m, from, to) async =>
        throw StateError('Unsupported content pack schema $from -> $to'),
  );

  Future<List<QueryRow>> rows(String sql, [List<Object?> args = const []]) =>
      customSelect(sql, variables: [for (final a in args) Variable(a)]).get();
}
