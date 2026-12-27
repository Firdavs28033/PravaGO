import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/features/exam/data/exam_history_repository.dart';
import 'package:pravago/features/exam/domain/exam_session.dart';
import 'package:pravago/features/learning/data/plan_repository.dart';
import 'package:pravago/features/learning/domain/learning_engine.dart';
import 'package:pravago/features/learning/domain/learning_snapshot.dart';
import 'package:pravago/features/practice/data/attempts_repository.dart';
import 'package:pravago/features/practice/domain/content.dart';

// [SYNTHETIC] test data: 3 topics × 10 questions.
final _now = DateTime(2026, 12, 20, 15);
final _today = epochDay(_now);

LearningContent _content() => LearningContent(
  topics: [
    for (final (i, id) in ['ta', 'tb', 'tc'].indexed)
      LearningTopic(
        info: TopicInfo(
          id: id,
          slug: id,
          name: 'Topic ${'ABC'[i]}',
          categorySlug: 'b',
          questionCount: 10,
        ),
        weight: 1.0 + i,
      ),
  ],
  questions: [
    for (final t in ['ta', 'tb', 'tc'])
      for (var j = 0; j < 10; j++)
        LearningQuestion(questionId: '$t-q$j', topicId: t, difficulty: 3),
  ],
);

var _seq = 0;
AttemptRecord _a(
  String q,
  bool ok,
  DateTime at, {
  PracticeMode mode = PracticeMode.topic,
  String option = 'd1',
}) => AttemptRecord(
  clientEventId: 'e${_seq++}',
  sessionId: 's',
  mode: mode,
  sourceId: q.split('-').first,
  questionId: q,
  revisionId: 'rev-$q',
  topicId: q.split('-').first,
  selectedOptionId: ok ? 'ok' : option,
  isCorrect: ok,
  packVersion: 2,
  responseMs: 5000,
  answeredAt: at,
);

ExamRecord _exam(DateTime at, int correct) => ExamRecord(
  id: 'x${at.millisecondsSinceEpoch}',
  configCode: 'theory_b',
  configVersion: 1,
  licenseCategory: 'B',
  packVersion: 2,
  questionCount: 20,
  minCorrect: 18,
  correct: correct,
  incorrect: 20 - correct,
  unanswered: 0,
  passed: correct >= 18,
  endReason: ExamEndReason.submitted,
  elapsed: const Duration(minutes: 20),
  startedAt: at.subtract(const Duration(minutes: 20)),
  finishedAt: at,
);

LearningSnapshot _build(
  List<AttemptRecord> attempts, {
  PlanSettings? plan,
  List<ExamRecord> exams = const [],
}) => LearningSnapshot.build(
  content: _content(),
  attempts: attempts,
  examsNewestFirst: exams,
  planSettings: plan,
  now: _now,
  mockMinutes: 25,
);

void main() {
  final yesterday = _now.subtract(const Duration(days: 1));

  test('epochDay uses the local calendar day', () {
    expect(epochDay(DateTime(2026, 12, 20, 0, 1)), epochDay(_now));
    expect(epochDay(DateTime(2026, 12, 20, 23, 59)), epochDay(_now));
    expect(epochDay(DateTime(2026, 12, 21)), epochDay(_now) + 1);
    expect(epochDay(dayToDate(_today)), _today);
  });

  test('no plan: nothing scheduled, defaults apply', () {
    final s = _build([]);
    expect(s.hasPlan, isFalse);
    expect(s.plan, isEmpty);
    expect(s.dailyMinutes, LearningSnapshot.defaultDailyMinutes);
    expect(s.readiness.state, ReadinessState.needAnswers);
    expect(s.placementTaken, isFalse);
  });

  test('due queue, repeated mistakes and weak-topic plan', () {
    final attempts = [
      // ta: wrong twice → repeated mistake, due today, weak topic.
      _a('ta-q0', false, yesterday.subtract(const Duration(days: 1))),
      _a('ta-q0', false, yesterday),
      _a('ta-q1', false, yesterday),
      // tb: all correct.
      for (var j = 0; j < 5; j++) _a('tb-q$j', true, yesterday),
    ];
    final s = _build(
      attempts,
      plan: PlanSettings(startDay: _today, dailyMinutes: 15),
    );
    expect(s.dueCount, 7); // every card answered yesterday is due today
    // Same overdue days: the heavier topic (tb, weight 2) comes first.
    expect(s.dueQueue.first, 'tb-q0');
    expect(s.dueQueue.last, 'ta-q1');
    expect([for (final r in s.repeated) r.q], ['ta-q0']);
    expect(s.planLength, 14);
    final today = s.todayPlan!;
    expect(today.index, 0);
    final kinds = [for (final t in today.tasks) t.kind];
    expect(kinds.first, PlanTaskKind.review);
    expect(kinds, contains(PlanTaskKind.mistakes));
    final topic = today.tasks.firstWhere((t) => t.kind == PlanTaskKind.topic);
    expect(topic.topic, 'ta');
    expect(topic.reason, ReasonCode.weakTopic);
    expect(s.todayDone, everyElement(isFalse));
    expect(s.nextTask!.$2.kind, PlanTaskKind.review);
  });

  test('today\'s tasks complete from today\'s answers and exams', () {
    final base = [
      _a('ta-q0', false, yesterday.subtract(const Duration(days: 1))),
      _a('ta-q0', false, yesterday),
    ];
    final plan = PlanSettings(startDay: _today - 3, dailyMinutes: 45);
    final before = _build(base, plan: plan);
    final tasks = before.todayPlan!.tasks;
    expect(tasks.any((t) => t.kind == PlanTaskKind.mockExam), isTrue);

    final now = _now.subtract(const Duration(hours: 1));
    final today = [
      // the review (1 due card) and the repeated mistake
      _a('ta-q0', true, now, mode: PracticeMode.review),
      // 10 answers per planned topic task, in plan order
      for (final t in tasks.where((t) => t.kind == PlanTaskKind.topic))
        for (var j = 0; j < 10; j++)
          _a('${t.topic}-q$j', true, now, mode: PracticeMode.smart),
    ];
    final after = _build(
      [...base, ...today],
      plan: plan,
      exams: [_exam(now, 18)],
    );
    expect(after.todayPlan!.tasks.length, tasks.length);
    expect(after.todayDone, everyElement(isTrue));
    expect(after.nextTask, isNull);
  });

  test('a plan with an exam date ends the day before the exam', () {
    final s = _build(
      [],
      plan: PlanSettings(
        startDay: _today,
        examDay: _today + 5,
        dailyMinutes: 15,
      ),
    );
    expect(s.planLength, 5);
    expect(s.plan.length, 5);
    expect(s.plan.last.tasks.first.reason, ReasonCode.examDateNear);
  });

  test('an ended plan is reported as ended', () {
    final s = _build(
      [],
      plan: PlanSettings(startDay: _today - 20, dailyMinutes: 15),
    );
    expect(s.planEnded, isTrue);
    expect(s.todayPlan, isNull);
  });

  test('engine-driven modes return question ids from the pack', () {
    final s = _build([
      _a('ta-q0', false, yesterday.subtract(const Duration(days: 2))),
      _a('ta-q0', false, yesterday),
    ]);
    final ids = {for (final q in _content().questions) q.questionId};
    final smart = s.questionIdsFor(
      PracticeMode.smart,
      LearningSnapshot.allTopics,
    );
    expect(smart.length, LearningSnapshot.smartCount);
    expect(ids.containsAll(smart), isTrue);
    expect(smart.toSet().length, smart.length);
    final topic = s.questionIdsFor(PracticeMode.smart, 'tb');
    expect(topic.length, 10);
    expect(topic.every((q) => q.startsWith('tb-')), isTrue);
    expect(s.questionIdsFor(PracticeMode.quick, 'all').length, 8);
    expect(s.questionIdsFor(PracticeMode.review, 'queue'), ['ta-q0']);
    expect(s.questionIdsFor(PracticeMode.repeated, 'all'), ['ta-q0']);
    final placement = s.questionIdsFor(PracticeMode.placement, 'start');
    expect(placement.length, 10);
    // Heaviest topic first, all topics covered.
    expect(placement.first, startsWith('tc-'));
    expect({for (final q in placement) q.split('-').first}, {'ta', 'tb', 'tc'});
    // Deterministic for the same state.
    expect(
      s.questionIdsFor(PracticeMode.smart, LearningSnapshot.allTopics),
      smart,
    );
  });

  test('placement answers mark the starting test as taken', () {
    final s = _build([_a('ta-q0', true, _now, mode: PracticeMode.placement)]);
    expect(s.placementTaken, isTrue);
  });

  test('plan settings survive a JSON round trip; junk is ignored', () {
    const p = PlanSettings(startDay: 20800, examDay: 20810, dailyMinutes: 30);
    final back = PlanSettings.fromJson(
      '{"start":20800,"exam":20810,"minutes":30,"config":1}',
    )!;
    expect(
      (back.startDay, back.examDay, back.dailyMinutes),
      (p.startDay, p.examDay, p.dailyMinutes),
    );
    expect(PlanSettings.fromJson('not json'), isNull);
    expect(PlanSettings.fromJson(null), isNull);
  });

  test('an exam stopped by mistakes is scaled for readiness', () {
    final attempts = [
      for (var i = 0; i < 100; i++) _a('ta-q0', true, yesterday),
    ];
    ExamRecord stopped(int correct) => ExamRecord(
      id: 'stopped',
      configCode: 'theory_b',
      configVersion: 1,
      licenseCategory: 'B',
      packVersion: 2,
      questionCount: 20,
      minCorrect: 18,
      correct: correct,
      incorrect: 3,
      unanswered: 17 - correct,
      passed: false,
      endReason: ExamEndReason.mistakeLimit,
      elapsed: const Duration(minutes: 5),
      startedAt: yesterday,
      finishedAt: yesterday,
    );
    double? sim(ExamRecord e) =>
        _build(attempts, exams: [e]).readiness.simFactor;

    // 9 of 12 answered so far = 15 of 20, not 9 of 20.
    expect(sim(stopped(9)), sim(_exam(yesterday, 15)));
    expect(sim(stopped(17)), sim(_exam(yesterday, 17)));
    expect(sim(stopped(9)), closeTo(0.85, 1e-9));
  });
}
