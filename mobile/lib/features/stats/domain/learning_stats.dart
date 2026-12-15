import 'package:flutter/foundation.dart';

import '../../exam/data/exam_history_repository.dart';
import '../../practice/data/attempts_repository.dart';

/// Per-topic mastery: latest answers that were correct over the topic size.
@immutable
class TopicMastery {
  const TopicMastery({
    required this.topicId,
    required this.name,
    required this.questionCount,
    required this.answered,
    required this.correct,
  });

  final String topicId;
  final String name;
  final int questionCount;
  final int answered;
  final int correct;

  double get mastery => questionCount == 0 ? 0 : correct / questionCount;
}

@immutable
class TopicRef {
  const TopicRef(this.id, this.name, this.questionCount);

  final String id;
  final String name;
  final int questionCount;
}

/// Statistics for one licence category. Definitions (docs/STATISTICS.md):
/// - [answered]/[correct]/[wrong]: every answer given (repeats included);
/// - [distinctAnswered]: questions answered at least once;
/// - [daily]: answers per local calendar day, last 7 days, oldest first;
/// - [readiness]: learning estimate, null until [minDistinctForReadiness]
///   distinct questions are answered.
@immutable
class LearningStats {
  const LearningStats({
    required this.answered,
    required this.correct,
    required this.distinctAnswered,
    required this.topics,
    required this.daily,
    required this.dailyAccuracy,
    required this.exams,
    required this.readiness,
  });

  final int answered;
  final int correct;
  final int distinctAnswered;
  final List<TopicMastery> topics;
  final List<int> daily;

  /// Share of correct answers per day (null on days without answers).
  final List<double?> dailyAccuracy;
  final List<ExamRecord> exams;
  final double? readiness;

  int get wrong => answered - correct;
  double? get accuracy => answered == 0 ? null : correct / answered;
  int get examsPassed => exams.where((e) => e.passed).length;
  bool get isEmpty => answered == 0 && exams.isEmpty;

  static const minDistinctForReadiness = 20;
  static const examsInReadiness = 3;

  /// Pure computation so it can be checked against hand-computed fixtures.
  ///
  /// Readiness (learning estimate, never a guarantee — D-DS-3):
  /// `practice = latest-correct distinct questions / questions in category`;
  /// with simulations, `0.5 × practice + 0.5 × mean score of the last 3`;
  /// otherwise `practice`.
  static LearningStats compute({
    required List<AttemptRecord> attempts,
    required List<ExamRecord> exams,
    required List<TopicRef> topics,
    required DateTime now,
  }) {
    final topicIds = {for (final t in topics) t.id};
    final inScope = attempts.where((a) => topicIds.contains(a.topicId));

    final latest = <String, AttemptRecord>{};
    var answered = 0;
    var correct = 0;
    final today = DateTime(now.year, now.month, now.day);
    final daily = List.filled(7, 0);
    final dailyCorrect = List.filled(7, 0);
    for (final a in inScope) {
      answered++;
      if (a.isCorrect) correct++;
      final prev = latest[a.questionId];
      if (prev == null || !a.answeredAt.isBefore(prev.answeredAt)) {
        latest[a.questionId] = a;
      }
      final local = a.answeredAt.toLocal();
      final day = DateTime(local.year, local.month, local.day);
      final ago = today.difference(day).inDays;
      if (ago >= 0 && ago < 7) {
        daily[6 - ago]++;
        if (a.isCorrect) dailyCorrect[6 - ago]++;
      }
    }

    final byTopic = <String, (int, int)>{};
    for (final a in latest.values) {
      final (n, c) = byTopic[a.topicId] ?? (0, 0);
      byTopic[a.topicId] = (n + 1, c + (a.isCorrect ? 1 : 0));
    }
    final mastery = [
      for (final t in topics)
        TopicMastery(
          topicId: t.id,
          name: t.name,
          questionCount: t.questionCount,
          answered: byTopic[t.id]?.$1 ?? 0,
          correct: byTopic[t.id]?.$2 ?? 0,
        ),
    ];

    final total = topics.fold(0, (s, t) => s + t.questionCount);
    final latestCorrect = latest.values.where((a) => a.isCorrect).length;
    double? readiness;
    if (latest.length >= minDistinctForReadiness && total > 0) {
      final practice = latestCorrect / total;
      final recent = exams.take(examsInReadiness).toList();
      readiness = recent.isEmpty
          ? practice
          : 0.5 * practice +
                0.5 * recent.fold(0.0, (s, e) => s + e.score) / recent.length;
      readiness = readiness.clamp(0.0, 1.0);
    }

    return LearningStats(
      answered: answered,
      correct: correct,
      distinctAnswered: latest.length,
      topics: mastery,
      daily: daily,
      dailyAccuracy: [
        for (var i = 0; i < 7; i++)
          daily[i] == 0 ? null : dailyCorrect[i] / daily[i],
      ],
      exams: exams,
      readiness: readiness,
    );
  }
}
