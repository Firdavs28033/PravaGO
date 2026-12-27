import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/features/exam/domain/exam_config.dart';
import 'package:pravago/features/exam/domain/exam_session.dart';
import 'package:pravago/features/practice/domain/content.dart';

PracticeQuestion _q(int n) => PracticeQuestion(
  revisionId: 'rev$n',
  questionId: 'q$n',
  publicCode: 'SYN-$n',
  topicId: 't',
  stem: '[SYNTHETIC] $n',
  explanation: 'why',
  synthetic: true,
  choices: [
    AnswerChoice(id: 'q$n-a', text: 'A', isCorrect: true, whyIncorrect: ''),
    AnswerChoice(id: 'q$n-b', text: 'B', isCorrect: false, whyIncorrect: 'x'),
  ],
);

// Mirrors the approved, seeded configs (backend migration 0005).
const configB = ExamConfig(
  code: 'theory_b',
  version: 1,
  licenseCategory: 'B',
  questionCount: 20,
  timeLimit: Duration(seconds: 1500),
  minCorrect: 18,
  maxIncorrect: 2,
  unansweredCountsAsIncorrect: true,
  freeAnswerOrder: true,
  legalReference: 'VM 408/2018, Annex 21',
);
const configA1 = ExamConfig(
  code: 'theory_a1',
  version: 1,
  licenseCategory: 'A1',
  questionCount: 20,
  timeLimit: Duration(seconds: 1500),
  minCorrect: 16,
  maxIncorrect: 4,
  unansweredCountsAsIncorrect: true,
  freeAnswerOrder: true,
  legalReference: 'VM 408/2018, Annex 21',
);

final _start = DateTime.utc(2026, 12, 15, 9);

({ExamSession session, void Function(Duration) advance}) _exam(
  ExamConfig c, {
  bool confirm = false,
}) {
  var now = _start;
  final s = ExamSession(
    config: c,
    questions: [for (var i = 0; i < c.questionCount; i++) _q(i)],
    confirmAnswers: confirm,
    clock: () => now,
  );
  return (session: s, advance: (d) => now = now.add(d));
}

/// Answers every question: the first [correct] right, the rest wrong.
void _answer(ExamSession s, int correct) {
  for (var i = 0; i < s.questions.length; i++) {
    s
      ..goTo(i)
      ..select(i < correct ? 'q$i-a' : 'q$i-b');
  }
}

void main() {
  group('pass mark comes from the category config', () {
    for (final (config, correct, passed) in [
      (configB, 18, true),
      (configB, 17, false),
      (configA1, 16, true),
      (configA1, 15, false),
    ]) {
      test('${config.licenseCategory}: $correct/20 → '
          '${passed ? 'pass' : 'fail'}', () {
        final e = _exam(config);
        _answer(e.session, correct);
        e.session.submit();
        final r = e.session.result!;
        expect(r.correct, correct);
        expect(r.incorrect, 20 - correct);
        expect(r.unanswered, 0);
        expect(r.passed, passed);
        expect(
          r.reason,
          passed ? ExamEndReason.submitted : ExamEndReason.mistakeLimit,
        );
      });
    }
  });

  group('the first mistake beyond maxIncorrect ends the exam', () {
    for (final (config, limit) in [(configB, 3), (configA1, 5)]) {
      for (final confirm in [false, true]) {
        test('${config.licenseCategory}: mistake $limit'
            '${confirm ? ' (confirm mode)' : ''}', () {
          final e = _exam(config, confirm: confirm);
          void answer(int i, String option) {
            e.session
              ..goTo(i)
              ..select('q$i-$option');
            if (confirm) e.session.confirm();
          }

          answer(0, 'a');
          for (var i = 1; i < limit; i++) {
            answer(i, 'b');
          }
          expect(e.session.finished, isFalse);
          e.advance(const Duration(seconds: 90));
          e.session.goTo(limit);
          e.session.select('q$limit-b');
          if (confirm) {
            // Only a confirmed answer can be a mistake.
            expect(e.session.finished, isFalse);
            e.session.confirm();
          }
          final r = e.session.result!;
          expect(r.reason, ExamEndReason.mistakeLimit);
          expect(r.passed, isFalse);
          expect((r.correct, r.incorrect), (1, limit));
          expect(r.unanswered, 20 - limit - 1);
          expect(r.elapsed, const Duration(seconds: 90));

          // Nothing can be answered afterwards.
          answer(limit + 1, 'a');
          expect(e.session.answerAt(limit + 1), isNull);
          expect(e.session.result, same(r));
        });
      }
    }

    test('skipped questions are not mistakes while the exam runs', () {
      final e = _exam(configB);
      e.session
        ..goTo(5)
        ..select('q5-b')
        ..goTo(19)
        ..select('q19-b');
      expect(e.session.finished, isFalse);
    });

    test('an answer after the deadline is a time-out, not a mistake', () {
      final e = _exam(configB);
      e.session
        ..select('q0-b')
        ..goTo(1)
        ..select('q1-b')
        ..goTo(2);
      e.advance(const Duration(seconds: 1500));
      e.session.select('q2-b');
      expect(e.session.result!.reason, ExamEndReason.timeUp);
      expect(e.session.result!.incorrect, 2);
    });
  });

  test('time-out at exactly 1500 s; unanswered count as not correct', () {
    final fresh = _exam(configB);
    for (var i = 0; i < 18; i++) {
      fresh.session
        ..goTo(i)
        ..select('q$i-a');
    }
    fresh.advance(const Duration(seconds: 1499));
    fresh.session.tick();
    expect(fresh.session.finished, isFalse);
    expect(fresh.session.remaining, const Duration(seconds: 1));
    fresh.advance(const Duration(seconds: 1));
    fresh.session.tick();
    final r = fresh.session.result!;
    expect(r.reason, ExamEndReason.timeUp);
    expect(r.elapsed, const Duration(seconds: 1500));
    expect((r.correct, r.incorrect, r.unanswered), (18, 0, 2));
    expect(r.passed, isTrue); // 18 correct is enough even with 2 blank
  });

  test('17 correct + 3 unanswered at time-out fails in B', () {
    final e = _exam(configB);
    for (var i = 0; i < 17; i++) {
      e.session
        ..goTo(i)
        ..select('q$i-a');
    }
    e.advance(const Duration(seconds: 1500));
    e.session.tick();
    final r = e.session.result!;
    expect((r.correct, r.unanswered, r.passed), (17, 3, false));
  });

  test('timer is wall-clock based: backgrounding cannot pause it', () {
    final e = _exam(configB);
    e.session.select('q0-a');
    // App goes to background for 30 minutes; no ticks are delivered.
    e.advance(const Duration(minutes: 30));
    expect(e.session.remaining, Duration.zero);
    // Any action after resume is refused and ends the exam at the deadline.
    e.session
      ..goTo(1)
      ..select('q1-a');
    final r = e.session.result!;
    expect(r.reason, ExamEndReason.timeUp);
    expect(r.elapsed, const Duration(seconds: 1500));
    expect(r.correct, 1);
    expect(e.session.answerAt(1), isNull);
  });

  test('resume tick ends an expired exam at the deadline', () {
    final e = _exam(configA1);
    e.advance(const Duration(seconds: 1600));
    e.session.tick();
    expect(e.session.result!.elapsed, const Duration(seconds: 1500));
    expect(e.session.result!.unanswered, 20);
    expect(e.session.result!.passed, isFalse);
  });

  test('free answer order: skip ahead and come back', () {
    final e = _exam(configB);
    e.session.goTo(19);
    expect(e.session.index, 19);
    e.session.select('q19-a');
    expect(e.session.nextUnanswered(), 0);
    e.session.goTo(0);
    expect(e.session.index, 0);
    expect(e.session.answeredCount, 1);
  });

  test('answers are final', () {
    final e = _exam(configB);
    e.session
      ..select('q0-b')
      ..select('q0-a');
    expect(e.session.answerAt(0), 'q0-b');
    e.session.select('not-an-option');
    expect(e.session.answerAt(0), 'q0-b');
  });

  test('confirm mode: an answer counts only after confirmation', () {
    final e = _exam(configB, confirm: true);
    e.session.select('q0-b');
    expect(e.session.pendingId, 'q0-b');
    expect(e.session.isAnswered(0), isFalse);
    e.session.select('q0-a'); // may change mind before confirming
    e.session.confirm();
    expect(e.session.answerAt(0), 'q0-a');
    e.session.select('q0-b');
    expect(e.session.answerAt(0), 'q0-a');
    // An unconfirmed choice is dropped when navigating away.
    e.session
      ..goTo(1)
      ..select('q1-a')
      ..goTo(2);
    expect(e.session.isAnswered(1), isFalse);
    e.session.submit();
    expect(e.session.result!.unanswered, 19);
  });

  test('per-question time is recorded', () {
    final e = _exam(configB);
    e.advance(const Duration(seconds: 40));
    e.session
      ..select('q0-a')
      ..goTo(1);
    e.advance(const Duration(seconds: 15));
    e.session.submit();
    final r = e.session.result!;
    expect(r.perQuestion[0].timeSpent, const Duration(seconds: 40));
    expect(r.perQuestion[1].timeSpent, const Duration(seconds: 15));
    expect(r.perQuestion[0].outcome, Outcome.correct);
    expect(r.perQuestion[1].outcome, Outcome.unanswered);
    expect(r.elapsed, const Duration(seconds: 55));
  });

  test('a session needs exactly the configured question count', () {
    expect(
      () => ExamSession(
        config: configB,
        questions: [_q(1)],
        confirmAnswers: false,
        clock: () => _start,
      ),
      throwsArgumentError,
    );
  });
}
