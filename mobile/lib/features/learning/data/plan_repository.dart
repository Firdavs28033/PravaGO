import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../../core/db/app_database.dart';
import '../../account/data/sync_store.dart';
import '../../settings/domain/app_settings.dart';

/// The learner's study-plan choices for one licence category. The plan's
/// tasks are not stored: they are regenerated from these settings and the
/// attempt log each day (missed days are re-planned, never punished).
@immutable
class PlanSettings {
  const PlanSettings({
    required this.startDay,
    required this.dailyMinutes,
    this.examDay,
    this.configVersion = 1,
  });

  /// Local epoch day the plan started on.
  final int startDay;

  /// Optional target exam day (local epoch day).
  final int? examDay;
  final int dailyMinutes;

  /// LearningConfig version the plan was created with.
  final int configVersion;

  Map<String, Object?> toJson() => {
    'start': startDay,
    'exam': examDay,
    'minutes': dailyMinutes,
    'config': configVersion,
  };

  static PlanSettings? fromJson(String? raw) {
    if (raw == null) return null;
    try {
      final m = jsonDecode(raw) as Map<String, Object?>;
      return PlanSettings(
        startDay: m['start']! as int,
        examDay: m['exam'] as int?,
        dailyMinutes: m['minutes']! as int,
        configVersion: (m['config'] as int?) ?? 1,
      );
    } on Object {
      return null; // corrupted value: behave as "no plan"
    }
  }
}

/// Plan settings and the placement-test flag, kept in the key-value table.
abstract interface class PlanRepository {
  Future<PlanSettings?> load(LicenceCategory category);
  Future<void> save(LicenceCategory category, PlanSettings settings);
  Future<void> clear(LicenceCategory category);
}

/// Plan settings sync across the learner's devices (last writer wins), so
/// every change is also recorded in the sync outbox.
class DriftPlanRepository implements PlanRepository {
  DriftPlanRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  static String _key(LicenceCategory c) => 'learning.plan.${c.code}';

  @override
  Future<PlanSettings?> load(LicenceCategory category) async =>
      PlanSettings.fromJson(await _db.readValue(_key(category)));

  @override
  Future<void> save(LicenceCategory category, PlanSettings settings) =>
      _db.transaction(() async {
        final value = jsonEncode(settings.toJson());
        await _db.writeValue(_key(category), value);
        await _outbox(category, value, deleted: false);
      });

  @override
  Future<void> clear(LicenceCategory category) => _db.transaction(() async {
    await _db.deleteValue(_key(category));
    await _outbox(category, '', deleted: true);
  });

  Future<void> _outbox(
    LicenceCategory category,
    String value, {
    required bool deleted,
  }) => SyncStore(_db).recordSettingChange(
    key: _key(category),
    value: value,
    deleted: deleted,
    at: _clock(),
    clientEventId: const Uuid().v7(),
  );
}

/// In-memory implementation for widget tests and previews.
class MemoryPlanRepository implements PlanRepository {
  final Map<LicenceCategory, PlanSettings> plans = {};

  @override
  Future<PlanSettings?> load(LicenceCategory category) async => plans[category];

  @override
  Future<void> save(LicenceCategory category, PlanSettings settings) async =>
      plans[category] = settings;

  @override
  Future<void> clear(LicenceCategory category) async => plans.remove(category);
}
