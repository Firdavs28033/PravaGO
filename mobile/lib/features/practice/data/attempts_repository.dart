import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../../../core/db/app_database.dart';
import '../domain/content.dart';

@immutable
class AttemptRecord {
  const AttemptRecord({
    required this.clientEventId,
    required this.sessionId,
    required this.mode,
    required this.sourceId,
    required this.questionId,
    required this.revisionId,
    required this.topicId,
    required this.selectedOptionId,
    required this.isCorrect,
    required this.packVersion,
    required this.responseMs,
    required this.answeredAt,
  });

  final String clientEventId;
  final String sessionId;
  final PracticeMode mode;
  final String sourceId;
  final String questionId;
  final String revisionId;
  final String topicId;
  final String selectedOptionId;
  final bool isCorrect;
  final int packVersion;
  final int responseMs;
  final DateTime answeredAt;
}

/// Per-topic progress: distinct questions answered, and how many of those
/// were answered correctly the last time.
@immutable
class TopicProgress {
  const TopicProgress({required this.answered, required this.correct});

  final int answered;
  final int correct;

  static const zero = TopicProgress(answered: 0, correct: 0);
}

abstract interface class AttemptsRepository {
  Future<void> record(AttemptRecord attempt);

  /// Questions whose most recent answer was wrong, most recent first.
  Future<List<String>> mistakeQuestionIds();

  Future<Map<String, TopicProgress>> topicProgress();

  /// Best number of correct answers per ticket id.
  Future<Map<String, int>> bestTicketScores();

  /// Latest answer per question: whether it was correct, and when.
  Future<Map<String, LatestAnswer>> latestAnswers();

  /// Latest correctness per question within one [mode] run ([sourceId]).
  Future<Map<String, bool>> runResults(PracticeMode mode, String sourceId);

  /// Every attempt, oldest first (statistics are computed in Dart).
  Future<List<AttemptRecord>> all();
}

class DriftAttemptsRepository implements AttemptsRepository {
  DriftAttemptsRepository(this._db);

  final AppDatabase _db;

  @override
  Future<List<AttemptRecord>> all() async {
    final rows =
        await (_db.select(_db.attempts)..orderBy([
              (t) => OrderingTerm.asc(t.answeredAt),
              (t) => OrderingTerm.asc(t.clientEventId),
            ]))
            .get();
    return [
      for (final r in rows)
        AttemptRecord(
          clientEventId: r.clientEventId,
          sessionId: r.sessionId,
          mode: PracticeMode.values.byName(r.mode),
          sourceId: r.sourceId,
          questionId: r.questionId,
          revisionId: r.revisionId,
          topicId: r.topicId,
          selectedOptionId: r.selectedOptionId,
          isCorrect: r.isCorrect,
          packVersion: r.packVersion,
          responseMs: r.responseMs,
          answeredAt: r.answeredAt,
        ),
    ];
  }

  @override
  Future<void> record(AttemptRecord a) => _db
      .into(_db.attempts)
      .insert(
        AttemptsCompanion.insert(
          clientEventId: a.clientEventId,
          sessionId: a.sessionId,
          mode: a.mode.name,
          sourceId: a.sourceId,
          questionId: a.questionId,
          revisionId: a.revisionId,
          topicId: a.topicId,
          selectedOptionId: a.selectedOptionId,
          isCorrect: a.isCorrect,
          packVersion: a.packVersion,
          responseMs: a.responseMs,
          answeredAt: a.answeredAt,
        ),
        mode: InsertMode.insertOrIgnore, // idempotent on client_event_id
      );

  // Latest attempt per question (ties broken by the time-ordered UUIDv7).
  static const _latest = '''
    SELECT a.* FROM attempts a
    WHERE a.client_event_id = (
      SELECT b.client_event_id FROM attempts b
      WHERE b.question_id = a.question_id
      ORDER BY b.answered_at DESC, b.client_event_id DESC LIMIT 1)
  ''';

  @override
  Future<List<String>> mistakeQuestionIds() async {
    final rows = await _db
        .customSelect(
          'SELECT question_id FROM ($_latest) WHERE is_correct = 0 '
          'ORDER BY answered_at DESC, client_event_id DESC',
          readsFrom: {_db.attempts},
        )
        .get();
    return [for (final r in rows) r.read<String>('question_id')];
  }

  @override
  Future<Map<String, LatestAnswer>> latestAnswers() async {
    final rows = await _db
        .customSelect(
          'SELECT question_id, is_correct, answered_at FROM ($_latest)',
          readsFrom: {_db.attempts},
        )
        .get();
    return {
      for (final r in rows)
        r.read<String>('question_id'): (
          correct: r.read<bool>('is_correct'),
          at: r.read<DateTime>('answered_at'),
        ),
    };
  }

  @override
  Future<Map<String, bool>> runResults(
    PracticeMode mode,
    String sourceId,
  ) async {
    final rows =
        await (_db.select(_db.attempts)
              ..where(
                (t) => t.mode.equals(mode.name) & t.sourceId.equals(sourceId),
              )
              ..orderBy([
                (t) => OrderingTerm.asc(t.answeredAt),
                (t) => OrderingTerm.asc(t.clientEventId),
              ]))
            .get();
    return {for (final r in rows) r.questionId: r.isCorrect};
  }

  @override
  Future<Map<String, TopicProgress>> topicProgress() async {
    final rows = await _db
        .customSelect(
          'SELECT topic_id, count(*) AS answered, sum(is_correct) AS correct '
          'FROM ($_latest) GROUP BY topic_id',
          readsFrom: {_db.attempts},
        )
        .get();
    return {
      for (final r in rows)
        r.read<String>('topic_id'): TopicProgress(
          answered: r.read<int>('answered'),
          correct: r.read<int>('correct'),
        ),
    };
  }

  @override
  Future<Map<String, int>> bestTicketScores() async {
    final rows = await _db
        .customSelect(
          'SELECT source_id, max(score) AS best FROM ('
          '  SELECT source_id, session_id, sum(is_correct) AS score '
          "  FROM attempts WHERE mode = 'ticket' "
          '  GROUP BY source_id, session_id) GROUP BY source_id',
          readsFrom: {_db.attempts},
        )
        .get();
    return {
      for (final r in rows) r.read<String>('source_id'): r.read<int>('best'),
    };
  }
}

/// In-memory implementation for widget tests and previews.
class MemoryAttemptsRepository implements AttemptsRepository {
  final List<AttemptRecord> attempts = [];

  @override
  Future<List<AttemptRecord>> all() async =>
      [...attempts]..sort((a, b) => a.answeredAt.compareTo(b.answeredAt));

  Map<String, AttemptRecord> _latest() {
    final latest = <String, AttemptRecord>{};
    for (final a in attempts) {
      final prev = latest[a.questionId];
      if (prev == null || !a.answeredAt.isBefore(prev.answeredAt)) {
        latest[a.questionId] = a;
      }
    }
    return latest;
  }

  @override
  Future<void> record(AttemptRecord attempt) async {
    if (attempts.any((a) => a.clientEventId == attempt.clientEventId)) return;
    attempts.add(attempt);
  }

  @override
  Future<List<String>> mistakeQuestionIds() async {
    final wrong = _latest().values.where((a) => !a.isCorrect).toList()
      ..sort((a, b) => b.answeredAt.compareTo(a.answeredAt));
    return [for (final a in wrong) a.questionId];
  }

  @override
  Future<Map<String, LatestAnswer>> latestAnswers() async => {
    for (final a in _latest().values)
      a.questionId: (correct: a.isCorrect, at: a.answeredAt),
  };

  @override
  Future<Map<String, bool>> runResults(
    PracticeMode mode,
    String sourceId,
  ) async => {
    for (final a in await all())
      if (a.mode == mode && a.sourceId == sourceId) a.questionId: a.isCorrect,
  };

  @override
  Future<Map<String, TopicProgress>> topicProgress() async {
    final out = <String, TopicProgress>{};
    for (final a in _latest().values) {
      final p = out[a.topicId] ?? TopicProgress.zero;
      out[a.topicId] = TopicProgress(
        answered: p.answered + 1,
        correct: p.correct + (a.isCorrect ? 1 : 0),
      );
    }
    return out;
  }

  @override
  Future<Map<String, int>> bestTicketScores() async {
    final bySession = <(String, String), int>{};
    for (final a in attempts.where((a) => a.mode == PracticeMode.ticket)) {
      final k = (a.sourceId, a.sessionId);
      bySession[k] = (bySession[k] ?? 0) + (a.isCorrect ? 1 : 0);
    }
    final best = <String, int>{};
    bySession.forEach((k, v) {
      if (v > (best[k.$1] ?? -1)) best[k.$1] = v;
    });
    return best;
  }
}
