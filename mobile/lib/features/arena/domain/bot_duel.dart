import 'dart:math';

import '../../practice/domain/content.dart';
import 'duel.dart';

/// Computer opponents. Their strength and pace are the only settings, so the
/// levels are tuned here.
enum DuelBotLevel {
  easy(accuracy: 0.55, minSeconds: 14, maxSeconds: 26),
  medium(accuracy: 0.75, minSeconds: 9, maxSeconds: 18),
  hard(accuracy: 0.92, minSeconds: 5, maxSeconds: 11);

  const DuelBotLevel({
    required this.accuracy,
    required this.minSeconds,
    required this.maxSeconds,
  });

  /// Chance of a right answer to one question.
  final double accuracy;

  /// Time spent on one question.
  final int minSeconds;
  final int maxSeconds;

  /// Null for an unknown name (e.g. an old link).
  static DuelBotLevel? parse(String? name) => values.asNameMap()[name];
}

/// A duel against a computer opponent, played entirely on the phone: no
/// account, server or connection. It is never rated and leaves no history.
/// The rules are those of the server (docs/DUELS.md §1).
class BotDuel implements DuelBackend {
  BotDuel({
    required this.level,
    required this._questions,
    required this._clock,
    required Random random,
  }) : _startsAt = _clock().add(countdown) {
    var at = Duration.zero;
    for (var i = 0; i < _questions.length; i++) {
      final spread = (level.maxSeconds - level.minSeconds) * 1000;
      at += Duration(
        milliseconds: level.minSeconds * 1000 + random.nextInt(spread + 1),
      );
      _bot.add((at: at, correct: random.nextDouble() < level.accuracy));
    }
  }

  static const questionCount = 10;
  static const countdown = Duration(seconds: 4);
  static const clock = Duration(minutes: 5);
  static const drawMargin = Duration(seconds: 2);

  final DuelBotLevel level;
  final List<PracticeQuestion> _questions;
  final DateTime Function() _clock;
  final DateTime _startsAt;

  /// The bot's whole run, drawn before the start: nothing the learner does
  /// changes it.
  final List<({Duration at, bool correct})> _bot = [];

  final List<String> _answers = [];
  Duration _myTime = Duration.zero;
  bool _resigned = false;

  Duration get _elapsed {
    final d = _clock().difference(_startsAt);
    return d.isNegative ? Duration.zero : (d > clock ? clock : d);
  }

  bool _isCorrect(int i) => _questions[i].correct.id == _answers[i];

  int get _myCorrect => [
    for (var i = 0; i < _answers.length; i++)
      if (_isCorrect(i)) i,
  ].length;

  @override
  Future<DuelState> search({
    required String channel,
    required int packVersion,
  }) async => _state();

  @override
  Future<DuelState> poll(String id) async => _state();

  @override
  Future<DuelState> startAlone(String id) async => _state();

  @override
  Future<DuelState> answer(String id, int position, String optionId) async {
    final now = _elapsed;
    if (!_resigned && position == _answers.length && now < clock) {
      _answers.add(optionId);
      _myTime = now;
    }
    return _state();
  }

  @override
  Future<DuelState?> resign(String id) async {
    if (_answers.length < _questions.length && _elapsed < clock) {
      _resigned = true;
      _myTime = _elapsed;
    }
    return _state();
  }

  DuelState _state() {
    final elapsed = _elapsed;
    final answeredAll = _answers.length == _questions.length;
    final over = _resigned || answeredAll || elapsed >= clock;
    // The learner need not wait for a slower bot: its run is already known.
    final until = over ? clock : elapsed;
    final played = _bot.where((a) => a.at <= until).toList();
    final botCorrect = played.where((a) => a.correct).length;
    final botDone = played.length == _bot.length;
    final botTime = botDone ? _bot.last.at : clock;
    final myTime = answeredAll || _resigned ? _myTime : clock;
    final position = over ? null : _answers.length;
    return DuelState(
      id: 'bot',
      status: over ? DuelStatus.finished : DuelStatus.active,
      live: true,
      bot: level,
      questionCount: _questions.length,
      waited: Duration.zero,
      me: DuelSide(
        nickname: null,
        rating: null,
        answered: _answers.length,
        correct: _myCorrect,
        timeMs: over ? myTime.inMilliseconds : null,
        finished: over,
        resigned: _resigned,
      ),
      opponent: DuelSide(
        nickname: null,
        rating: null,
        answered: played.length,
        correct: botCorrect,
        timeMs: over ? botTime.inMilliseconds : null,
        finished: over || botDone,
        resigned: false,
      ),
      startsIn: over ? null : _untilStart,
      remaining: over ? null : clock - elapsed,
      position: position,
      revisionId: position == null ? null : _questions[position].revisionId,
      result: over
          ? DuelResult(
              outcome: _outcome(botCorrect, myTime - botTime),
              rated: false,
              unratedReason: 'bot',
              ratingBefore: null,
              ratingAfter: null,
            )
          : null,
      review: [
        if (over)
          for (final (i, q) in _questions.indexed)
            ReviewItem(
              revisionId: q.revisionId,
              optionId: i < _answers.length ? _answers[i] : null,
              isCorrect: i < _answers.length && _isCorrect(i),
            ),
      ],
    );
  }

  Duration get _untilStart {
    final d = _startsAt.difference(_clock());
    return d.isNegative ? Duration.zero : d;
  }

  DuelOutcome _outcome(int botCorrect, Duration behind) {
    if (_resigned) return DuelOutcome.loss;
    final mine = _myCorrect;
    if (mine != botCorrect) {
      return mine > botCorrect ? DuelOutcome.win : DuelOutcome.loss;
    }
    if (mine == 0 || behind.abs() < drawMargin) return DuelOutcome.draw;
    return behind.isNegative ? DuelOutcome.win : DuelOutcome.loss;
  }
}
