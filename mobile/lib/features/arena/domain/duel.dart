import 'package:flutter/foundation.dart';

import 'bot_duel.dart';

/// Duels as the server reports them (docs/DUELS.md §5). In a duel between
/// learners, scores, clocks and ratings are always the server's; only a duel
/// against a bot ([BotDuel]) is run by the app.

typedef Json = Map<String, Object?>;

enum DuelStatus {
  /// Looking for an opponent.
  waiting,

  /// Started alone; the second seat is free for 48 hours.
  open,
  active,
  finished,

  /// Nobody took the second seat.
  expired;

  static DuelStatus parse(Object? v) => values.byName(v! as String);
}

enum DuelOutcome {
  win,
  draw,
  loss;

  static DuelOutcome parse(Object? v) => values.byName(v! as String);
}

@immutable
class DuelResult {
  const DuelResult({
    required this.outcome,
    required this.rated,
    required this.unratedReason,
    required this.ratingBefore,
    required this.ratingAfter,
  });

  factory DuelResult.fromJson(Json j) => DuelResult(
    outcome: DuelOutcome.parse(j['outcome']),
    rated: j['rated']! as bool,
    unratedReason: j['unrated_reason']! as String,
    ratingBefore: j['rating_before'] as int?,
    ratingAfter: j['rating_after'] as int?,
  );

  final DuelOutcome outcome;
  final bool rated;
  final String unratedReason;
  final int? ratingBefore;
  final int? ratingAfter;

  int? get change => ratingBefore == null || ratingAfter == null
      ? null
      : ratingAfter! - ratingBefore!;
}

@immutable
class DuelSide {
  const DuelSide({
    required this.nickname,
    required this.rating,
    required this.answered,
    required this.correct,
    required this.timeMs,
    required this.finished,
    required this.resigned,
  });

  factory DuelSide.fromJson(Json j) => DuelSide(
    nickname: j['nickname'] as String?,
    rating: j['rating'] as int?,
    answered: j['answered'] as int?,
    correct: j['correct'] as int?,
    timeMs: j['time_ms'] as int?,
    finished: j['finished']! as bool,
    resigned: j['resigned']! as bool,
  );

  /// Null when the account no longer exists.
  final String? nickname;
  final int? rating;

  /// Null while the server hides an opponent's score.
  final int? answered;
  final int? correct;
  final int? timeMs;
  final bool finished;
  final bool resigned;
}

@immutable
class ReviewItem {
  const ReviewItem({
    required this.revisionId,
    required this.optionId,
    required this.isCorrect,
  });

  factory ReviewItem.fromJson(Json j) => ReviewItem(
    revisionId: j['revision_id']! as String,
    optionId: j['option_id'] as String?,
    isCorrect: j['is_correct']! as bool,
  );

  final String revisionId;
  final String? optionId;
  final bool isCorrect;
}

@immutable
class DuelState {
  const DuelState({
    required this.id,
    required this.status,
    required this.live,
    required this.questionCount,
    required this.waited,
    required this.me,
    required this.opponent,
    required this.startsIn,
    required this.remaining,
    required this.position,
    required this.revisionId,
    required this.result,
    required this.review,
    this.bot,
  });

  factory DuelState.fromJson(Json j) {
    Duration? ms(String key) =>
        j[key] == null ? null : Duration(milliseconds: j[key]! as int);
    final opponent = j['opponent'] as Json?;
    final question = j['question'] as Json?;
    final result = j['result'] as Json?;
    return DuelState(
      id: j['id']! as String,
      status: DuelStatus.parse(j['status']),
      live: j['live']! as bool,
      questionCount: j['question_count']! as int,
      waited: ms('waited_ms')!,
      me: DuelSide.fromJson(j['me']! as Json),
      opponent: opponent == null ? null : DuelSide.fromJson(opponent),
      startsIn: ms('starts_in_ms'),
      remaining: ms('remaining_ms'),
      position: question?['position'] as int?,
      revisionId: question?['revision_id'] as String?,
      result: result == null ? null : DuelResult.fromJson(result),
      review: [
        for (final r in j['review']! as List) ReviewItem.fromJson(r as Json),
      ],
    );
  }

  final String id;
  final DuelStatus status;

  /// Both players started together and see each other's score.
  final bool live;
  final int questionCount;
  final Duration waited;
  final DuelSide me;
  final DuelSide? opponent;
  final Duration? startsIn;
  final Duration? remaining;

  /// The question to answer now, or null.
  final int? position;
  final String? revisionId;
  final DuelResult? result;
  final List<ReviewItem> review;

  /// Set when the opponent is a computer, null for a real player.
  final DuelBotLevel? bot;

  bool get playing => revisionId != null;
}

@immutable
class Lobby {
  const Lobby({
    required this.nickname,
    required this.rating,
    required this.provisional,
    required this.wins,
    required this.draws,
    required this.losses,
    required this.rank,
    required this.currentDuel,
  });

  factory Lobby.fromJson(Json j) => Lobby(
    nickname: j['nickname']! as String,
    rating: j['rating']! as int,
    provisional: j['provisional']! as bool,
    wins: j['wins']! as int,
    draws: j['draws']! as int,
    losses: j['losses']! as int,
    rank: j['rank'] as int?,
    currentDuel: j['current_duel'] as String?,
  );

  final String nickname;
  final int rating;
  final bool provisional;
  final int wins;
  final int draws;
  final int losses;

  /// Null until enough rated duels were played.
  final int? rank;
  final String? currentDuel;
}

@immutable
class DuelSummary {
  const DuelSummary({
    required this.id,
    required this.status,
    required this.hasOpponent,
    required this.opponentNickname,
    required this.correct,
    required this.opponentCorrect,
    required this.result,
  });

  factory DuelSummary.fromJson(Json j) {
    final opponent = j['opponent'] as Json?;
    final result = j['result'] as Json?;
    return DuelSummary(
      id: j['id']! as String,
      status: DuelStatus.parse(j['status']),
      hasOpponent: opponent != null,
      opponentNickname: opponent?['nickname'] as String?,
      correct: j['correct']! as int,
      opponentCorrect: j['opponent_correct'] as int?,
      result: result == null ? null : DuelResult.fromJson(result),
    );
  }

  final String id;
  final DuelStatus status;
  final bool hasOpponent;
  final String? opponentNickname;
  final int correct;
  final int? opponentCorrect;
  final DuelResult? result;
}

@immutable
class LeaderboardRow {
  const LeaderboardRow({
    required this.rank,
    required this.nickname,
    required this.rating,
    required this.games,
    required this.isMe,
  });

  factory LeaderboardRow.fromJson(Json j) => LeaderboardRow(
    rank: j['rank']! as int,
    nickname: j['nickname']! as String,
    rating: j['rating']! as int,
    games: j['games']! as int,
    isMe: j['is_me']! as bool,
  );

  final int rank;
  final String nickname;
  final int rating;
  final int games;
  final bool isMe;
}

@immutable
class Leaderboard {
  const Leaderboard({
    required this.rows,
    required this.myRank,
    required this.myRating,
    required this.myGames,
    required this.minGames,
  });

  factory Leaderboard.fromJson(Json j) {
    final me = j['me']! as Json;
    return Leaderboard(
      rows: [
        for (final r in j['players']! as List)
          LeaderboardRow.fromJson(r as Json),
      ],
      myRank: me['rank'] as int?,
      myRating: me['rating']! as int,
      myGames: me['games']! as int,
      minGames: j['min_games']! as int,
    );
  }

  final List<LeaderboardRow> rows;
  final int? myRank;
  final int myRating;
  final int myGames;
  final int minGames;
}

/// Where a duel is played: the server, or the phone against a bot.
abstract interface class DuelBackend {
  /// Starts a search, or returns the duel already in progress.
  Future<DuelState> search({required String channel, required int packVersion});

  Future<DuelState> poll(String id);

  Future<DuelState> startAlone(String id);

  /// Safe to repeat: a second copy of the same answer is ignored.
  Future<DuelState> answer(String id, int position, String optionId);

  /// Null when it was only a search and is now cancelled.
  Future<DuelState?> resign(String id);
}

enum DuelFailure {
  /// No connection right now; trying again may help.
  network,
  signedOut,

  /// The duel or search no longer exists.
  gone,
  tooManyOpen,
  contentNotSupported,
  rateLimited,
  server,
}

class DuelException implements Exception {
  const DuelException(this.failure);

  final DuelFailure failure;

  @override
  String toString() => 'DuelException($failure)';
}
