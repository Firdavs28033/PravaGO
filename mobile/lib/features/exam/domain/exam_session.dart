import 'package:flutter/foundation.dart';

import '../../practice/domain/content.dart';
import 'exam_config.dart';

/// The names are stored on the device and synced (`end_reason`): do not rename.
enum ExamEndReason {
  submitted,
  timeUp,

  /// More wrong answers than the config allows: a pass is no longer possible.
  mistakeLimit,
}

/// Final, immutable outcome of a simulation.
@immutable
class ExamResult {
  const ExamResult({
    required this.config,
    required this.correct,
    required this.incorrect,
    required this.unanswered,
    required this.passed,
    required this.reason,
    required this.elapsed,
    required this.perQuestion,
  });

  final ExamConfig config;
  final int correct;
  final int incorrect;
  final int unanswered;
  final bool passed;
  final ExamEndReason reason;
  final Duration elapsed;

  /// Per question, in exam order: outcome and time spent (Annex 21 item 30).
  final List<QuestionOutcome> perQuestion;

  int get total => config.questionCount;
}

enum Outcome { correct, incorrect, unanswered }

@immutable
class QuestionOutcome {
  const QuestionOutcome({
    required this.question,
    required this.outcome,
    required this.timeSpent,
    this.selectedId,
  });

  final PracticeQuestion question;
  final Outcome outcome;
  final Duration timeSpent;
  final String? selectedId;
}

/// Exam simulator state machine, driven only by an injected clock so it is
/// deterministic in tests and correct across app backgrounding: remaining
/// time is always `deadline - now`, never a counted-down number.
///
/// Rules (ExamConfig, Annex 21): fixed question count; free navigation when
/// `freeAnswerOrder`; an answer is final once given (or once confirmed when
/// [confirmAnswers] is on); the exam ends on submit, when time is up, or at
/// the first wrong answer beyond `maxIncorrect` (3rd in B, 5th in A1);
/// unanswered questions count as not correct; pass iff correct ≥ minCorrect.
class ExamSession extends ChangeNotifier {
  ExamSession({
    required this.config,
    required List<PracticeQuestion> questions,
    required this.confirmAnswers,
    required this._clock,
  }) : questions = List.unmodifiable(questions) {
    if (questions.length != config.questionCount) {
      throw ArgumentError(
        'Exam ${config.id} needs ${config.questionCount} questions, '
        'got ${questions.length}',
      );
    }
    startedAt = _clock();
    _viewStartedAt = startedAt;
  }

  final ExamConfig config;
  final List<PracticeQuestion> questions;
  final bool confirmAnswers;
  final DateTime Function() _clock;

  late final DateTime startedAt;
  DateTime get deadline => startedAt.add(config.timeLimit);

  final Map<int, String> _final = {};
  final Map<int, DateTime> _answeredAt = {};
  final Map<int, Duration> _spent = {};
  String? _pending;
  int _mistakes = 0;
  int _index = 0;
  late DateTime _viewStartedAt;
  ExamResult? _result;

  int get index => _index;
  PracticeQuestion get current => questions[_index];
  ExamResult? get result => _result;
  bool get finished => _result != null;

  /// Answer chosen but not yet confirmed (confirm mode only).
  String? get pendingId => _pending;
  String? answerAt(int i) => _final[i];

  /// When the answer to question [i] became final.
  DateTime? answeredAtOf(int i) => _answeredAt[i];
  bool isAnswered(int i) => _final.containsKey(i);
  int get answeredCount => _final.length;

  Duration get remaining {
    final r = deadline.difference(_clock());
    return r.isNegative ? Duration.zero : r;
  }

  /// Call on every tick and on app resume; ends the exam when time is up.
  void tick() {
    if (!finished && remaining == Duration.zero) {
      _finish(ExamEndReason.timeUp);
    } else {
      notifyListeners();
    }
  }

  void _account() {
    final now = _clock();
    _spent[_index] =
        (_spent[_index] ?? Duration.zero) + now.difference(_viewStartedAt);
    _viewStartedAt = now;
  }

  bool _guard() {
    if (finished) return false;
    if (remaining == Duration.zero) {
      _finish(ExamEndReason.timeUp);
      return false;
    }
    return true;
  }

  void select(String optionId) {
    if (!_guard() || isAnswered(_index)) return;
    if (!current.choices.any((c) => c.id == optionId)) return;
    if (confirmAnswers) {
      _pending = optionId;
      notifyListeners();
    } else {
      _answer(optionId);
    }
  }

  void confirm() {
    if (!_guard() || _pending == null || isAnswered(_index)) return;
    _answer(_pending!);
  }

  void _answer(String optionId) {
    _final[_index] = optionId;
    _answeredAt[_index] = _clock();
    _pending = null;
    if (optionId != current.correct.id) _mistakes++;
    if (_mistakes > config.maxIncorrect) {
      _finish(ExamEndReason.mistakeLimit);
    } else {
      notifyListeners();
    }
  }

  void goTo(int i) {
    if (!_guard() || i < 0 || i >= questions.length || i == _index) return;
    if (!config.freeAnswerOrder && !isAnswered(_index)) return;
    _account();
    _index = i;
    _pending = null;
    notifyListeners();
  }

  /// Next unanswered question after the current one (wrapping), if any.
  int? nextUnanswered() {
    for (var k = 1; k <= questions.length; k++) {
      final i = (_index + k) % questions.length;
      if (!isAnswered(i)) return i;
    }
    return null;
  }

  void submit() {
    if (!finished) _finish(ExamEndReason.submitted);
  }

  void _finish(ExamEndReason reason) {
    _account();
    final end = reason == ExamEndReason.timeUp ? deadline : _clock();
    final outcomes = <QuestionOutcome>[];
    var correct = 0;
    var incorrect = 0;
    var unanswered = 0;
    for (var i = 0; i < questions.length; i++) {
      final q = questions[i];
      final chosen = _final[i];
      final Outcome o;
      if (chosen == null) {
        o = Outcome.unanswered;
        unanswered++;
      } else if (chosen == q.correct.id) {
        o = Outcome.correct;
        correct++;
      } else {
        o = Outcome.incorrect;
        incorrect++;
      }
      outcomes.add(
        QuestionOutcome(
          question: q,
          outcome: o,
          timeSpent: _spent[i] ?? Duration.zero,
          selectedId: chosen,
        ),
      );
    }
    _pending = null;
    _result = ExamResult(
      config: config,
      correct: correct,
      incorrect: incorrect,
      unanswered: unanswered,
      // Unanswered never counts as correct, so "correct ≥ min" is the rule.
      passed: correct >= config.minCorrect,
      reason: reason,
      elapsed: end.difference(startedAt),
      perQuestion: List.unmodifiable(outcomes),
    );
    notifyListeners();
  }
}
