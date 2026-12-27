import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/features/exam/data/exam_history_repository.dart';
import 'package:pravago/features/exam/domain/exam_session.dart';
import 'package:pravago/features/learning/domain/learning_engine.dart';
import 'package:pravago/features/practice/data/attempts_repository.dart';
import 'package:pravago/features/practice/domain/content.dart';
import 'package:pravago/features/stats/domain/learning_stats.dart';

// Hand-computed fixture. All expected numbers below were worked out by hand
// from this list (see the comments), not produced by the code under test.
//
// Category topics: t1 (10 questions), t2 (10), t3 (5) → 25 questions.
// "Now" is 20 Dec 2026 15:00 local time; the 7-day window is 14–20 Dec.
final _now = DateTime(2026, 12, 20, 15);

var _seq = 0;
AttemptRecord _a(String q, String topic, bool ok, DateTime at) => AttemptRecord(
  clientEventId: 'e${_seq++}',
  sessionId: 's',
  mode: PracticeMode.topic,
  sourceId: topic,
  questionId: q,
  revisionId: 'rev-$q',
  topicId: topic,
  selectedOptionId: 'o',
  isCorrect: ok,
  packVersion: 2,
  responseMs: 1000,
  answeredAt: at,
);

List<AttemptRecord> _fixture() => [
  // 13 Dec (outside the window): t3 q24 correct.
  _a('q24', 't3', true, DateTime(2026, 12, 13, 9)),
  // 14 Dec: q21 ✓, q22 ✓, q23 ✗ (t3) and q16 ✓ (t2) → 4 answers, 3 correct.
  _a('q21', 't3', true, DateTime(2026, 12, 14, 9)),
  _a('q22', 't3', true, DateTime(2026, 12, 14, 9, 1)),
  _a('q23', 't3', false, DateTime(2026, 12, 14, 9, 2)),
  _a('q16', 't2', true, DateTime(2026, 12, 14, 9, 3)),
  // 19 Dec: t2 q11–q15 ✓, q16–q20 ✗ → 10 answers, 5 correct.
  for (var i = 11; i <= 20; i++)
    _a('q$i', 't2', i <= 15, DateTime(2026, 12, 19, 10, i)),
  // 20 Dec: t1 q1–q8 ✓, q9–q10 ✗, then q9 again ✓ → 11 answers, 9 correct.
  for (var i = 1; i <= 10; i++)
    _a('q$i', 't1', i <= 8, DateTime(2026, 12, 20, 10, i)),
  _a('q9', 't1', true, DateTime(2026, 12, 20, 14)),
  // Another category's topic: ignored everywhere.
  _a('q99', 'tx', true, DateTime(2026, 12, 20, 11)),
];

const _topics = [
  TopicRef('t1', 'Topic 1', 10),
  TopicRef('t2', 'Topic 2', 10),
  TopicRef('t3', 'Topic 3', 5),
];

ExamRecord _exam(int correct, {required bool passed}) => ExamRecord(
  id: 'x$correct',
  configCode: 'theory_b',
  configVersion: 1,
  licenseCategory: 'B',
  packVersion: 2,
  questionCount: 20,
  minCorrect: 18,
  correct: correct,
  incorrect: 20 - correct,
  unanswered: 0,
  passed: passed,
  endReason: ExamEndReason.submitted,
  elapsed: const Duration(minutes: 20),
  startedAt: DateTime(2026, 12, 20, 12),
  finishedAt: DateTime(2026, 12, 20, 12, 20),
);

void main() {
  test('totals, mastery and daily buckets match the hand count', () {
    final s = LearningStats.compute(
      attempts: _fixture(),
      exams: const [],
      topics: _topics,
      now: _now,
    );
    // 1 + 4 + 10 + 11 = 26 answers; 1 + 3 + 5 + 9 = 18 correct.
    expect(s.answered, 26);
    expect(s.correct, 18);
    expect(s.wrong, 8);
    expect(s.accuracy, closeTo(18 / 26, 1e-12));
    // q1–q10, q11–q20, q21–q24.
    expect(s.distinctAnswered, 24);

    // Latest answer per question: t1 q1–q9 ✓ (q9 re-answered), q10 ✗;
    // t2 q11–q15 ✓, q16 ✗ (19 Dec beats 14 Dec); t3 q21, q22, q24 ✓.
    final m = {for (final t in s.topics) t.topicId: t};
    expect((m['t1']!.answered, m['t1']!.correct), (10, 9));
    expect((m['t2']!.answered, m['t2']!.correct), (10, 5));
    expect((m['t3']!.answered, m['t3']!.correct), (4, 3));
    expect(m['t1']!.mastery, 0.9);
    expect(m['t2']!.mastery, 0.5);
    expect(m['t3']!.mastery, 0.6);
    expect(m.containsKey('tx'), isFalse);

    // Oldest first: 14, 15, 16, 17, 18, 19, 20 Dec.
    expect(s.daily, [4, 0, 0, 0, 0, 10, 11]);
    expect(s.dailyAccuracy, [0.75, null, null, null, null, 0.5, 9 / 11]);

    // Readiness now comes from the learning engine (none passed here).
    expect(s.readiness, isNull);
    expect(s.examsPassed, 0);
  });

  test('readiness is the engine estimate, hidden until it is ok', () {
    LearningStats withEstimate(ReadinessEstimate e) => LearningStats.compute(
      attempts: _fixture(),
      exams: [_exam(19, passed: true)],
      topics: _topics,
      now: _now,
      readiness: e,
    );
    final ok = withEstimate(
      const ReadinessEstimate(
        state: ReadinessState.ok,
        answers: 120,
        exams: 1,
        value: 0.61,
        low: 0.5,
        high: 0.72,
      ),
    );
    expect(ok.readiness, 0.61);
    expect(ok.examsPassed, 1);
    for (final state in [ReadinessState.needAnswers, ReadinessState.needExam]) {
      final hidden = withEstimate(
        ReadinessEstimate(state: state, answers: 25, exams: 0),
      );
      expect(hidden.readiness, isNull);
    }
  });

  test('empty input is all zeros', () {
    final s = LearningStats.compute(
      attempts: const [],
      exams: const [],
      topics: _topics,
      now: _now,
    );
    expect((s.answered, s.correct, s.distinctAnswered), (0, 0, 0));
    expect(s.accuracy, isNull);
    expect(s.readiness, isNull);
    expect(s.isEmpty, isTrue);
    expect(s.daily, [0, 0, 0, 0, 0, 0, 0]);
  });
}
