import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../data/attempts_repository.dart';
import '../domain/content.dart';

/// State of one practice run. Questions are held in memory, so moving to
/// the next question is synchronous (no I/O on the transition path).
class PracticeSession extends ChangeNotifier {
  PracticeSession({
    required this.questions,
    required this.mode,
    required this.sourceId,
    required this.packVersion,
    required this.attempts,
    DateTime Function()? clock,
    String Function()? newId,
  }) : _clock = clock ?? DateTime.now,
       _newId = newId ?? const Uuid().v7 {
    sessionId = _newId();
    _shownAt = _clock();
  }

  final List<PracticeQuestion> questions;
  final PracticeMode mode;
  final String sourceId;
  final int packVersion;
  final AttemptsRepository attempts;
  final DateTime Function() _clock;
  final String Function() _newId;

  late final String sessionId;
  late DateTime _shownAt;
  final Map<int, String> _answers = {};
  int _index = 0;
  bool _finished = false;

  /// Errors while saving attempts (shown nowhere yet; kept for diagnostics).
  Object? lastSaveError;

  int get index => _index;
  int get total => questions.length;
  bool get finished => _finished;
  PracticeQuestion get current => questions[_index];
  String? get selectedId => _answers[_index];
  bool get answered => _answers.containsKey(_index);
  bool get isLast => _index == total - 1;

  bool isCorrectAt(int i) {
    final chosen = _answers[i];
    return chosen != null && questions[i].correct.id == chosen;
  }

  int get correctCount =>
      [for (var i = 0; i < total; i++) isCorrectAt(i)].where((c) => c).length;
  int get answeredCount => _answers.length;
  int get wrongCount => answeredCount - correctCount;

  /// Records the learner's choice once; later taps are ignored.
  Future<void> answer(String choiceId) async {
    if (answered || _finished) return;
    final q = current;
    final now = _clock();
    _answers[_index] = choiceId;
    notifyListeners();
    try {
      await attempts.record(
        AttemptRecord(
          clientEventId: _newId(),
          sessionId: sessionId,
          mode: mode,
          sourceId: sourceId,
          questionId: q.questionId,
          revisionId: q.revisionId,
          topicId: q.topicId,
          selectedOptionId: choiceId,
          isCorrect: q.correct.id == choiceId,
          packVersion: packVersion,
          responseMs: now.difference(_shownAt).inMilliseconds,
          answeredAt: now.toUtc(),
        ),
      );
    } on Object catch (e) {
      lastSaveError = e;
    }
  }

  void next() {
    if (!answered) return;
    if (isLast) {
      _finished = true;
    } else {
      _index++;
      _shownAt = _clock();
    }
    notifyListeners();
  }
}
