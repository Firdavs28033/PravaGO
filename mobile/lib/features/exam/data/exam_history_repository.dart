import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../../../core/db/app_database.dart';
import '../domain/exam_session.dart';

/// A finished simulation as stored on the device.
@immutable
class ExamRecord {
  const ExamRecord({
    required this.id,
    required this.configCode,
    required this.configVersion,
    required this.licenseCategory,
    required this.packVersion,
    required this.questionCount,
    required this.minCorrect,
    required this.correct,
    required this.incorrect,
    required this.unanswered,
    required this.passed,
    required this.endReason,
    required this.elapsed,
    required this.startedAt,
    required this.finishedAt,
  });

  final String id;
  final String configCode;
  final int configVersion;
  final String licenseCategory;
  final int packVersion;
  final int questionCount;
  final int minCorrect;
  final int correct;
  final int incorrect;
  final int unanswered;
  final bool passed;
  final ExamEndReason endReason;
  final Duration elapsed;
  final DateTime startedAt;
  final DateTime finishedAt;

  double get score => questionCount == 0 ? 0 : correct / questionCount;
}

abstract interface class ExamHistoryRepository {
  Future<void> save(ExamRecord record);

  /// Newest first.
  Future<List<ExamRecord>> list();
}

class DriftExamHistoryRepository implements ExamHistoryRepository {
  DriftExamHistoryRepository(this._db);

  final AppDatabase _db;

  @override
  Future<void> save(ExamRecord r) => _db
      .into(_db.examSessions)
      .insert(
        ExamSessionsCompanion.insert(
          id: r.id,
          configCode: r.configCode,
          configVersion: r.configVersion,
          licenseCategory: r.licenseCategory,
          packVersion: r.packVersion,
          questionCount: r.questionCount,
          minCorrect: r.minCorrect,
          correct: r.correct,
          incorrect: r.incorrect,
          unanswered: r.unanswered,
          passed: r.passed,
          endReason: r.endReason.name,
          elapsedSec: r.elapsed.inSeconds,
          startedAt: r.startedAt,
          finishedAt: r.finishedAt,
        ),
        mode: InsertMode.insertOrIgnore,
      );

  @override
  Future<List<ExamRecord>> list() async {
    final rows = await (_db.select(
      _db.examSessions,
    )..orderBy([(t) => OrderingTerm.desc(t.finishedAt)])).get();
    return [
      for (final r in rows)
        ExamRecord(
          id: r.id,
          configCode: r.configCode,
          configVersion: r.configVersion,
          licenseCategory: r.licenseCategory,
          packVersion: r.packVersion,
          questionCount: r.questionCount,
          minCorrect: r.minCorrect,
          correct: r.correct,
          incorrect: r.incorrect,
          unanswered: r.unanswered,
          passed: r.passed,
          endReason:
              ExamEndReason.values.asNameMap()[r.endReason] ??
              ExamEndReason.submitted,
          elapsed: Duration(seconds: r.elapsedSec),
          startedAt: r.startedAt,
          finishedAt: r.finishedAt,
        ),
    ];
  }
}

class MemoryExamHistoryRepository implements ExamHistoryRepository {
  final List<ExamRecord> records = [];

  @override
  Future<void> save(ExamRecord record) async {
    if (records.any((r) => r.id == record.id)) return;
    records.add(record);
  }

  @override
  Future<List<ExamRecord>> list() async =>
      [...records]..sort((a, b) => b.finishedAt.compareTo(a.finishedAt));
}
