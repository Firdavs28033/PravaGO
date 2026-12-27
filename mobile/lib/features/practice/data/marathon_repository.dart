import '../../../core/db/app_database.dart';
import '../../settings/domain/app_settings.dart';

/// Id of the current marathon run per licence category. Answers are stored
/// as normal attempts with this id as their source, so progress survives
/// closing the app at any question.
abstract interface class MarathonRepository {
  Future<String?> runId(LicenceCategory category);
  Future<void> start(LicenceCategory category, String runId);
}

class DriftMarathonRepository implements MarathonRepository {
  DriftMarathonRepository(this._db);

  final AppDatabase _db;

  static String _key(LicenceCategory c) => 'practice.marathon.${c.code}';

  @override
  Future<String?> runId(LicenceCategory category) =>
      _db.readValue(_key(category));

  @override
  Future<void> start(LicenceCategory category, String runId) =>
      _db.writeValue(_key(category), runId);
}

/// In-memory implementation for widget tests and previews.
class MemoryMarathonRepository implements MarathonRepository {
  final Map<LicenceCategory, String> runs = {};

  @override
  Future<String?> runId(LicenceCategory category) async => runs[category];

  @override
  Future<void> start(LicenceCategory category, String runId) async =>
      runs[category] = runId;
}
