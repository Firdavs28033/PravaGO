import 'package:flutter/foundation.dart';

import '../../exam/data/exam_history_repository.dart';
import '../../exam/domain/exam_session.dart';
import '../../practice/data/attempts_repository.dart';
import '../../practice/domain/content.dart';
import '../data/plan_repository.dart';
import 'learning_engine.dart';
import 'learning_engine.dart' as engine show readiness;

/// Everything the learning screens need, computed in one pass from the
/// local attempt log, exam history and pack metadata for one category.
@immutable
class LearningSnapshot {
  const LearningSnapshot._({
    required this.today,
    required this.content,
    required this.questions,
    required this.topics,
    required this.attempts,
    required this.cards,
    required this.dueCount,
    required this.dueQueue,
    required this.mastery,
    required this.repeated,
    required this.readiness,
    required this.planSettings,
    required this.plan,
    required this.todayDone,
    required this.placementTaken,
    required this.dailyMinutes,
  });

  static const defaultDailyMinutes = 15;
  static const smartCount = 20;
  static const topicTaskCount = 10;
  static const quickCount = 8; // 8 × 36 s ≈ 5 minutes
  static const placementCount = 10; // design: "10 ta tezkor savol"
  static const repeatedMax = 20;

  final int today;
  final LearningContent content;
  final List<LQuestion> questions;
  final List<LTopic> topics;

  /// In-scope attempts, chronological.
  final List<LAttempt> attempts;
  final Map<String, SrsCard> cards;
  final int dueCount;
  final List<String> dueQueue;
  final Map<String, TopicMasteryEstimate> mastery;
  final List<RepeatedMistake> repeated;
  final ReadinessEstimate readiness;
  final PlanSettings? planSettings;

  /// Remaining plan days, starting today (empty when there is no plan or it
  /// has ended).
  final List<PlanDay> plan;

  /// Completion of today's plan tasks (same order as `plan.first.tasks`).
  final List<bool> todayDone;
  final bool placementTaken;
  final int dailyMinutes;

  bool get hasPlan => planSettings != null;
  bool get planEnded => hasPlan && plan.isEmpty;
  PlanDay? get todayPlan =>
      plan.isNotEmpty && plan.first.day == today ? plan.first : null;

  /// First unfinished task of today, with its index.
  (int, PlanTask)? get nextTask {
    final d = todayPlan;
    if (d == null) return null;
    for (var i = 0; i < d.tasks.length; i++) {
      if (!todayDone[i]) return (i, d.tasks[i]);
    }
    return null;
  }

  int get planLength => planSettings == null
      ? 0
      : planEndDay(
              planSettings!.startDay,
              planSettings!.examDay,
              LearningConfig.v1,
            ) -
            planSettings!.startDay +
            1;

  String topicName(String id) {
    for (final t in content.topics) {
      if (t.info.id == id) return t.info.name;
    }
    return '';
  }

  int get seedSalt => attempts.length;

  static LearningSnapshot build({
    required LearningContent content,
    required List<AttemptRecord> attempts,
    required List<ExamRecord> examsNewestFirst,
    required PlanSettings? planSettings,
    required DateTime now,
    required int mockMinutes,
    LearningConfig cfg = LearningConfig.v1,
  }) {
    final today = epochDay(now);
    final topics = [
      for (final t in content.topics) LTopic(t.info.id, t.weight),
    ];
    final questions = [
      for (final q in content.questions)
        LQuestion(q.questionId, q.topicId, q.difficulty),
    ];
    final topicIds = {for (final t in topics) t.id};
    final scoped = [
      for (final a in attempts)
        if (topicIds.contains(a.topicId)) a,
    ];
    final lAttempts = [
      for (final a in scoped)
        LAttempt(
          a.questionId,
          a.topicId,
          a.isCorrect,
          a.selectedOptionId,
          a.responseMs,
          epochDay(a.answeredAt),
        ),
    ];
    final exams = [
      for (final e in examsNewestFirst.reversed)
        LExam(
          epochDay(e.finishedAt),
          _comparableCorrect(e),
          e.minCorrect,
          e.questionCount,
        ),
    ];
    final minutes = planSettings?.dailyMinutes ?? defaultDailyMinutes;
    final cards = srsCards(lAttempts, cfg);
    final inPack = {for (final q in questions) q.id};
    final dueCount = cards.values
        .where((c) => inPack.contains(c.q) && c.due <= today)
        .length;
    final repeated = [
      for (final r in repeatedMistakes(lAttempts, today, cfg))
        if (inPack.contains(r.q)) r,
    ];

    var plan = const <PlanDay>[];
    if (planSettings != null) {
      plan = studyPlan(
        questions,
        topics,
        [
          for (final a in lAttempts)
            if (a.day < today) a,
        ],
        planSettings.startDay,
        today,
        planSettings.examDay,
        minutes,
        mockMinutes,
        cfg,
      );
    }

    // Today's progress for task completion.
    final todayScoped = [
      for (var i = 0; i < scoped.length; i++)
        if (lAttempts[i].day == today) scoped[i],
    ];
    final examsToday = exams.where((e) => e.day == today).length;
    final done = <bool>[];
    if (plan.isNotEmpty && plan.first.day == today) {
      final topicSeen = <String, int>{};
      var mocks = 0;
      for (final t in plan.first.tasks) {
        switch (t.kind) {
          case PlanTaskKind.review:
            final n = todayScoped.where((a) => a.mode == PracticeMode.review);
            done.add(n.length >= t.count || dueCount == 0);
          case PlanTaskKind.mistakes:
            final n = todayScoped.where(
              (a) =>
                  a.mode == PracticeMode.repeated ||
                  a.mode == PracticeMode.mistakes,
            );
            done.add(n.length >= t.count || repeated.isEmpty);
          case PlanTaskKind.topic:
            final k = (topicSeen[t.topic!] ?? 0) + 1;
            topicSeen[t.topic!] = k;
            final n = todayScoped.where(
              (a) => a.topicId == t.topic && a.mode != PracticeMode.exam,
            );
            done.add(n.length >= k * t.count);
          case PlanTaskKind.mockExam:
            mocks++;
            done.add(examsToday >= mocks);
        }
      }
    }

    return LearningSnapshot._(
      today: today,
      content: content,
      questions: questions,
      topics: topics,
      attempts: lAttempts,
      cards: cards,
      dueCount: dueCount,
      dueQueue: reviewQueue(cards, questions, topics, today, minutes, cfg),
      mastery: topicMastery(lAttempts, questions, topics, today, cfg),
      repeated: repeated,
      readiness: engine.readiness(
        lAttempts,
        exams,
        questions,
        topics,
        today,
        cfg,
      ),
      planSettings: planSettings,
      plan: plan,
      todayDone: done,
      placementTaken: scoped.any((a) => a.mode == PracticeMode.placement),
      dailyMinutes: minutes,
    );
  }

  /// Question ids for an engine-driven practice mode, best first.
  List<String> questionIdsFor(PracticeMode mode, String sourceId) {
    const cfg = LearningConfig.v1;
    final seed = '${mode.name}:$sourceId:$today:$seedSalt';
    List<String> select(int count, {String? topic}) => [
      for (final s in selectQuestions(
        questions,
        topics,
        attempts,
        today,
        count,
        seed,
        cfg,
        topic: topic,
      ))
        s.q,
    ];
    return switch (mode) {
      PracticeMode.review => dueQueue,
      PracticeMode.smart =>
        sourceId == allTopics
            ? select(smartCount)
            : select(topicTaskCount, topic: sourceId),
      PracticeMode.quick => select(quickCount),
      PracticeMode.repeated => [
        for (final r in repeated.take(repeatedMax)) r.q,
      ],
      PracticeMode.placement => placement(
        questions,
        topics,
        placementCount,
        'placement',
      ),
      _ => const [],
    };
  }

  static const allTopics = 'all';
}

/// Correct answers of [e] on the scale of a full exam, for the readiness
/// margin. An exam stopped at the mistake limit left most questions unasked,
/// so its raw count would say how early it stopped, not how much the learner
/// knows; the accuracy so far is projected instead. The projection is always
/// below the pass mark.
int _comparableCorrect(ExamRecord e) {
  final answered = e.correct + e.incorrect;
  if (e.endReason != ExamEndReason.mistakeLimit || answered == 0) {
    return e.correct;
  }
  return e.correct * e.questionCount ~/ answered;
}
