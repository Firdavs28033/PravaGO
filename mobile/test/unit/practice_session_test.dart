import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/features/practice/data/attempts_repository.dart';
import 'package:pravago/features/practice/domain/content.dart';
import 'package:pravago/features/practice/presentation/practice_session.dart';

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

void main() {
  test('records the shown revision and option, once per question', () async {
    final attempts = MemoryAttemptsRepository();
    var t = DateTime.utc(2026, 12, 15, 9);
    var id = 0;
    final s = PracticeSession(
      questions: [_q(1), _q(2)],
      mode: PracticeMode.ticket,
      sourceId: 'T1',
      packVersion: 7,
      attempts: attempts,
      clock: () => t,
      newId: () => 'id${id++}',
    );
    s.next(); // ignored: not answered yet
    expect(s.index, 0);
    t = t.add(const Duration(seconds: 4));
    await s.answer('q1-b');
    await s.answer('q1-a'); // ignored: already answered
    expect(s.selectedId, 'q1-b');
    s.next();
    await s.answer('q2-a');
    expect(s.isLast, isTrue);
    s.next();
    expect(s.finished, isTrue);
    expect((s.correctCount, s.wrongCount), (1, 1));

    final first = attempts.attempts.first;
    expect(first.revisionId, 'rev1');
    expect(first.selectedOptionId, 'q1-b');
    expect(first.isCorrect, isFalse);
    expect(first.responseMs, 4000);
    expect(first.packVersion, 7);
    expect(first.sessionId, s.sessionId);
    expect(attempts.attempts.length, 2);
  });

  test('default ids are time-ordered UUIDv7', () {
    final s = PracticeSession(
      questions: [_q(1)],
      mode: PracticeMode.topic,
      sourceId: 't',
      packVersion: 1,
      attempts: MemoryAttemptsRepository(),
    );
    expect(
      s.sessionId,
      matches(
        RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-'),
      ),
    );
  });
}
